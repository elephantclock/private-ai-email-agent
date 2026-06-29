import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_account_config_store.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';
import 'package:private_email_agent/persistence/mappers/cache_mappers.dart';

/// Drift-backed [MutableMailAccountConfigStore] — durable endpoint metadata the
/// mail provider resolves account-scoped operations against.
///
/// Stores host/port/username and the secure-store *reference* only; the secret
/// itself never reaches the database.
final class DriftMailAccountConfigStore
    implements MutableMailAccountConfigStore {
  DriftMailAccountConfigStore(
    this._db, {
    CacheMappers mappers = const CacheMappers(),
  }) : _mappers = mappers;

  final AppDatabase _db;
  final CacheMappers _mappers;

  @override
  Future<void> put(AccountId id, MailAccountConfig config) async {
    await _db
        .into(_db.accountConfigs)
        .insertOnConflictUpdate(_mappers.configToRow(id, config));
  }

  @override
  Future<void> remove(AccountId id) async {
    await (_db.delete(
      _db.accountConfigs,
    )..where((t) => t.accountId.equals(id.value))).go();
  }

  @override
  Future<List<AccountId>> loadAccountIds() async {
    final rows =
        await (_db.selectOnly(_db.accountConfigs)
              ..addColumns([_db.accountConfigs.accountId]))
            .map((row) => row.read(_db.accountConfigs.accountId)!)
            .get();
    return rows.map(AccountId.new).toList(growable: false);
  }

  @override
  Future<MailAccountConfig?> findById(AccountId id) async {
    final row = await (_db.select(
      _db.accountConfigs,
    )..where((t) => t.accountId.equals(id.value))).getSingleOrNull();
    return row == null ? null : _mappers.configFromRow(row);
  }
}
