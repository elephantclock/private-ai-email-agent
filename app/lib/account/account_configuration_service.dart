import 'package:private_email_agent/account/secure_credential_store.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_account_config_store.dart';

/// Owns the local side of account configuration: credential storage, account
/// metadata, and the durable account list — keeping secrets and metadata apart.
///
/// Responsibilities are split so each store has a single writer and an
/// unvalidated [AccountRecord] is never minted:
///
/// - [storeCredentials] (offline setup): plaintext secrets → secure store only.
/// - [persistValidated] (after a successful online validation): register the
///   [MailAccountConfig] for the provider to resolve, mint the [AccountRecord]
///   from the derived id, and save it to the [AccountsRepository].
///
/// The [AccountId] always comes from [deriveMailAccountId], so it matches the
/// id the mail provider issues from `validateAccountConfiguration`.
/// Complete removal is intentionally owned by `CompleteAccountRemovalService`;
/// configuration removal alone would leave cached mailbox-derived data behind.
final class AccountConfigurationService {
  AccountConfigurationService({
    required SecureCredentialStore credentials,
    required MutableMailAccountConfigStore accountStore,
    required AccountsRepository accounts,
    DateTime Function()? clock,
  }) : _credentials = credentials,
       _accountStore = accountStore,
       _accounts = accounts,
       _clock = clock ?? DateTime.now;

  final SecureCredentialStore _credentials;
  final MutableMailAccountConfigStore _accountStore;
  final AccountsRepository _accounts;
  final DateTime Function() _clock;

  /// Writes the IMAP/SMTP secrets to the secure store under their refs.
  ///
  /// This is the offline setup step; it stores no metadata and validates
  /// nothing. Call it before connecting so the secret the [CredentialRef]
  /// points at exists when the provider authenticates.
  Future<DomainResult<void>> storeCredentials({
    required MailAccountConfig config,
    required String imapSecret,
    required String smtpSecret,
  }) async {
    try {
      await _credentials.writeSecret(config.imap.credentialRef, imapSecret);
      await _credentials.writeSecret(config.smtp.credentialRef, smtpSecret);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'store credentials'),
      );
    }
    return const DomainSuccess<void>(null);
  }

  /// Removes credentials written for a setup attempt that did not validate.
  Future<DomainResult<void>> discardCredentials(
    MailAccountConfig config,
  ) async {
    try {
      await _credentials.deleteSecret(config.imap.credentialRef);
      await _credentials.deleteSecret(config.smtp.credentialRef);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'discard unvalidated credentials'),
      );
    }
    return const DomainSuccess<void>(null);
  }

  /// Persists a configuration that has already validated online: registers it
  /// for the provider and saves the resulting [AccountRecord].
  Future<DomainResult<AccountRecord>> persistValidated(
    MailAccountConfig config,
  ) async {
    // This equals the provider's `validation.accountId` by construction (both
    // derive it the same way). If the provider ever issues a server-assigned
    // id instead, thread that id through from connect rather than re-deriving.
    final accountId = deriveMailAccountId(config);
    try {
      await _accountStore.put(accountId, config);
    } catch (error) {
      return DomainFailureResult<AccountRecord>(
        _storageFailure(error, 'persist account'),
      );
    }
    return _accounts.saveAccount(
      AccountRecord(
        id: accountId,
        displayName: config.displayName,
        emailAddress: config.emailAddress,
        createdAt: _clock(),
      ),
    );
  }

  DomainFailure _storageFailure(Object error, String what) => DomainFailure(
    category: FailureCategory.storage,
    message: 'could not $what',
    code: error.runtimeType.toString(),
  );
}
