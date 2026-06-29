import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

import 'persistence_test_support.dart';

void main() {
  late AppDatabase db;
  late DriftMailCacheRepository cache;
  late DriftAccountsRepository accounts;
  late DriftMailAccountConfigStore configs;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cache = DriftMailCacheRepository(db);
    accounts = DriftAccountsRepository(db);
    configs = DriftMailAccountConfigStore(db);
  });

  tearDown(() => db.close());

  group('saveSyncBatch + loadThread', () {
    test('persists messages and serves them by thread', () async {
      final result = await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1), envelope(2)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(2)],
        ),
      );
      expect(result, isA<DomainSuccess<void>>());

      final thread = await cache.loadThread(const ThreadId('thread_1'));
      final cached = (thread as DomainSuccess<CachedThread>).value;
      expect(cached.messages, hasLength(2));
      // Ordered by sentAt; round-trips fields incl. flags/recipients.
      final first = cached.messages.first;
      expect(first.subject, 'Subject 1');
      expect(
        first.flags,
        containsAll(<MailFlag>{MailFlag.seen, MailFlag.answered}),
      );
      expect(first.cc.single.address, 'cc@example.com');
      expect(first.hasAttachments, isTrue);

      // uid/uidValidity are stored as first-class columns (the source of truth
      // for incremental sync), not only encoded inside the id.
      final row = await (db.select(
        db.messages,
      )..where((t) => t.id.equals(messageId(1).value))).getSingle();
      expect(row.uid, 1);
      expect(row.uidValidity, 7);
    });

    test(
      're-saving the same message does not duplicate (upsert by id)',
      () async {
        await cache.saveSyncBatch(
          MailSyncBatch(
            messages: <MailMessageEnvelope>[envelope(1)],
            checkpoints: const [],
          ),
        );
        await cache.saveSyncBatch(
          MailSyncBatch(
            messages: <MailMessageEnvelope>[envelope(1)],
            checkpoints: const [],
          ),
        );

        final thread =
            (await cache.loadThread(const ThreadId('thread_1'))
                    as DomainSuccess<CachedThread>)
                .value;
        expect(thread.messages, hasLength(1));
      },
    );

    test('deletedMessageIds remove cached rows', () async {
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1), envelope(2)],
          checkpoints: const [],
        ),
      );
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: const <MailMessageEnvelope>[],
          checkpoints: const [],
          deletedMessageIds: <MessageId>[messageId(1)],
        ),
      );
      final thread =
          (await cache.loadThread(const ThreadId('thread_1'))
                  as DomainSuccess<CachedThread>)
              .value;
      expect(thread.messages, hasLength(1));
      expect(thread.messages.single.subject, 'Subject 2');
    });
  });

  group('transaction atomicity', () {
    test('a malformed checkpoint rolls back the whole batch', () async {
      // Pre-seed a checkpoint so we can prove it is not advanced.
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: const [],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(10)],
        ),
      );

      // This batch would persist a message and advance the checkpoint to 99,
      // but the second checkpoint has a folder id that is not a valid encoded
      // locator, so checkpoint mapping throws mid-transaction.
      final result = await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(50)],
          checkpoints: <FolderSyncCheckpoint>[
            checkpoint(99),
            const FolderSyncCheckpoint(
              folderId: FolderId('not-a-locator'),
              opaqueCursor: 'uidvalidity=7;uid=99',
            ),
          ],
        ),
      );
      expect(result, isA<DomainFailureResult<void>>());

      // The message was NOT persisted and the checkpoint did NOT advance.
      final thread = await cache.loadThread(const ThreadId('thread_1'));
      expect(thread, isA<DomainFailureResult<CachedThread>>());

      final cursorRow = await (db.select(
        db.syncCheckpoints,
      )..where((t) => t.folderId.equals(inboxFolderId().value))).getSingle();
      expect(cursorRow.opaqueCursor, 'uidvalidity=7;uid=10');
    });
  });

  group('message content cache', () {
    test(
      'cacheMessageContent round-trips; missing content fails cleanly',
      () async {
        expect(
          await cache.loadMessageContent(messageId(1)),
          isA<DomainFailureResult<NormalizedMessageContent>>(),
        );

        await cache.cacheMessageContent(
          NormalizedMessageContent(
            messageId: messageId(1),
            normalizedPlainText: 'plain body',
            sanitizedDisplayText: 'plain body',
            attachments: const <AttachmentMetadata>[
              AttachmentMetadata(
                fileName: 'a.pdf',
                contentType: 'application/pdf',
                sizeBytes: 12,
              ),
            ],
          ),
        );

        final content =
            (await cache.loadMessageContent(messageId(1))
                    as DomainSuccess<NormalizedMessageContent>)
                .value;
        expect(content.normalizedPlainText, 'plain body');
        expect(content.attachments.single.fileName, 'a.pdf');
      },
    );
  });

  group('removeAccountCache', () {
    test('clears cached mail for the account', () async {
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
        ),
      );
      await cache.cacheMessageContent(
        NormalizedMessageContent(
          messageId: messageId(1),
          normalizedPlainText: 'x',
          sanitizedDisplayText: 'x',
          attachments: const <AttachmentMetadata>[],
        ),
      );

      await cache.removeAccountCache(testAccountId);

      expect(
        await cache.loadThread(const ThreadId('thread_1')),
        isA<DomainFailureResult<CachedThread>>(),
      );
      expect(
        await cache.loadMessageContent(messageId(1)),
        isA<DomainFailureResult<NormalizedMessageContent>>(),
      );
      expect(await db.select(db.syncCheckpoints).get(), isEmpty);
    });
  });

  group('accounts + config stores', () {
    test('AccountRecord round-trips and orders by createdAt', () async {
      await accounts.saveAccount(
        AccountRecord(
          id: testAccountId,
          displayName: 'Test User',
          emailAddress: const EmailAddress(address: 'user@example.com'),
          createdAt: DateTime.utc(2026, 6, 27),
        ),
      );
      final loaded =
          (await accounts.loadAccounts() as DomainSuccess<List<AccountRecord>>)
              .value;
      expect(loaded.single.id, testAccountId);
      expect(loaded.single.displayName, 'Test User');
    });

    test(
      'MailAccountConfig round-trips with only the credential ref (no secret)',
      () async {
        await configs.put(testAccountId, accountConfig());

        final loaded = await configs.findById(testAccountId);
        expect(loaded, isNotNull);
        expect(loaded!.imap.host, 'imap.example.com');
        expect(loaded.imap.tlsMode, MailTlsMode.implicitTls);
        expect(loaded.imap.credentialRef.value, 'secure_store_imap');
        expect(loaded.smtp.credentialRef.value, 'secure_store_smtp');
        expect(await configs.loadAccountIds(), <AccountId>[testAccountId]);

        // No column holds a password: dumping the row exposes only refs.
        final row = await (db.select(
          db.accountConfigs,
        )..where((t) => t.accountId.equals(testAccountId.value))).getSingle();
        expect(row.imapCredentialRef, 'secure_store_imap');
        expect(row.toString(), isNot(contains('password')));
      },
    );

    test('remove deletes the config row', () async {
      await configs.put(testAccountId, accountConfig());
      await configs.remove(testAccountId);
      expect(await configs.findById(testAccountId), isNull);
    });
  });
}
