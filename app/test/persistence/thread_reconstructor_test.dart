import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';

import 'persistence_test_support.dart';

void main() {
  const reconstructor = ThreadReconstructor();

  test('References and In-Reply-To join a thread deterministically', () {
    final root = _message(
      1,
      internetMessageId: '<root@example.com>',
      subject: 'Project update',
      from: 'alice@example.com',
      to: 'user@example.com',
    );
    final reply = _message(
      2,
      internetMessageId: '<reply@example.com>',
      inReplyTo: '<root@example.com>',
      references: const ['<root@example.com>'],
      subject: 'Re: Project update',
      from: 'user@example.com',
      to: 'alice@example.com',
    );

    final result = reconstructor.reconstruct([reply, root]);

    expect(result[0].threadId, isNotNull);
    expect(result[0].threadId, result[1].threadId);
    expect(
      reconstructor.reconstruct([root, reply]).map((m) => m.threadId),
      result.map((m) => m.threadId),
    );
  });

  test(
    'subject fallback joins swapped participants but not unrelated mail',
    () {
      final first = _message(
        1,
        subject: 'Quarterly review',
        from: 'alice@example.com',
        to: 'user@example.com',
      );
      final reply = _message(
        2,
        subject: 'Fwd: Re: Quarterly review',
        from: 'user@example.com',
        to: 'alice@example.com',
      );
      final unrelated = _message(
        3,
        subject: 'Quarterly review',
        from: 'bob@example.com',
        to: 'user@example.com',
      );

      final reconstruction = reconstructor.reconstructDetailed([
        first,
        reply,
        unrelated,
      ]);
      final result = reconstruction.messages;

      expect(result[0].threadId, result[1].threadId);
      expect(result[2].threadId, isNot(result[0].threadId));
      expect(reconstruction.uncertainties, hasLength(1));
      expect(
        reconstruction.uncertainties.single.reason,
        ThreadGroupingUncertaintyReason.subjectParticipantFallback,
      );
    },
  );

  test('subject fallback does not join stale same-participant messages', () {
    final first = _message(
      1,
      subject: 'Quarterly review',
      from: 'alice@example.com',
      to: 'user@example.com',
      sentAt: DateTime.utc(2026, 1, 1),
    );
    final staleDuplicate = _message(
      2,
      subject: 'Re: Quarterly review',
      from: 'user@example.com',
      to: 'alice@example.com',
      sentAt: DateTime.utc(2026, 4, 1),
    );

    final result = reconstructor.reconstruct([first, staleDuplicate]);

    expect(result[0].threadId, isNot(result[1].threadId));
  });

  test('service persists message membership and thread metadata', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final cache = DriftMailCacheRepository(db);
    await cache.saveSyncBatch(
      MailSyncBatch(
        messages: [
          _message(
            1,
            internetMessageId: '<root@example.com>',
            subject: 'Project update',
            from: 'alice@example.com',
            to: 'user@example.com',
          ),
          _message(
            2,
            subject: 'Re: Project update',
            from: 'user@example.com',
            to: 'alice@example.com',
          ),
        ],
        checkpoints: const [],
      ),
    );

    final result = await ThreadReconstructionService(cache: cache)(
      testAccountId,
    );

    expect(result, isA<DomainSuccess<ThreadReconstructionResult>>());
    final threads = await db.select(db.threads).get();
    expect(threads, hasLength(1));
    expect(threads.single.messageCount, 2);
    expect(threads.single.normalizedSubject, 'project update');
    expect(threads.single.isUncertain, isTrue);
    final messages = await db.select(db.messages).get();
    expect(
      messages.every((message) => message.threadId == threads.single.id),
      isTrue,
    );
  });
}

MailMessageEnvelope _message(
  int uid, {
  required String subject,
  required String from,
  required String to,
  String? internetMessageId,
  String? inReplyTo,
  List<String> references = const [],
  DateTime? sentAt,
}) => MailMessageEnvelope(
  id: messageId(uid),
  accountId: testAccountId,
  folderId: inboxFolderId(),
  internetMessageId: internetMessageId,
  inReplyTo: inReplyTo,
  references: references,
  subject: subject,
  from: EmailAddress(address: from),
  to: [EmailAddress(address: to)],
  sentAt: sentAt ?? DateTime.utc(2026, 6, 27).add(Duration(minutes: uid)),
  receivedAt: sentAt ?? DateTime.utc(2026, 6, 27).add(Duration(minutes: uid)),
  flags: const {},
);
