import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

MailAccountConfig testAccountConfig() => const MailAccountConfig(
  displayName: 'Test User',
  emailAddress: EmailAddress(address: 'user@example.com'),
  imap: MailEndpointConfig(
    host: 'imap.example.com',
    port: 993,
    tlsMode: MailTlsMode.implicitTls,
    username: 'user@example.com',
    credentialRef: CredentialRef('secure_store_imap'),
  ),
  smtp: MailEndpointConfig(
    host: 'smtp.example.com',
    port: 587,
    tlsMode: MailTlsMode.startTls,
    username: 'user@example.com',
    credentialRef: CredentialRef('secure_store_smtp'),
  ),
);

/// In-memory [AccountsRepository] for tests (the durable Drift impl is P6).
final class InMemoryAccountsRepository implements AccountsRepository {
  final List<AccountRecord> _records = <AccountRecord>[];

  @override
  Future<DomainResult<AccountRecord>> saveAccount(AccountRecord account) async {
    _records
      ..removeWhere((existing) => existing.id == account.id)
      ..add(account);
    return DomainSuccess<AccountRecord>(account);
  }

  @override
  Future<DomainResult<List<AccountRecord>>> loadAccounts() async =>
      DomainSuccess<List<AccountRecord>>(List<AccountRecord>.of(_records));

  @override
  Future<DomainResult<void>> removeAccount(AccountId accountId) async {
    _records.removeWhere((record) => record.id == accountId);
    return const DomainSuccess<void>(null);
  }
}

/// [MailProvider] stub whose only useful method is account validation; the rest
/// throw because the account use cases never call them.
final class StubMailProvider implements MailProvider {
  const StubMailProvider(this._validationResult);

  final DomainResult<AccountValidation> _validationResult;

  @override
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  ) async => _validationResult;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not stubbed');
}

AccountValidation successfulValidation(MailAccountConfig config) =>
    AccountValidation(
      accountId: deriveMailAccountId(config),
      folders: const <MailFolder>[],
      imapCapabilities: const <String>['IMAP4rev1'],
      smtpCapabilities: const <String>['STARTTLS'],
    );
