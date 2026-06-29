import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_models.dart';

/// Looks up the [MailAccountConfig] for an already-validated [AccountId].
///
/// The [MailProvider] contract resolves several operations by [AccountId]
/// alone (folder discovery, sync). Those operations need the full endpoint
/// configuration, so the infrastructure layer reads it back through this store
/// rather than smuggling host/port/credential data inside the opaque id.
abstract interface class MailAccountConfigStore {
  /// Returns the configuration for [id], or `null` when it is unknown.
  Future<MailAccountConfig?> findById(AccountId id);
}

/// A [MailAccountConfigStore] that can also be written to.
///
/// The account-configuration layer registers and removes account metadata
/// through this; the mail provider only depends on the read-only
/// [MailAccountConfigStore]. The same instance satisfies both. A durable
/// implementation (Drift) replaces the in-memory one in P6.
abstract interface class MutableMailAccountConfigStore
    implements MailAccountConfigStore {
  Future<void> put(AccountId id, MailAccountConfig config);

  Future<void> remove(AccountId id);

  Future<List<AccountId>> loadAccountIds();
}

/// In-memory store for tests and local integration runs.
final class InMemoryMailAccountConfigStore
    implements MutableMailAccountConfigStore {
  final Map<AccountId, MailAccountConfig> _byId =
      <AccountId, MailAccountConfig>{};

  @override
  Future<void> put(AccountId id, MailAccountConfig config) async {
    _byId[id] = config;
  }

  @override
  Future<void> remove(AccountId id) async {
    _byId.remove(id);
  }

  @override
  Future<List<AccountId>> loadAccountIds() async => _byId.keys.toList();

  @override
  Future<MailAccountConfig?> findById(AccountId id) async => _byId[id];
}
