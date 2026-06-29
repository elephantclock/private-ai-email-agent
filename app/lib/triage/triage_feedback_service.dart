import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';

final class SaveTriageFeedbackService {
  SaveTriageFeedbackService({
    required FeedbackRepository repository,
    DateTime Function()? clock,
  }) : _repository = repository,
       _clock = clock ?? DateTime.now;

  final FeedbackRepository _repository;
  final DateTime Function() _clock;

  Future<DomainResult<void>> call({
    required TriageResult analysis,
    required FeedbackKind kind,
    TriageItem? item,
    String? note,
  }) {
    final supported = switch (kind) {
      FeedbackKind.mattered ||
      FeedbackKind.didNotNeedMe ||
      FeedbackKind.importantMissing => true,
      _ => false,
    };
    if (!supported) {
      return Future<DomainResult<void>>.value(
        const DomainFailureResult<void>(
          DomainFailure(
            category: FailureCategory.configuration,
            message: 'feedback kind is not valid for triage',
            code: 'triage_feedback_kind',
          ),
        ),
      );
    }
    if (kind != FeedbackKind.importantMissing && item == null) {
      return Future<DomainResult<void>>.value(
        const DomainFailureResult<void>(
          DomainFailure(
            category: FailureCategory.configuration,
            message: 'triage item feedback requires a selected item',
            code: 'triage_feedback_item_required',
          ),
        ),
      );
    }

    final analysisCreatedAt = analysis.provenance.createdAt.toUtc();
    return _repository.saveFeedback(
      FeedbackRecord(
        targetType: kind == FeedbackKind.importantMissing
            ? FeedbackTargetType.triageResult
            : FeedbackTargetType.triageItem,
        targetId: kind == FeedbackKind.importantMissing
            ? 'triage:${analysisCreatedAt.toIso8601String()}'
            : item!.threadId.value,
        kind: kind,
        analysisCreatedAt: analysisCreatedAt,
        createdAt: _clock().toUtc(),
        note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      ),
    );
  }
}
