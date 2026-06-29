import 'dart:convert';

import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

enum ThreadGroupingUncertaintyReason { subjectParticipantFallback }

final class ThreadGroupingUncertainty {
  const ThreadGroupingUncertainty({
    required this.threadId,
    required this.messageIds,
    required this.reason,
  });

  final ThreadId threadId;
  final List<MessageId> messageIds;
  final ThreadGroupingUncertaintyReason reason;
}

final class ThreadReconstructionResult {
  const ThreadReconstructionResult({
    required this.messages,
    required this.uncertainties,
  });

  final List<MailMessageEnvelope> messages;
  final List<ThreadGroupingUncertainty> uncertainties;

  Set<ThreadId> get uncertainThreadIds =>
      uncertainties.map((uncertainty) => uncertainty.threadId).toSet();
}

final class ThreadReconstructor {
  const ThreadReconstructor({this.fallbackWindow = const Duration(days: 30)});

  final Duration fallbackWindow;

  List<MailMessageEnvelope> reconstruct(List<MailMessageEnvelope> input) =>
      reconstructDetailed(input).messages;

  ThreadReconstructionResult reconstructDetailed(
    List<MailMessageEnvelope> input,
  ) {
    final messages = input.toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    final messageIdToThread = <String, ThreadId>{};
    final fallbackCandidates = <String, _FallbackCandidate>{};
    final uncertainMessages = <ThreadId, Set<MessageId>>{};
    final output = <MailMessageEnvelope>[];

    for (final message in messages) {
      final references = <String>[
        ...message.references,
        if (message.inReplyTo != null) message.inReplyTo!,
      ].map(_normalizeMessageId).where((value) => value.isNotEmpty).toList();
      ThreadId? threadId;
      for (final reference in references) {
        threadId ??= messageIdToThread[reference];
      }
      if (threadId == null && references.isNotEmpty) {
        threadId = _threadId('message:${references.first}');
      }

      final fallbackKey = _fallbackKey(message);
      final fallbackCandidate = fallbackCandidates[fallbackKey];
      final canUseFallback =
          threadId == null &&
          fallbackCandidate != null &&
          message.sentAt.difference(fallbackCandidate.latestAt) <=
              fallbackWindow;
      if (canUseFallback) {
        threadId = fallbackCandidate.threadId;
        uncertainMessages.putIfAbsent(threadId, () => <MessageId>{}).addAll(
          <MessageId>{...fallbackCandidate.messageIds, message.id},
        );
      }
      threadId ??= _threadId(
        message.internetMessageId == null
            ? 'fallback:$fallbackKey:${message.id.value}'
            : 'message:${_normalizeMessageId(message.internetMessageId!)}',
      );
      if (fallbackCandidate != null && fallbackCandidate.threadId == threadId) {
        fallbackCandidate
          ..latestAt = message.sentAt
          ..messageIds.add(message.id);
      } else {
        fallbackCandidates[fallbackKey] = _FallbackCandidate(
          threadId: threadId,
          latestAt: message.sentAt,
          messageIds: <MessageId>{message.id},
        );
      }
      final internetId = message.internetMessageId;
      if (internetId != null) {
        messageIdToThread[_normalizeMessageId(internetId)] = threadId;
      }
      for (final reference in references) {
        messageIdToThread.putIfAbsent(reference, () => threadId!);
      }
      output.add(_withThread(message, threadId));
    }
    return ThreadReconstructionResult(
      messages: output,
      uncertainties: uncertainMessages.entries
          .map(
            (entry) => ThreadGroupingUncertainty(
              threadId: entry.key,
              messageIds: entry.value.toList(growable: false),
              reason:
                  ThreadGroupingUncertaintyReason.subjectParticipantFallback,
            ),
          )
          .toList(growable: false),
    );
  }

  String _fallbackKey(MailMessageEnvelope message) {
    final participants = <String>{
      message.from.address.toLowerCase(),
      ...message.to.map((address) => address.address.toLowerCase()),
      ...message.cc.map((address) => address.address.toLowerCase()),
    }.toList()..sort();
    return '${_normalizeSubject(message.subject)}|${participants.join(',')}';
  }

  String _normalizeSubject(String subject) {
    var value = subject.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final prefix = RegExp(r'^(re|fw|fwd)\s*:\s*', caseSensitive: false);
    while (prefix.hasMatch(value)) {
      value = value.replaceFirst(prefix, '').trim();
    }
    return value;
  }

  String _normalizeMessageId(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'^<|>$'), '');

  ThreadId _threadId(String seed) => ThreadId(
    'thread:v1:${base64Url.encode(utf8.encode(seed)).replaceAll('=', '')}',
  );

  MailMessageEnvelope _withThread(
    MailMessageEnvelope message,
    ThreadId threadId,
  ) => MailMessageEnvelope(
    id: message.id,
    accountId: message.accountId,
    folderId: message.folderId,
    threadId: threadId,
    internetMessageId: message.internetMessageId,
    references: message.references,
    inReplyTo: message.inReplyTo,
    subject: message.subject,
    from: message.from,
    to: message.to,
    cc: message.cc,
    replyTo: message.replyTo,
    sentAt: message.sentAt,
    receivedAt: message.receivedAt,
    flags: message.flags,
    hasAttachments: message.hasAttachments,
  );
}

final class ThreadReconstructionService {
  const ThreadReconstructionService({
    required MailCacheRepository cache,
    ThreadReconstructor reconstructor = const ThreadReconstructor(),
  }) : _cache = cache,
       _reconstructor = reconstructor;

  final MailCacheRepository _cache;
  final ThreadReconstructor _reconstructor;

  Future<DomainResult<ThreadReconstructionResult>> call(
    AccountId accountId,
  ) async {
    final loaded = await _cache.loadAccountMessages(accountId);
    if (loaded is DomainFailureResult<List<MailMessageEnvelope>>) {
      return DomainFailureResult<ThreadReconstructionResult>(loaded.failure);
    }
    final reconstructed = _reconstructor.reconstructDetailed(
      (loaded as DomainSuccess<List<MailMessageEnvelope>>).value,
    );
    final saved = await _cache.replaceThreadAssignments(
      accountId,
      reconstructed.messages,
      uncertainThreadIds: reconstructed.uncertainThreadIds,
    );
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<ThreadReconstructionResult>(saved.failure);
    }
    return DomainSuccess<ThreadReconstructionResult>(reconstructed);
  }
}

final class _FallbackCandidate {
  _FallbackCandidate({
    required this.threadId,
    required this.latestAt,
    required this.messageIds,
  });

  final ThreadId threadId;
  DateTime latestAt;
  final Set<MessageId> messageIds;
}
