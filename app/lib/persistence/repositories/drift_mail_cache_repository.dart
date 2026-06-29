import 'package:drift/drift.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';
import 'package:private_email_agent/persistence/mappers/cache_mappers.dart';

/// Drift-backed [MailCacheRepository] — durable local mailbox cache.
final class DriftMailCacheRepository implements MailCacheRepository {
  DriftMailCacheRepository(
    this._db, {
    CacheMappers mappers = const CacheMappers(),
  }) : _mappers = mappers;

  final AppDatabase _db;
  final CacheMappers _mappers;

  @override
  Future<DomainResult<List<FolderSyncCheckpoint>>> loadSyncCheckpoints(
    AccountId accountId,
  ) async {
    try {
      final rows = await (_db.select(
        _db.syncCheckpoints,
      )..where((t) => t.accountId.equals(accountId.value))).get();
      return DomainSuccess<List<FolderSyncCheckpoint>>(
        rows.map(_mappers.checkpointFromRow).toList(growable: false),
      );
    } catch (error) {
      return DomainFailureResult<List<FolderSyncCheckpoint>>(
        _storageFailure(error, 'load sync checkpoints'),
      );
    }
  }

  @override
  Future<DomainResult<List<MailMessageEnvelope>>> loadAccountMessages(
    AccountId accountId,
  ) async {
    try {
      final rows =
          await (_db.select(_db.messages)
                ..where((t) => t.accountId.equals(accountId.value))
                ..orderBy([(t) => OrderingTerm.asc(t.sentAt)]))
              .get();
      return DomainSuccess<List<MailMessageEnvelope>>(
        rows.map(_mappers.messageFromRow).toList(growable: false),
      );
    } catch (error) {
      return DomainFailureResult<List<MailMessageEnvelope>>(
        _storageFailure(error, 'load account messages'),
      );
    }
  }

