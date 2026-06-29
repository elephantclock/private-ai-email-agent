import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

/// Deterministic, bounded selection of recent inbox-shaped thread context for
/// triage (P7-T01).
///
/// Rules:
/// - Only threads with a recent INBOX message are eligible ("Needs You" is
///   inbox-shaped). Sent/Trash/Junk/Drafts/Spam folders are excluded from both
///   eligibility and the assembled context.
/// - Only normalized plain text is included — never attachment bytes.
/// - Every limit (thread count, messages/thread, chars/message) is fixed, and
///   ordering has explicit tie-breaks, so the same cache always yields the same
///   context.
final class TriageContextBuilder {
  const TriageContextBuilder({
    required MailCacheRepository cache,
    MailLocatorCodec codec = const MailLocatorCodec(),
    DateTime Function()? clock,
    this.recencyWindow = const Duration(days: 7),
    this.maxThreads = 30,
    this.maxMessagesPerThread = 20,
    this.maxCharsPerMessage = 4000,
  }) : _cache = cache,
       _codec = codec,
       _clock = clock ?? DateTime.now;

  final MailCacheRepository _cache;
  final MailLocatorCodec _codec;
  final DateTime Function() _clock;
  final Duration recencyWindow;
  final int maxThreads;
  final int maxMessagesPerThread;
  final int maxCharsPerMessage;

  static const Set<String> _excludedFolders = <String>{
    'SENT',
    'TRASH',
    'JUNK',
    'SPAM',
    'DRAFTS',
    'DELETED',
    'DELETED MESSAGES',
    'DELETED ITEMS',
  };

  Future<DomainResult<List<AiThreadContext>>> build(AccountId accountId) async {
    final messagesResult = await _cache.loadAccountMessages(accountId);
    if (messagesResult is DomainFailureResult<List<MailMessageEnvelope>>) {
      return DomainFailureResult<List<AiThreadContext>>(messagesResult.failure);
    }
    final all =
        (messagesResult as DomainSuccess<List<MailMessageEnvelope>>).value;

    final earliest = _clock().toUtc().subtract(recencyWindow);

    // Group threadable, non-excluded messages by thread.
    final byThread = <String, List<MailMessageEnvelope>>{};
    final inboxRecentThreads = <String>{};
    for (final message in all) {
      final threadId = message.threadId?.value;
      if (threadId == null) {
        continue; // Unthreaded messages are not triaged as conversations.
      }
      final folder = _folderName(message.folderId);
      if (_excludedFolders.contains(folder)) {
        continue;
      }
      byThread
          .putIfAbsent(threadId, () => <MailMessageEnvelope>[])
          .add(message);
      if (folder == 'INBOX' && !message.sentAt.toUtc().isBefore(earliest)) {
        inboxRecentThreads.add(threadId);
      }
    }

    // Shape the candidate set so the bounded context favours mail that likely
    // needs the user instead of whatever is merely most recent — a real inbox's
    // recent window is dominated by automated notifications, which otherwise
    // crowd out genuine threads. This only chooses *candidates*; the model still
    // decides relevance.
    final eligible = _selectCandidateThreads(inboxRecentThreads, byThread);

    final contexts = <AiThreadContext>[];
    for (final threadId in eligible) {
      final messages = byThread[threadId]!
        ..sort((a, b) {
          final order = a.sentAt.compareTo(b.sentAt);
          return order != 0 ? order : a.id.value.compareTo(b.id.value);
        });
      // Keep the most recent messages when a thread is over the cap.
      final windowed = messages.length > maxMessagesPerThread
          ? messages.sublist(messages.length - maxMessagesPerThread)
          : messages;

      final threadMessages = <AiThreadMessage>[];
      for (final envelope in windowed) {
        threadMessages.add(
          AiThreadMessage(
            id: envelope.id,
            subject: envelope.subject,
            from: envelope.from,
            sentAt: envelope.sentAt,
            normalizedPlainText: await _bodyText(envelope.id),
          ),
        );
      }
      contexts.add(
        AiThreadContext(threadId: ThreadId(threadId), messages: threadMessages),
      );
    }

    return DomainSuccess<List<AiThreadContext>>(contexts);
  }

  String _folderName(FolderId folderId) {
    try {
      return _codec.decodeFolderId(folderId).encodedPath.toUpperCase();
    } on MailLocatorFormatException {
      return folderId.value.toUpperCase();
    }
  }

  DateTime _latestSentAt(List<MailMessageEnvelope> messages) =>
      messages.map((m) => m.sentAt).reduce((a, b) => a.isAfter(b) ? a : b);

