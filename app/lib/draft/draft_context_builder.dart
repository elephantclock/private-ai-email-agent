import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread_context_builder.dart';

final class DraftContextSelection {
  const DraftContextSelection({
    required this.context,
    required this.replyRecipient,
    required this.wasTruncated,
    required this.missingBodyMessageIds,
  });

  final AiThreadContext context;
  final EmailAddress replyRecipient;
  final bool wasTruncated;
  final List<MessageId> missingBodyMessageIds;
}

/// Selects bounded thread context and the safest default reply recipient.
///
/// The newest sender other than the selected local identity wins. Reply-all is
/// intentionally impossible here; a future typed recipient-intent contract is
/// required before recipient expansion can be supported.
final class DraftContextBuilder {
  const DraftContextBuilder({
    required ThreadContextBuilder threadContextBuilder,
  }) : _threadContextBuilder = threadContextBuilder;

  final ThreadContextBuilder _threadContextBuilder;

  Future<DomainResult<DraftContextSelection>> build({
    required ThreadId threadId,
    required EmailAddress fromIdentity,
  }) async {
    final result = await _threadContextBuilder.build(threadId);
    if (result is DomainFailureResult<ThreadContextSelection>) {
      return DomainFailureResult<DraftContextSelection>(result.failure);
    }
    final selection = (result as DomainSuccess<ThreadContextSelection>).value;
    final ownAddress = fromIdentity.address.toLowerCase();
    EmailAddress? recipient;
    for (final message in selection.context.messages.reversed) {
      if (message.from.address.toLowerCase() != ownAddress) {
        recipient = message.from;
        break;
      }
    }
    if (recipient == null) {
      return DomainFailureResult<DraftContextSelection>(
        DomainFailure(
          category: FailureCategory.permission,
          message: 'no safe reply recipient is available for this thread',
          code: 'draft_recipient_unavailable',
          retryable: false,
          context: <String, String>{'threadId': threadId.value},
        ),
      );
    }

    return DomainSuccess<DraftContextSelection>(
      DraftContextSelection(
        context: selection.context,
        replyRecipient: recipient,
        wasTruncated: selection.wasTruncated,
        missingBodyMessageIds: selection.missingBodyMessageIds,
      ),
    );
  }
}
