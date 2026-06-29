import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';

final class SaveThreadAnalysisFeedbackService {
  SaveThreadAnalysisFeedbackService({
    required FeedbackRepository repository,
    DateTime Function()? clock,
  }) : _repository = repository,
       _clock = clock ?? DateTime.now;

  final FeedbackRepository _repository;
  final DateTime Function() _clock;

  static const _allowed = <FeedbackKind>{
    FeedbackKind.incorrectFact,
    FeedbackKind.missedQuestion,
    FeedbackKind.wrongNextAction,
    FeedbackKind.incorrectDeadlineOrCommitment,
  };

  Future<DomainResult<void>> call({
    required ThreadAnalysisResult analysis,
    required FeedbackKind kind,
  }) {
    if (!_allowed.contains(kind)) {
      return Future<DomainResult<void>>.value(
        const DomainFailureResult<void>(
          DomainFailure(
            category: FailureCategory.configuration,
            message: 'unsupported thread analysis feedback kind',
            code: 'invalid_thread_feedback',
          ),
        ),
      );
    }
    return _repository.saveFeedback(
      FeedbackRecord(
        targetType: FeedbackTargetType.threadAnalysis,
        targetId: analysis.threadId.value,
        kind: kind,
        analysisCreatedAt: analysis.provenance.createdAt,
        createdAt: _clock().toUtc(),
      ),
    );
  }
}
