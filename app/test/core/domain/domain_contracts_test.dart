import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';

void main() {
  group('domain identifiers', () {
    test('are type-specific values', () {
      const messageId = MessageId('message_123');
      const sameMessageId = MessageId('message_123');
      const threadId = ThreadId('message_123');

      expect(messageId, sameMessageId);
      expect(messageId.hashCode, sameMessageId.hashCode);
      expect(messageId, isNot(threadId));
    });

    test('serialize as opaque strings', () {
      const accountId = AccountId('account_local');
      const folderId = FolderId('folder_inbox');
      const messageId = MessageId('message_10');
      const threadId = ThreadId('thread_abc');
      const draftId = DraftId('draft_reply');

      expect(AccountId.fromJson(accountId.toJson()), accountId);
      expect(FolderId.fromJson(folderId.toJson()), folderId);
      expect(MessageId.fromJson(messageId.toJson()), messageId);
      expect(ThreadId.fromJson(threadId.toJson()), threadId);
      expect(DraftId.fromJson(draftId.toJson()), draftId);
    });
  });

  group('evidence references', () {
    test('round-trip message evidence', () {
      const evidence = EvidenceRef(
        messageId: MessageId('message_10'),
        excerpt: 'Reply by 27 June.',
        startOffset: 42,
        endOffset: 59,
      );

      expect(EvidenceRef.fromJson(evidence.toJson()), evidence);
      expect(evidence.toJson(), <String, Object?>{
        'message_id': 'message_10',
        'excerpt': 'Reply by 27 June.',
        'start_offset': 42,
        'end_offset': 59,
      });
    });
  });

  group('domain failures', () {
    test('round-trip typed failures', () {
      const failure = DomainFailure(
        category: FailureCategory.tls,
        code: 'certificate_mismatch',
        message: 'The mail server certificate does not match the host.',
        retryable: false,
        context: <String, String>{'host': 'imap.example.com'},
      );

      expect(DomainFailure.fromJson(failure.toJson()), failure);
      expect(failure.toJson(), <String, Object?>{
        'category': 'tls',
        'message': 'The mail server certificate does not match the host.',
        'code': 'certificate_mismatch',
        'retryable': false,
        'context': <String, String>{'host': 'imap.example.com'},
      });
    });

    test('can represent retryable local AI runtime failures', () {
      const failure = DomainFailure(
        category: FailureCategory.localAiUnavailable,
        message: 'The local model runtime is not available.',
        retryable: true,
      );

      expect(failure.category, FailureCategory.localAiUnavailable);
      expect(failure.retryable, isTrue);
      expect(DomainFailure.fromJson(failure.toJson()), failure);
    });
  });
}
