import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/database/app_database.dart'
    as db;
import 'package:private_email_agent/persistence/mappers/draft_codec.dart';

final class DriftDraftsRepository implements DraftsRepository {
  const DriftDraftsRepository(
    this._database, {
    DraftCodec codec = const DraftCodec(),
  }) : _codec = codec;

  final db.AppDatabase _database;
  final DraftCodec _codec;

  @override
  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft) async {
    try {
      final existingRow = await (_database.select(
        _database.localDrafts,
      )..where((table) => table.id.equals(draft.id.value))).getSingleOrNull();
      LocalDraft toStore;
      if (existingRow == null) {
        toStore = _withVersion(draft, version: 1, baseline: draft.baseline);
      } else {
        final decoded = _codec.fromJson(
          jsonDecode(existingRow.payloadJson) as Map<String, Object?>,
        );
        if (decoded is DomainFailureResult<LocalDraft>) {
          return decoded;
        }
        final existing = (decoded as DomainSuccess<LocalDraft>).value;
        toStore = _withVersion(
          draft,
          version: existing.version + 1,
          baseline: existing.baseline,
        );
      }

      await _database
          .into(_database.localDrafts)
          .insertOnConflictUpdate(
            db.LocalDraftsCompanion.insert(
              id: toStore.id.value,
              threadId: toStore.threadId.value,
              payloadJson: jsonEncode(_codec.toJson(toStore)),
              updatedAt: toStore.updatedAt.toUtc(),
            ),
          );
      return DomainSuccess<LocalDraft>(toStore);
    } on Object {
      return const DomainFailureResult<LocalDraft>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'could not save local draft',
          code: 'draft_save_failed',
        ),
      );
    }
  }

  @override
  Future<DomainResult<List<LocalDraft>>> loadDraftsForThread(
    ThreadId threadId,
  ) async {
    try {
      final rows =
          await (_database.select(_database.localDrafts)
                ..where((table) => table.threadId.equals(threadId.value))
                ..orderBy([
                  (table) => OrderingTerm.desc(table.updatedAt),
                  (table) => OrderingTerm.asc(table.id),
                ]))
              .get();
      final drafts = <LocalDraft>[];
      for (final row in rows) {
        final decoded = _codec.fromJson(
          jsonDecode(row.payloadJson) as Map<String, Object?>,
        );
        if (decoded is DomainFailureResult<LocalDraft>) {
          return DomainFailureResult<List<LocalDraft>>(decoded.failure);
        }
        drafts.add((decoded as DomainSuccess<LocalDraft>).value);
      }
      return DomainSuccess<List<LocalDraft>>(drafts);
    } on Object {
      return const DomainFailureResult<List<LocalDraft>>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'could not load local drafts',
          code: 'draft_load_failed',
        ),
      );
    }
  }

  @override
  Future<DomainResult<void>> deleteDraft(DraftId draftId) async {
    try {
      await (_database.delete(
        _database.localDrafts,
      )..where((table) => table.id.equals(draftId.value))).go();
      return const DomainSuccess<void>(null);
    } on Object {
      return const DomainFailureResult<void>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'could not delete local draft',
          code: 'draft_delete_failed',
        ),
      );
    }
  }

  LocalDraft _withVersion(
    LocalDraft draft, {
    required int version,
    required DraftBaseline baseline,
  }) => LocalDraft(
    id: draft.id,
    threadId: draft.threadId,
    fromIdentity: draft.fromIdentity,
    to: draft.to,
    cc: draft.cc,
    subject: draft.subject,
    bodyText: draft.bodyText,
    questionsAddressed: draft.questionsAddressed,
    commitments: draft.commitments,
    factsRequiringConfirmation: draft.factsRequiringConfirmation,
    evidence: draft.evidence,
    version: version,
    baseline: baseline,
    updatedAt: draft.updatedAt,
    provenance: draft.provenance,
  );
}
