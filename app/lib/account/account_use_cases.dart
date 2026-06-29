import 'package:private_email_agent/account/account_configuration_service.dart';
import 'package:private_email_agent/account/complete_account_removal_service.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/application/use_cases.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

/// Validates a mail account against the server and, on success, persists it.
///
/// The credential the config's [CredentialRef]s point at must already be in the
/// secure store (written by [AccountConfigurationService.storeCredentials]
/// during offline setup) so the provider can authenticate. The account id is
/// taken from the validation result, which is the same `deriveMailAccountId`
/// value the service persists under.
final class ConnectAccountUseCaseImpl implements ConnectAccountUseCase {
  const ConnectAccountUseCaseImpl({
    required MailProvider mailProvider,
    required AccountConfigurationService accountService,
  }) : _mailProvider = mailProvider,
       _accountService = accountService;

  final MailProvider _mailProvider;
  final AccountConfigurationService _accountService;

  @override
  Future<DomainResult<AccountRecord>> call(MailAccountConfig config) async {
    final validation = await _mailProvider.validateAccountConfiguration(config);
    if (validation is DomainFailureResult<AccountValidation>) {
      return DomainFailureResult<AccountRecord>(validation.failure);
    }
    return _accountService.persistValidated(config);
  }
}

/// Removes an account: its secrets, metadata, and stored record.
final class RemoveAccountUseCaseImpl implements RemoveAccountUseCase {
  const RemoveAccountUseCaseImpl(this._removalService);

  final CompleteAccountRemovalService _removalService;

  @override
  Future<DomainResult<AccountRemovalReport>> call(AccountId accountId) =>
      _removalService.remove(accountId);
}