  /// Orders and bounds the candidate threads:
  /// 1. Collapse repetitive automated notifications sharing a sender + subject
  ///    (e.g. six identical "registration" emails) to their most recent thread,
  ///    so they don't each consume a context slot.
  /// 2. Rank by a coarse "needs a human" score — human sender, then ongoing
  ///    conversation — and finally recency, so genuine threads are not crowded
  ///    out by high-volume automation.
  List<String> _selectCandidateThreads(
    Set<String> threadIds,
    Map<String, List<MailMessageEnvelope>> byThread,
  ) {
    // Collapse repeated blasts by (sender + normalized subject), keeping the
    // best representative — applies to ALL senders, not just obvious automation,
    // so three identical "customs payment" phishing mails (or six registrations)
    // each occupy one slot. Distinct conversations differ by subject or sender
    // and are unaffected.
    final deduped = <String, _ThreadCandidate>{};
    for (final threadId in threadIds) {
      final messages = byThread[threadId]!;
      final latest = messages.reduce(
        (a, b) => a.sentAt.isAfter(b.sentAt) ? a : b,
      );
      final automated = _isAutomatedSender(latest.from);
      final isConversation =
          messages.any((m) => m.inReplyTo != null || m.references.isNotEmpty) ||
          messages.map((m) => m.from.address.toLowerCase()).toSet().length > 1;
      final score = (automated ? 0 : 2) + (isConversation ? 1 : 0);
      final candidate = _ThreadCandidate(
        threadId: threadId,
        score: score,
        latest: _latestSentAt(messages),
      );
      final key =
          '${latest.from.address.toLowerCase()}|${_subjectKey(latest.subject)}';
      final existing = deduped[key];
      if (existing == null ||
          candidate.score > existing.score ||
          (candidate.score == existing.score &&
              candidate.latest.isAfter(existing.latest))) {
        deduped[key] = candidate;
      }
    }
    final ranked = <_ThreadCandidate>[...deduped.values]
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        final byRecency = b.latest.compareTo(a.latest);
        return byRecency != 0 ? byRecency : a.threadId.compareTo(b.threadId);
      });
    return ranked
        .take(maxThreads)
        .map((candidate) => candidate.threadId)
        .toList(growable: false);
  }

  /// Local-part heuristic for system/bulk senders. Deliberately conservative:
  /// it only demotes/dedups (never hides) these, since some automated mail
  /// (alerts, direct mentions) still matters and the model makes the final call.
  bool _isAutomatedSender(EmailAddress address) {
    final local = address.address.split('@').first.toLowerCase();
    const exact = <String>{
      'reports',
      'report',
      'jira',
      'bounce',
      'postmaster',
      'mailer',
      'mailer-daemon',
      'bot',
      'alert',
      'alerts',
      'cron',
      'daemon',
      'newsletter',
      'digest',
      'notifications',
      'notification',
      'notify',
      'system',
      'root',
      'news',
    };
    if (exact.contains(local)) return true;
    const fragments = <String>[
      'noreply',
      'no-reply',
      'no_reply',
      'donotreply',
      'do-not-reply',
      'mailer-daemon',
      'pullrequests',
      'notifications',
    ];
    return fragments.any(local.contains);
  }

  /// Normalizes a subject for dedup: strips reply/forward prefixes and bracketed
  /// count tags, lowercases, and collapses whitespace.
  String _subjectKey(String subject) {
    var key = subject.toLowerCase().trim();
    key = key.replaceAll(
      RegExp(r'^(re|fwd|fw)\s*:\s*', caseSensitive: false),
      '',
    );
    key = key.replaceAll(RegExp(r'^\(\d+\)\s*'), '');
    key = key.replaceAll(RegExp(r'\s+'), ' ');
    return key;
  }

  /// Returns the cached normalized body, truncated to the per-message limit.
  /// Falls back to empty text when the body is not cached (the subject still
  /// carries signal); never includes attachment bytes.
  Future<String> _bodyText(MessageId messageId) async {
    final result = await _cache.loadMessageContent(messageId);
    if (result is! DomainSuccess<NormalizedMessageContent>) {
      return '';
    }
    final text = result.value.normalizedPlainText;
    return text.length > maxCharsPerMessage
        ? text.substring(0, maxCharsPerMessage)
        : text;
  }
}

class _ThreadCandidate {
  const _ThreadCandidate({
    required this.threadId,
    required this.score,
    required this.latest,
  });

  final String threadId;
  final int score;
  final DateTime latest;
}
