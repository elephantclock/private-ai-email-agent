import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import 'thread_test_support.dart';

void main() {
  test('stores typed correction against thread and analysis version', () async {
    final repository = _CapturingFeedbackRepository();
    final service = SaveThreadAnalysisFeedbackService(
      repository: repository,
      clock: () => DateTime.utc(2026, 6, 28, 12),
    );
    final analysis = threadAnalysis(createdAt: DateTime.utc(2026, 6, 28, 10));

    expect(
      await service.call(
        analysis: analysis,
        kind: FeedbackKind.wrongNextAction,
      ),
      isA<DomainSuccess<void>>(),
    );

    final saved = repository.saved!;
    expect(saved.targetType, FeedbackTargetType.threadAnalysis);
    expect(saved.targetId, testThreadId.value);
    expect(saved.kind, FeedbackKind.wrongNextAction);
    expect(saved.analysisCreatedAt, DateTime.utc(2026, 6, 28, 10));
    expect(saved.createdAt, DateTime.utc(2026, 6, 28, 12));
    expect(saved.note, isNull);
  });

  test('rejects non-correction feedback before persistence', () async {
    final repository = _CapturingFeedbackRepository();
    final service = SaveThreadAnalysisFeedbackService(repository: repository);

    final result = await service.call(
      analysis: threadAnalysis(),
      kind: FeedbackKind.mattered,
    );

    expect(
      (result as DomainFailureResult<void>).failure.code,
      'invalid_thread_feedback',
    );
    expect(repository.saved, isNull);
  });
}

final class _CapturingFeedbackRepository implements FeedbackRepository {
  FeedbackRecord? saved;

  @override
  Future<DomainResult<void>> saveFeedback(FeedbackRecord feedback) async {
    saved = feedback;
    return const DomainSuccess<void>(null);
  }
}
