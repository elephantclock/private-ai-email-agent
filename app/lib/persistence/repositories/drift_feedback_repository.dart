import 'dart:convert';

import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';

final class DriftFeedbackRepository implements FeedbackRepository {
  const DriftFeedbackRepository(this._database);

  final AppDatabase _database;

  @override
  Future<DomainResult<void>> saveFeedback(FeedbackRecord feedback) async {
    try {
      await _database
          .into(_database.feedbackEntries)
          .insert(
            FeedbackEntriesCompanion.insert(
              payloadJson: jsonEncode(<String, Object?>{
                'target_type': feedback.targetType.name,
                'target_id': feedback.targetId,
                'kind': feedback.kind.name,
                'analysis_created_at': feedback.analysisCreatedAt
                    .toUtc()
                    .toIso8601String(),
                'created_at': feedback.createdAt.toUtc().toIso8601String(),
                if (feedback.note != null) 'note': feedback.note,
              }),
              createdAt: feedback.createdAt.toUtc(),
            ),
          );
      return const DomainSuccess<void>(null);
    } catch (error) {
      return DomainFailureResult<void>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'could not save feedback',
          code: error.runtimeType.toString(),
        ),
      );
    }
  }
}
