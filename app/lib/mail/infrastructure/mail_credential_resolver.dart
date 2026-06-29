import 'package:private_email_agent/mail/domain/mail_models.dart';

/// Resolves a [CredentialRef] to the secret it points at.
///
/// Mail configuration objects ([MailEndpointConfig]) only ever carry a
/// [CredentialRef], never a password. The infrastructure layer asks this
/// resolver for the actual secret immediately before authenticating and never
/// stores, returns, or logs it. Production implementations back this with the
/// platform secure store (P3-T01); tests provide an in-memory map.
abstract interface class MailCredentialResolver {
  /// Returns the secret for [ref], or `null` when it cannot be found.
  ///
  /// Implementations must not log the returned value.
  Future<String?> resolveSecret(CredentialRef ref);
}

/// In-memory resolver for tests and local integration runs only.
///
/// Never use this in production: it holds secrets in plain memory with no
/// platform protection.
final class InMemoryMailCredentialResolver implements MailCredentialResolver {
  InMemoryMailCredentialResolver(Map<String, String> secretsByRef)
    : _secretsByRef = Map<String, String>.unmodifiable(secretsByRef);

  final Map<String, String> _secretsByRef;

  @override
  Future<String?> resolveSecret(CredentialRef ref) async =>
      _secretsByRef[ref.value];
}
