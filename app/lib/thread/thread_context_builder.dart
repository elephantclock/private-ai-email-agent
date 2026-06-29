import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

final class ThreadContextSelection {
  const ThreadContextSelection({
    required this.context,
    required this.latestMessageId,
    required this.wasTruncated,
    required this.missingBodyMessageIds,
  });

  final AiThreadContext context;
  final MessageId latestMessageId;
  final bool wasTruncated;
  final List<MessageId> missingBodyMessageIds;
}

/// Builds deterministic, bounded context for one complete cached thread.
///
/// Oversized threads retain the first message for conversation origin and the
/// newest messages for current state. Missing bodies remain represented by
/// their envelope metadata and are reported separately to the caller.
final class ThreadContextBuilder {
  const ThreadContextBuilder({
    required MailCacheRepository cache,
    this.maxMessages = 30,
    this.maxCharsPerMessage = 4000,
  }) : assert(maxMessages >= 2),
       assert(maxCharsPerMessage > 0),
       _cache = cache;

  final MailCacheRepository _cache;
  final int maxMessages;
  final int maxCharsPerMessage;

  Future<DomainResult<ThreadContextSelection>> build(ThreadId threadId) async {
    final threadResult = await _cache.loadThread(threadId);
    if (threadResult is DomainFailureResult<CachedThread>) {
      return DomainFailureResult<ThreadContextSelection>(threadResult.failure);
    }

    final cached = (threadResult as DomainSuccess<CachedThread>).value;
    if (cached.messages.isEmpty) {
      return DomainFailureResult<ThreadContextSelection>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'cached thread contains no messages',
          code: 'thread_empty',
          context: <String, String>{'threadId': threadId.value},
        ),
      );
    }

    final ordered = cached.messages.toList()
      ..sort((a, b) {
        final bySentAt = a.sentAt.compareTo(b.sentAt);
        return bySentAt != 0 ? bySentAt : a.id.value.compareTo(b.id.value);
      });
    final wasTruncated = ordered.length > maxMessages;
    final selected = wasTruncated
        ? <MailMessageEnvelope>[
            ordered.first,
            ...ordered.sublist(ordered.length - (maxMessages - 1)),
          ]
        : ordered;

    final missingBodies = <MessageId>[];
    final messages = <AiThreadMessage>[];
    for (final envelope in selected) {
      final contentResult = await _cache.loadMessageContent(envelope.id);
      var body = '';
      if (contentResult is DomainSuccess<NormalizedMessageContent>) {
        body = contentResult.value.normalizedPlainText;
        if (body.length > maxCharsPerMessage) {
          body = body.substring(0, maxCharsPerMessage);
        }
      } else {
        missingBodies.add(envelope.id);
      }
      messages.add(
        AiThreadMessage(
          id: envelope.id,
          subject: envelope.subject,
          from: envelope.from,
          sentAt: envelope.sentAt,
          normalizedPlainText: body,
        ),
      );
    }

    return DomainSuccess<ThreadContextSelection>(
      ThreadContextSelection(
        context: AiThreadContext(threadId: threadId, messages: messages),
        latestMessageId: ordered.last.id,
        wasTruncated: wasTruncated,
        missingBodyMessageIds: missingBodies,
      ),
    );
  }
}
