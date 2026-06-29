import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';
import 'package:private_email_agent/persistence/persistence.dart';

import 'account_test_support.dart';

void main() {
  ({
    AccountConfigurationService service,
    InMemoryMailAccountConfigStore accountStore,
    InMemoryAccountsRepository accounts,
  })
  buildService() {
    final accountStore = InMemoryMailAccountConfigStore();
    final accounts = InMemoryAccountsRepository();
    final service = AccountConfigurationService(
      credentials: SecureCredentialStore(InMemorySecretStore()),
      accountStore: accountStore,
      accounts: accounts,
      clock: () => DateTime.utc(2026, 6, 27),
    );
    return (service: service, accountStore: accountStore, accounts: accounts);
  }

  group('ConnectAccountUseCaseImpl', () {
    test(
      'validates, then persists the account under the validated id',
      () async {
        final deps = buildService();
        final config = testAccountConfig();
        final useCase = ConnectAccountUseCaseImpl(
          mailProvider: StubMailProvider(
            DomainSuccess<AccountValidation>(successfulValidation(config)),
          ),
          accountService: deps.service,
        );

        final record =
            (await useCase.call(config) as DomainSuccess<AccountRecord>).value;

        expect(record.id, deriveMailAccountId(config));
        expect(await deps.accountStore.findById(record.id), isNotNull);
        expect(
          ((await deps.accounts.loadAccounts())
                  as DomainSuccess<List<AccountRecord>>)
              .value
              .single
              .id,
          record.id,
        );
      },
    );

    test('returns the validation failure and persists nothing', () async {
      final deps = buildService();
      final config = testAccountConfig();
      const failure = DomainFailure(
        category: FailureCategory.authentication,
        message: 'authentication failed',
        code: 'auth',
      );
      final useCase = ConnectAccountUseCaseImpl(
        mailProvider: const StubMailProvider(
          DomainFailureResult<AccountValidation>(failure),
        ),
        accountService: deps.service,
      );

      final result = await useCase.call(config);
      expect(
        (result as DomainFailureResult<AccountRecord>).failure.category,
        FailureCategory.authentication,
      );
      // No partial persistence on a failed connect.
      expect(
        await deps.accountStore.findById(deriveMailAccountId(config)),
        isNull,
      );
      expect(
        ((await deps.accounts.loadAccounts())
                as DomainSuccess<List<AccountRecord>>)
            .value,
        isEmpty,
      );
    });
  });

  group('RemoveAccountUseCaseImpl', () {
    test('removes a previously connected account', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final credentials = SecureCredentialStore(InMemorySecretStore());
      final accountStore = DriftMailAccountConfigStore(database);
      final accounts = DriftAccountsRepository(database);
      final service = AccountConfigurationService(
        credentials: credentials,
        accountStore: accountStore,
        accounts: accounts,
      );
      final config = testAccountConfig();
      await service.storeCredentials(
        config: config,
        imapSecret: 'imap',
        smtpSecret: 'smtp',
      );
      final record =
          (await service.persistValidated(config)
                  as DomainSuccess<AccountRecord>)
              .value;

      final useCase = RemoveAccountUseCaseImpl(
        CompleteAccountRemovalService(
          database: database,
          credentials: credentials,
        ),
      );
      final result = await useCase.call(record.id);

      final report = (result as DomainSuccess<AccountRemovalReport>).value;
      expect(report.complete, isTrue);
      expect(await accountStore.findById(record.id), isNull);
    });

    test('fails for an unknown account', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final useCase = RemoveAccountUseCaseImpl(
        CompleteAccountRemovalService(
          database: database,
          credentials: SecureCredentialStore(InMemorySecretStore()),
        ),
      );
      final result = await useCase.call(const AccountId('missing'));
      expect(
        (result as DomainFailureResult<AccountRemovalReport>).failure.code,
        'unknown_account',
      );
    });
  });
}
