import 'dart:io';

/// Controls TLS certificate handling for IMAP/SMTP connections.
///
/// ADR 0001 requires implicit TLS or STARTTLS with platform certificate
/// validation and forbids permissive bad-certificate callbacks in production.
/// The default [MailTlsPolicy.platformValidated] honours that: it supplies a
/// `null` `onBadCertificate` callback so `dart:io` performs full platform
/// validation and rejects untrusted certificates.
///
/// [MailTlsPolicy.allowInvalidCertificates] exists solely so opt-in local
/// integration tests can talk to the Docker Mailserver's self-signed
/// certificate. It must never be constructed on a production code path.
final class MailTlsPolicy {
  const MailTlsPolicy._({required bool allowInvalidCertificates})
    : _allowInvalidCertificates = allowInvalidCertificates;

  /// Production-safe policy: certificates are validated by the platform.
  const MailTlsPolicy.platformValidated()
    : this._(allowInvalidCertificates: false);

  /// TEST/LOCAL ONLY: accept otherwise-untrusted certificates, e.g. the local
  /// Docker Mailserver self-signed certificate. Never use in production.
  const MailTlsPolicy.allowInvalidCertificates()
    : this._(allowInvalidCertificates: true);

  final bool _allowInvalidCertificates;

  /// Whether this policy tolerates invalid certificates (test-only).
  bool get allowsInvalidCertificates => _allowInvalidCertificates;

  /// The `onBadCertificate` callback for `enough_mail` clients.
  ///
  /// Returns `null` for the platform-validated policy so `dart:io` performs
  /// strict validation; only the explicit test-only policy returns a callback
  /// that accepts the presented certificate.
  bool Function(X509Certificate)? get onBadCertificate =>
      _allowInvalidCertificates ? (_) => true : null;
}
