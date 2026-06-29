import 'dart:convert';

import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';
import 'package:private_email_agent/persistence/mappers/thread_analysis_codec.dart';
import 'package:private_email_agent/persistence/mappers/triage_codec.dart';

/// Drift-backed [AnalysesRepository].
///
/// [TriageResult] carries no account id, so the account is derived from
/// `provenance.includedMessageIds` (the analyzed messages, whose [MessageId]
/// encodes the account). The triage use case guarantees that list is populated.
final class DriftAnalysesRepository implements AnalysesRepository {
  DriftAnalysesRepository(
    this._db, {
    TriageCodec triageCodec = const TriageCodec(),
    ThreadAnalysisCodec threadAnalysisCodec = const ThreadAnalysisCodec(),
    MailLocatorCodec locatorCodec = const MailLocatorCodec(),
  }) : _triageCodec = triageCodec,
       _threadAnalysisCodec = threadAnalysisCodec,
       _locatorCodec = locatorCodec;

  final AppDatabase _db;
  final TriageCodec _triageCodec;
  final ThreadAnalysisCodec _threadAnalysisCodec;
  final MailLocatorCodec _locatorCodec;

  @override
  Future<DomainResult<void>> saveTriageResult(TriageResult result) async {
    final accountId = _accountIdOf(result);
    if (accountId == null) {
      return DomainFailureResult<void>(
        DomainFailure(
          category: FailureCategory.storage,
          message:
              'cannot persist triage result without an identifiable account',
          code: 'triage_account_unknown',
        ),
      );
    }
    try {
      await _db
          .into(_db.triageResults)
          .insertOnConflictUpdate(
            TriageResultsCompanion.insert(
              accountId: accountId.value,
              payloadJson: jsonEncode(_triageCodec.toJson(result)),
              createdAt: result.provenance.createdAt,
            ),
          );
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(_storageFailure(error, 'save triage'));
    }
  }

  @override
  Future<DomainResult<TriageResult>> loadLatestTriage(
    AccountId accountId,
  ) async {
    try {
      final row = await (_db.select(
        _db.triageResults,
      )..where((t) => t.accountId.equals(accountId.value))).getSingleOrNull();
      if (row == null) {
        return DomainFailureResult<TriageResult>(
          DomainFailure(
            category: FailureCategory.storage,
            message: 'no triage result cached',
            code: 'triage_not_cached',
            context: <String, String>{'accountId': accountId.value},
          ),
        );
      }
      return _triageCodec.fromJson(
        jsonDecode(row.payloadJson) as Map<String, Object?>,
      );
    } catch (error) {
      return DomainFailureResult<TriageResult>(
        _storageFailure(error, 'load triage'),
      );
    }
  }

  @override
  Future<DomainResult<void>> saveThreadAnalysis(
    ThreadAnalysisResult result,
  ) async {
    try {
      await _db
          .into(_db.threadAnalyses)
          .insertOnConflictUpdate(
            ThreadAnalysesCompanion.insert(
              threadId: result.threadId.value,
              payloadJson: jsonEncode(_threadAnalysisCodec.toJson(result)),
              createdAt: result.provenance.createdAt,
            ),
          );
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        _storageFailure(error, 'save thread analysis'),
      );
    }
  }

  @override
  Future<DomainResult<ThreadAnalysisResult>> loadThreadAnalysis(
    ThreadId threadId,
  ) async {
    try {
      final row =
          await (_db.select(_db.threadAnalyses)
                ..where((table) => table.threadId.equals(threadId.value)))
              .getSingleOrNull();
      if (row == null) {
        return DomainFailureResult<ThreadAnalysisResult>(
          DomainFailure(
            category: FailureCategory.storage,
            message: 'no thread analysis cached',
            code: 'thread_analysis_not_cached',
            context: <String, String>{'threadId': threadId.value},
          ),
        );
      }
      return _threadAnalysisCodec.fromJson(
        jsonDecode(row.payloadJson) as Map<String, Object?>,
      );
    } catch (error) {
      return DomainFailureResult<ThreadAnalysisResult>(
        _storageFailure(error, 'load thread analysis'),
      );
    }
  }

  AccountId? _accountIdOf(TriageResult result) {
    for (final messageId in result.provenance.includedMessageIds) {
      try {
        return _locatorCodec.decodeMessageId(messageId).accountId;
      } on MailLocatorFormatException {
        continue;
      }
    }
    return null;
  }

  DomainFailure _storageFailure(Object error, String what) => DomainFailure(
    category: FailureCategory.storage,
    message: 'could not $what',
    code: error.runtimeType.toString(),
  );
}
