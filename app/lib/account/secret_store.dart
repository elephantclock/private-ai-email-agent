import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A minimal key/value secret store.
///
/// This abstraction exists so credential logic can be unit-tested without a
/// platform channel (the real backend is the macOS Keychain, which is not
/// available under `flutter test`). Implementations must never log secret
/// values.
abstract interface class SecretStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  Future<bool> containsKey(String key);
}

/// Production [SecretStore] backed by the platform secure store
/// (`flutter_secure_storage`). On macOS this is the data-protection Keychain.
///
/// Secrets stay on-device: `synchronizable` defaults to `false`, so nothing is
/// pushed to iCloud Keychain — consistent with ADR 0005's no-egress posture.
///
/// The data-protection Keychain requires the app to be code-signed with a
/// team-prefixed `keychain-access-groups` entitlement (see
/// `macos/Runner/*.entitlements` and `DEVELOPMENT_TEAM`). Without it, Keychain
/// writes fail with `errSecMissingEntitlement` (-34018). Verified on a
/// signed macOS build via `integration_test/keychain_round_trip_test.dart`.
final class FlutterSecureStorageSecretStore implements SecretStore {
  const FlutterSecureStorageSecretStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<bool> containsKey(String key) => _storage.containsKey(key: key);
}

/// In-memory [SecretStore] for tests and local development only.
///
/// NOT for production: secrets live in plain process memory with no platform
/// protection.
final class InMemorySecretStore implements SecretStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<bool> containsKey(String key) async => _values.containsKey(key);
}
