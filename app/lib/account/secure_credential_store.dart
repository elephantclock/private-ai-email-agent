import 'package:private_email_agent/account/secret_store.dart';
import 'package:private_email_agent/mail/domain/mail_models.dart';
import 'package:private_email_agent/mail/infrastructure/mail_credential_resolver.dart';

/// Stores and resolves mail credentials in the platform secure store.
///
/// This is the production [MailCredentialResolver]: the mail provider resolves
/// secrets through it just-in-time before authenticating. Secrets are keyed by
/// [CredentialRef] under a dedicated namespace and are never logged.
///
/// Account *metadata* (host/port/username/etc.) is deliberately not stored
/// here — only the secret values are. Separating the two is the point: the
/// secret never travels inside the configuration object.
final class SecureCredentialStore implements MailCredentialResolver {
  const SecureCredentialStore(this._store);

  final SecretStore _store;

  static const String _prefix = 'mail_credential::';

  String _key(CredentialRef ref) => '$_prefix${ref.value}';

  /// Stores [secret] under [ref]. Overwrites any existing value.
  Future<void> writeSecret(CredentialRef ref, String secret) =>
      _store.write(_key(ref), secret);

  /// Removes the secret stored under [ref], if any.
  Future<void> deleteSecret(CredentialRef ref) => _store.delete(_key(ref));

  /// Whether a secret is stored under [ref].
  Future<bool> hasSecret(CredentialRef ref) => _store.containsKey(_key(ref));

  @override
  Future<String?> resolveSecret(CredentialRef ref) => _store.read(_key(ref));
}
