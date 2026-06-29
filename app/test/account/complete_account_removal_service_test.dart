import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

import '../persistence/persistence_test_support.dart';

void main() {
  test(
    'removes secrets, cache, analyses, drafts, feedback, and metadata',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final credentials = SecureCredentialStore(InMemorySecretStore());
      final configStore = DriftMailAccountConfigStore(database);
      final accounts = DriftAccountsRepository(database);
      final cache = DriftMailCacheRepository(database);
      final config = accountConfig();
      await configStore.put(testAccountId, config);
      await accounts.saveAccount(
        AccountRecord(
          id: testAccountId,
          displayName: 'Test User',
          emailAddress: config.emailAddress,
          createdAt: DateTime.utc(2026, 6, 28),
        ),
      );
      await credentials.writeSecret(config.imap.credentialRef, 'imap-secret');
      await credentials.writeSecret(config.smtp.credentialRef, 'smtp-secret');
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
        ),
      );
      await cache.replaceThreadAssignments(testAccountId, <MailMessageEnvelope>[
        envelope(1),
      ]);
      await cache.cacheMessageContent(
        NormalizedMessageContent(
          messageId: messageId(1),
          normalizedPlainText: 'private body',
          sanitizedDisplayText: 'private body',
          attachments: const <AttachmentMetadata>[],
        ),
      );
      final analyzedAt = DateTime.utc(2026, 6, 28, 8);
      await database
          .into(database.triageResults)
          .insert(
            TriageResultsCompanion.insert(
              accountId: testAccountId.value,
              payloadJson: '{}',
              createdAt: analyzedAt,
            ),
          );
      await database
          .into(database.threadAnalyses)
          .insert(
            ThreadAnalysesCompanion.insert(
              threadId: 'thread_1',
              payloadJson: '{}',
              createdAt: analyzedAt,
            ),
          );
      await database
          .into(database.localDrafts)
          .insert(
            LocalDraftsCompanion.insert(
              id: 'draft_1',
              threadId: 'thread_1',
              payloadJson: '{}',
              updatedAt: analyzedAt,
            ),
          );
      await database
          .into(database.feedbackEntries)
          .insert(
            FeedbackEntriesCompanion.insert(
              payloadJson: jsonEncode(<String, Object?>{
                'target_type': 'threadAnalysis',
                'target_id': 'thread_1',
                'analysis_created_at': analyzedAt.toIso8601String(),
              }),
              createdAt: analyzedAt,
            ),
          );
      await database
          .into(database.feedbackEntries)
          .insert(
            FeedbackEntriesCompanion.insert(
              payloadJson: jsonEncode(<String, Object?>{
                'target_type': 'triageResult',
                'target_id': 'triage:${analyzedAt.toIso8601String()}',
                'analysis_created_at': analyzedAt.toIso8601String(),
              }),
              createdAt: analyzedAt,
            ),
          );

      final result = await CompleteAccountRemovalService(
        database: database,
        credentials: credentials,
      ).remove(testAccountId);

      final report = (result as DomainSuccess<AccountRemovalReport>).value;
      expect(report.complete, isTrue);
      expect(report.removed, AccountDataKind.values.toSet());
      expect(await credentials.hasSecret(config.imap.credentialRef), isFalse);
      expect(await credentials.hasSecret(config.smtp.credentialRef), isFalse);
      expect(await database.select(database.accounts).get(), isEmpty);
      expect(await database.select(database.accountConfigs).get(), isEmpty);
      expect(await database.select(database.messages).get(), isEmpty);
      expect(await database.select(database.messageContents).get(), isEmpty);
      expect(await database.select(database.threads).get(), isEmpty);
      expect(await database.select(database.syncCheckpoints).get(), isEmpty);
      expect(await database.select(database.triageResults).get(), isEmpty);
      expect(await database.select(database.threadAnalyses).get(), isEmpty);
      expect(await database.select(database.localDrafts).get(), isEmpty);
      expect(await database.select(database.feedbackEntries).get(), isEmpty);
    },
  );

  test(
    'reports credential and retained metadata after partial removal',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final secretStore = _DeleteFailingSecretStore();
      final credentials = SecureCredentialStore(secretStore);
      final config = accountConfig();
      await DriftMailAccountConfigStore(database).put(testAccountId, config);
      await DriftAccountsRepository(database).saveAccount(
        AccountRecord(
          id: testAccountId,
          displayName: 'Test User',
          emailAddress: config.emailAddress,
          createdAt: DateTime.utc(2026, 6, 28),
        ),
      );
      await credentials.writeSecret(config.imap.credentialRef, 'imap-secret');
      await credentials.writeSecret(config.smtp.credentialRef, 'smtp-secret');

      final result = await CompleteAccountRemovalService(
        database: database,
        credentials: credentials,
      ).remove(testAccountId);

      final report = (result as DomainSuccess<AccountRemovalReport>).value;
      expect(report.complete, isFalse);
      expect(report.remaining, <AccountDataKind>{
        AccountDataKind.secureStoreSecrets,
        AccountDataKind.accountMetadata,
      });
      expect(report.failures.keys, report.remaining);
      expect(await database.select(database.accounts).get(), hasLength(1));
      expect(
        await database.select(database.accountConfigs).get(),
        hasLength(1),
      );
    },
  );
}

final class _DeleteFailingSecretStore implements SecretStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<bool> containsKey(String key) async => _values.containsKey(key);

  @override
  Future<void> delete(String key) => throw StateError('Keychain unavailable');

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
