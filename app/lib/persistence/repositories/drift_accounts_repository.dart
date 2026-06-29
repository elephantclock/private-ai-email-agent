import 'package:drift/drift.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';
import 'package:private_email_agent/persistence/mappers/cache_mappers.dart';

/// Drift-backed [AccountsRepository] — the durable account list.
final class DriftAccountsRepository implements AccountsRepository {
  DriftAccountsRepository(
    this._db, {
    CacheMappers mappers = const CacheMappers(),
  }) : _mappers = mappers;

  final AppDatabase _db;
  final CacheMappers _mappers;

  @override
  Future<DomainResult<AccountRecord>> saveAccount(AccountRecord account) async {
    try {
      await _db
          .into(_db.accounts)
          .insertOnConflictUpdate(_mappers.accountToRow(account));
      return DomainSuccess<AccountRecord>(account);
    } catch (error) {
      return DomainFailureResult<AccountRecord>(
        _storageFailure(error, 'save account'),
      );
    }
  }

  @override
  Future<DomainResult<List<AccountRecord>>> loadAccounts() async {
    try {
      final rows = await (_db.select(
        _db.accounts,
      )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
      return DomainSuccess<List<AccountRecord>>(
        rows.map(_mappers.accountFromRow).toList(growable: false),
      );
    } catch (error) {
      return DomainFailureResult<List<AccountRecord>>(
        _storageFailure(error, 'load accounts'),
      );
    }
  }

  @override
  Future<DomainResult<void>> removeAccount(AccountId accountId) async {
    try {
      await (_db.delete(
        _db.accounts,
      )..where((t) => t.id.equals(accountId.value))).go();
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'remove account'),
      );
    }
  }

  DomainFailure _storageFailure(Object error, String what) => DomainFailure(
    category: FailureCategory.storage,
    message: 'could not $what',
    code: error.runtimeType.toString(),
  );
}