  /// Persists a sync batch atomically: messages, deletions, and checkpoint
  /// advances all commit together, so a partial failure never advances a
  /// folder cursor past unseen messages.
  @override
  Future<DomainResult<void>> saveSyncBatch(MailSyncBatch batch) async {
    try {
      await _db.transaction(() async {
        for (final message in batch.messages) {
          await _db
              .into(_db.messages)
              .insertOnConflictUpdate(_mappers.messageToRow(message));
        }
        for (final deleted in batch.deletedMessageIds) {
          await (_db.delete(
            _db.messages,
          )..where((t) => t.id.equals(deleted.value))).go();
          await (_db.delete(
            _db.messageContents,
          )..where((t) => t.messageId.equals(deleted.value))).go();
        }
        for (final checkpoint in batch.checkpoints) {
          await _db
              .into(_db.syncCheckpoints)
              .insertOnConflictUpdate(_mappers.checkpointToRow(checkpoint));
        }
      });
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'save sync batch'),
      );
    }
  }

  @override
  Future<DomainResult<void>> replaceAccountSync(
    AccountId accountId,
    MailSyncBatch batch,
  ) async {
    try {
      await _db.transaction(() async {
        final messageIds =
            await (_db.selectOnly(_db.messages)
                  ..addColumns([_db.messages.id])
                  ..where(_db.messages.accountId.equals(accountId.value)))
                .map((row) => row.read(_db.messages.id)!)
                .get();
        final threadIds =
            await (_db.selectOnly(_db.threads)
                  ..addColumns([_db.threads.id])
                  ..where(_db.threads.accountId.equals(accountId.value)))
                .map((row) => row.read(_db.threads.id)!)
                .get();
        if (messageIds.isNotEmpty) {
          await (_db.delete(
            _db.messageContents,
          )..where((t) => t.messageId.isIn(messageIds))).go();
        }
        if (threadIds.isNotEmpty) {
          await (_db.delete(
            _db.threadAnalyses,
          )..where((t) => t.threadId.isIn(threadIds))).go();
        }
        await (_db.delete(
          _db.triageResults,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.messages,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.threads,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.syncCheckpoints,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        for (final message in batch.messages) {
          if (message.accountId != accountId) {
            throw StateError('replacement batch contains another account');
          }
          await _db.into(_db.messages).insert(_mappers.messageToRow(message));
        }
        for (final checkpoint in batch.checkpoints) {
          final row = _mappers.checkpointToRow(checkpoint);
          if (row.accountId.value != accountId.value) {
            throw StateError(
              'replacement checkpoint belongs to another account',
            );
          }
          await _db.into(_db.syncCheckpoints).insert(row);
        }
      });
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'replace account sync'),
      );
    }
  }

  @override
  Future<DomainResult<void>> replaceThreadAssignments(
    AccountId accountId,
    List<MailMessageEnvelope> messages, {
    Set<ThreadId> uncertainThreadIds = const <ThreadId>{},
  }) async {
    try {
      await _db.transaction(() async {
        await (_db.delete(
          _db.threads,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        for (final message in messages) {
          if (message.accountId != accountId || message.threadId == null) {
            throw StateError('invalid reconstructed message');
          }
          await _db
              .into(_db.messages)
              .insertOnConflictUpdate(_mappers.messageToRow(message));
        }
        final grouped = <ThreadId, List<MailMessageEnvelope>>{};
        for (final message in messages) {
          grouped.putIfAbsent(message.threadId!, () => []).add(message);
        }
        if (!grouped.keys.toSet().containsAll(uncertainThreadIds)) {
          throw StateError('uncertainty references an unknown thread');
        }
        for (final entry in grouped.entries) {
          final sorted = entry.value
            ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
          await _db
              .into(_db.threads)
              .insert(
                ThreadsCompanion.insert(
                  id: entry.key.value,
                  accountId: accountId.value,
                  normalizedSubject: Value(
                    _normalizeSubject(entry.value.first.subject),
                  ),
                  isUncertain: Value(uncertainThreadIds.contains(entry.key)),
                  messageCount: Value(entry.value.length),
                  updatedAt: sorted.last.receivedAt,
                ),
              );
        }
      });
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'replace thread assignments'),
      );
    }
  }

  String _normalizeSubject(String subject) {
    var value = subject.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final prefix = RegExp(r'^(re|fw|fwd)\s*:\s*', caseSensitive: false);
    while (prefix.hasMatch(value)) {
      value = value.replaceFirst(prefix, '').trim();
    }
    return value;
  }

  /// Caches normalized message content so future reads can remain offline.
  @override
  Future<DomainResult<void>> cacheMessageContent(
    NormalizedMessageContent content,
  ) async {
    try {
      await _db
          .into(_db.messageContents)
          .insertOnConflictUpdate(_mappers.contentToRow(content));
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(_storageFailure(error, 'cache content'));
    }
  }

  @override
  Future<DomainResult<CachedThread>> loadThread(ThreadId threadId) async {
    try {
      final rows =
          await (_db.select(_db.messages)
                ..where((t) => t.threadId.equals(threadId.value))
                ..orderBy([(t) => OrderingTerm.asc(t.sentAt)]))
              .get();
      if (rows.isEmpty) {
        return DomainFailureResult<CachedThread>(
          DomainFailure(
            category: FailureCategory.storage,
            message: 'thread not cached',
            code: 'thread_not_cached',
            context: <String, String>{'threadId': threadId.value},
          ),
        );
      }
      return DomainSuccess<CachedThread>(
        CachedThread(
          threadId: threadId,
          messages: rows.map(_mappers.messageFromRow).toList(growable: false),
        ),
      );
    } catch (error) {
      return DomainFailureResult<CachedThread>(
        _storageFailure(error, 'load thread'),
      );
    }
  }

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    try {
      final row = await (_db.select(
        _db.messageContents,
      )..where((t) => t.messageId.equals(messageId.value))).getSingleOrNull();
      if (row == null) {
        return DomainFailureResult<NormalizedMessageContent>(
          DomainFailure(
            category: FailureCategory.storage,
            message: 'message content not cached',
            code: 'content_not_cached',
            context: <String, String>{'messageId': messageId.value},
          ),
        );
      }
      return DomainSuccess<NormalizedMessageContent>(
        _mappers.contentFromRow(row),
      );
    } catch (error) {
      return DomainFailureResult<NormalizedMessageContent>(
        _storageFailure(error, 'load message content'),
      );
    }
  }

  @override
  Future<DomainResult<void>> removeAccountCache(AccountId accountId) async {
    try {
      await _db.transaction(() async {
        final ids =
            await (_db.selectOnly(_db.messages)
                  ..addColumns([_db.messages.id])
                  ..where(_db.messages.accountId.equals(accountId.value)))
                .map((row) => row.read(_db.messages.id)!)
                .get();
        if (ids.isNotEmpty) {
          await (_db.delete(
            _db.messageContents,
          )..where((t) => t.messageId.isIn(ids))).go();
        }
        await (_db.delete(
          _db.messages,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.threads,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.syncCheckpoints,
        )..where((t) => t.accountId.equals(accountId.value))).go();
        await (_db.delete(
          _db.folders,
        )..where((t) => t.accountId.equals(accountId.value))).go();
      });
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'remove account cache'),
      );
    }
  }

  DomainFailure _storageFailure(Object error, String what) => DomainFailure(
    category: FailureCategory.storage,
    message: 'could not $what',
    code: error.runtimeType.toString(),
  );
}
