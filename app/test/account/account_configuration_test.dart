import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';

import 'account_test_support.dart';

void main() {
  const imapSecret = 'imap-pa55word';
  const smtpSecret = 'smtp-pa55word';

  group('SecureCredentialStore', () {
    test('round-trips a secret through the secret store', () async {
      final store = SecureCredentialStore(InMemorySecretStore());
      const ref = CredentialRef('ref_1');

      expect(await store.resolveSecret(ref), isNull);
      await store.writeSecret(ref, 'top-secret');
      expect(await store.hasSecret(ref), isTrue);
      expect(await store.resolveSecret(ref), 'top-secret');

      await store.deleteSecret(ref);
      expect(await store.hasSecret(ref), isFalse);
      expect(await store.resolveSecret(ref), isNull);
    });

    test('namespaces keys so the raw ref is not the storage key', () async {
      final secrets = InMemorySecretStore();
      final store = SecureCredentialStore(secrets);
      await store.writeSecret(const CredentialRef('ref_1'), 'top-secret');

      expect(await secrets.read('ref_1'), isNull);
    });
  });

  group('AccountConfigurationService.storeCredentials', () {
    test('writes both secrets under their refs, nothing else', () async {
      final secrets = InMemorySecretStore();
      final credentials = SecureCredentialStore(secrets);
      final accountStore = InMemoryMailAccountConfigStore();
      final accounts = InMemoryAccountsRepository();
      final service = AccountConfigurationService(
        credentials: credentials,
        accountStore: accountStore,
        accounts: accounts,
      );

      final result = await service.storeCredentials(
        config: testAccountConfig(),
        imapSecret: imapSecret,
        smtpSecret: smtpSecret,
      );
      expect(result, isA<DomainSuccess<void>>());

      expect(
        await credentials.resolveSecret(
          const CredentialRef('secure_store_imap'),
        ),
        imapSecret,
      );
      expect(
        await credentials.resolveSecret(
          const CredentialRef('secure_store_smtp'),
        ),
        smtpSecret,
      );

      // No metadata or record is created during offline setup.
      final id = deriveMailAccountId(testAccountConfig());
      expect(await accountStore.findById(id), isNull);
      expect(
        ((await accounts.loadAccounts()) as DomainSuccess<List<AccountRecord>>)
            .value,
        isEmpty,
      );
    });
  });

  group('AccountConfigurationService.persistValidated', () {
    test(
      'registers the config and saves a record under the derived id',
      () async {
        final accountStore = InMemoryMailAccountConfigStore();
        final accounts = InMemoryAccountsRepository();
        final service = AccountConfigurationService(
          credentials: SecureCredentialStore(InMemorySecretStore()),
          accountStore: accountStore,
          accounts: accounts,
          clock: () => DateTime.utc(2026, 6, 27),
        );

        final config = testAccountConfig();
        final record =
            (await service.persistValidated(config)
                    as DomainSuccess<AccountRecord>)
                .value;

        expect(record.id, deriveMailAccountId(config));
        expect(record.displayName, config.displayName);
        expect(record.createdAt, DateTime.utc(2026, 6, 27));
        // Config is registered for the provider, and the record is in the list.
        expect(await accountStore.findById(record.id), isNotNull);
        expect(
          ((await accounts.loadAccounts())
                  as DomainSuccess<List<AccountRecord>>)
              .value
              .single
              .id,
          record.id,
        );
        // The record never carries a secret.
        expect(record.toString(), isNot(contains(imapSecret)));
      },
    );
  });
}
