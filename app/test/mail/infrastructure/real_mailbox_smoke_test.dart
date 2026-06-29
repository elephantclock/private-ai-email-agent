@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';

/// ADR 0004 Layer 4: manually triggered smoke test against a developer-owned
/// mailbox. The test uses platform-validated TLS, fetches headers only, and
/// validates SMTP capabilities without submitting a message.
void main() {
  final enabled = Platform.environment['PEA_REAL_MAILBOX_IT'] == '1';

  group(
    'EnoughMailMailProvider against a real mailbox',
    () {
      test(
        'connects, discovers folders, fetches a recent window, and validates SMTP',
        () async {
          final environment = Platform.environment;
          final config = MailAccountConfig(
            displayName: 'Real mailbox smoke test',
            emailAddress: EmailAddress(
              address: _required(environment, 'PEA_REAL_MAILBOX_EMAIL'),
            ),
            imap: MailEndpointConfig(
              host: _required(environment, 'PEA_REAL_MAILBOX_IMAP_HOST'),
              port: _port(environment, 'PEA_REAL_MAILBOX_IMAP_PORT'),
              tlsMode: _tlsMode(environment, 'PEA_REAL_MAILBOX_IMAP_TLS'),
              username: _required(
                environment,
                'PEA_REAL_MAILBOX_IMAP_USERNAME',
              ),
              credentialRef: const CredentialRef('real-mailbox-imap'),
            ),
            smtp: MailEndpointConfig(
              host: _required(environment, 'PEA_REAL_MAILBOX_SMTP_HOST'),
              port: _port(environment, 'PEA_REAL_MAILBOX_SMTP_PORT'),
              tlsMode: _tlsMode(environment, 'PEA_REAL_MAILBOX_SMTP_TLS'),
              username: _required(
                environment,
                'PEA_REAL_MAILBOX_SMTP_USERNAME',
              ),
              credentialRef: const CredentialRef('real-mailbox-smtp'),
            ),
          );
          final accountId = EnoughMailMailProvider.deriveAccountId(config);
          final accountStore = InMemoryMailAccountConfigStore();
          await accountStore.put(accountId, config);
          final provider = EnoughMailMailProvider(
            credentials: InMemoryMailCredentialResolver(<String, String>{
              'real-mailbox-imap': _required(
                environment,
                'PEA_REAL_MAILBOX_IMAP_PASSWORD',
              ),
              'real-mailbox-smtp': _required(
                environment,
                'PEA_REAL_MAILBOX_SMTP_PASSWORD',
              ),
            }),
            accountStore: accountStore,
          );

          final validation = _success(
            await provider.validateAccountConfiguration(config),
            operation: 'account validation',
          );
          expect(validation.imapCapabilities, isNotEmpty);
          expect(validation.smtpCapabilities, isNotEmpty);
          expect(
            validation.folders.any(
              (folder) => folder.role == MailFolderRole.inbox,
            ),
            isTrue,
          );

          final tempDir = await Directory.systemTemp.createTemp(
            'pea_real_mailbox_cache_',
          );
          final databaseFile = File('${tempDir.path}/cache.sqlite');
          try {
            final database = AppDatabase.forTesting(
              NativeDatabase(databaseFile),
            );
            final cache = DriftMailCacheRepository(database);
            final batch = await runZoned(
              () async => _success(
                await MailboxSyncService(provider: provider, cache: cache)(
                  accountId,
                ),
                operation: 'recent-window sync',
              ),
              // enough_mail 2.1.7 prints malformed RFC 2047 header warnings
              // even when protocol logging is disabled. Live mailbox content
              // must never enter test logs, so discard package-originated
              // prints for FETCH.
              zoneSpecification: ZoneSpecification(
                print: (self, parent, zone, line) {},
              ),
            );
            expect(batch.partialFailures, isEmpty);
            expect(batch.messages, isNotEmpty);
            expect(batch.messages.length, lessThanOrEqualTo(1000));
            final expectedIds = batch.messages
                .map((message) => message.id.value)
                .toSet();
            await database.close();

            final reopened = AppDatabase.forTesting(
              NativeDatabase(databaseFile),
            );
            final reopenedCache = DriftMailCacheRepository(reopened);
            final cachedMessages = _success(
              await reopenedCache.loadAccountMessages(accountId),
              operation: 'reopened message cache',
            );
            expect(
              cachedMessages.map((message) => message.id.value).toSet(),
              expectedIds,
            );
            expect(
              _success(
                await reopenedCache.loadSyncCheckpoints(accountId),
                operation: 'reopened checkpoints',
              ),
              isNotEmpty,
            );
            final threadId = cachedMessages.first.threadId;
            expect(threadId, isNotNull);
            expect(
              _success(
                await reopenedCache.loadThread(threadId!),
                operation: 'reopened thread',
              ).messages,
              isNotEmpty,
            );
            await reopened.close();
          } finally {
            await tempDir.delete(recursive: true);
          }
        },
      );
    },
    skip: enabled
        ? false
        : 'live smoke test: configure real-mailbox.env and run '
              '`make real-mailbox-smoke`',
  );
}

String _required(Map<String, String> environment, String name) {
  final value = environment[name]?.trim();
  if (value == null || value.isEmpty) {
    throw StateError('missing required live-mailbox setting: $name');
  }
  return value;
}

int _port(Map<String, String> environment, String name) {
  final value = int.tryParse(_required(environment, name));
  if (value == null || value < 1 || value > 65535) {
    throw StateError('invalid live-mailbox port: $name');
  }
  return value;
}

MailTlsMode _tlsMode(Map<String, String> environment, String name) {
  return switch (_required(environment, name)) {
    'implicit' => MailTlsMode.implicitTls,
    'starttls' => MailTlsMode.startTls,
    _ => throw StateError(
      'invalid live-mailbox TLS mode for $name; use implicit or starttls',
    ),
  };
}

T _success<T>(DomainResult<T> result, {required String operation}) {
  if (result is DomainSuccess<T>) {
    return result.value;
  }
  final failure = (result as DomainFailureResult<T>).failure;
  fail(
    '$operation failed: category=${failure.category.name}, '
    'code=${failure.code ?? 'none'}, retryable=${failure.retryable}',
  );
}
