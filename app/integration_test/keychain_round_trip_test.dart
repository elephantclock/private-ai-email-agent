@Tags(<String>['macos-keychain'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

/// Verifies the P3-T01 done-criterion "secrets round-trip through secure
/// storage" against the *real* platform secure store (macOS Keychain), which
/// unit tests cannot reach (no platform channel under `flutter test`).
///
/// Run on a macOS device:
///
/// ```bash
/// cd app && flutter test integration_test/keychain_round_trip_test.dart -d macos
/// ```
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test(
    'SecureCredentialStore round-trips a secret through the Keychain',
    () async {
      const credentials = SecureCredentialStore(
        FlutterSecureStorageSecretStore(),
      );
      final ref = CredentialRef(
        'pea_probe_${DateTime.now().microsecondsSinceEpoch}',
      );

      try {
        await credentials.writeSecret(ref, 'imap-secret');
        expect(await credentials.hasSecret(ref), isTrue);
        expect(await credentials.resolveSecret(ref), 'imap-secret');

        await credentials.deleteSecret(ref);
        expect(await credentials.hasSecret(ref), isFalse);
        expect(await credentials.resolveSecret(ref), isNull);
      } finally {
        await credentials.deleteSecret(ref);
      }
    },
  );

  test('resolving an unwritten ref returns null (no throw)', () async {
    const credentials = SecureCredentialStore(
      FlutterSecureStorageSecretStore(),
    );
    final ref = CredentialRef(
      'pea_absent_${DateTime.now().microsecondsSinceEpoch}',
    );

    expect(await credentials.hasSecret(ref), isFalse);
    expect(await credentials.resolveSecret(ref), isNull);
  });
}
