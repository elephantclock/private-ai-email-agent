import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/triage/triage.dart';

void main() {
  final analysis = FixtureWorkspace().loadTriage();
  final selected = analysis.items.first;
  DateTime clock() => DateTime.utc(2026, 6, 28, 10, 30);

  test(
    'item feedback records the selected thread and analysis version',
    () async {
      final repository = _CapturingFeedbackRepository();
      final service = SaveTriageFeedbackService(
        repository: repository,
        clock: clock,
      );

      final result = await service.call(
        analysis: analysis,
        kind: FeedbackKind.mattered,
        item: selected,
        note: ' Useful ',
      );

      expect(result, isA<DomainSuccess<void>>());
      expect(repository.saved.single.targetType, FeedbackTargetType.triageItem);
      expect(repository.saved.single.targetId, selected.threadId.value);
      expect(
        repository.saved.single.analysisCreatedAt,
        analysis.provenance.createdAt,
      );
      expect(repository.saved.single.createdAt, clock());
      expect(repository.saved.single.note, 'Useful');
    },
  );

  test('important missing targets the complete triage analysis', () async {
    final repository = _CapturingFeedbackRepository();
    final service = SaveTriageFeedbackService(
      repository: repository,
      clock: clock,
    );

    final result = await service.call(
      analysis: analysis,
      kind: FeedbackKind.importantMissing,
    );

    expect(result, isA<DomainSuccess<void>>());
    final saved = repository.saved.single;
    expect(saved.targetType, FeedbackTargetType.triageResult);
    expect(saved.targetId, startsWith('triage:'));
    expect(saved.analysisCreatedAt, analysis.provenance.createdAt);
  });

  test('item feedback without an item fails before persistence', () async {
    final repository = _CapturingFeedbackRepository();
    final service = SaveTriageFeedbackService(repository: repository);

    final result = await service.call(
      analysis: analysis,
      kind: FeedbackKind.didNotNeedMe,
    );

    expect(result, isA<DomainFailureResult<void>>());
    expect(repository.saved, isEmpty);
  });

  test('non-triage feedback kind is rejected', () async {
    final repository = _CapturingFeedbackRepository();
    final service = SaveTriageFeedbackService(repository: repository);

    final result = await service.call(
      analysis: analysis,
      kind: FeedbackKind.incorrectFact,
      item: selected,
    );

    expect(result, isA<DomainFailureResult<void>>());
    expect(repository.saved, isEmpty);
  });
}

final class _CapturingFeedbackRepository implements FeedbackRepository {
  final List<FeedbackRecord> saved = <FeedbackRecord>[];

  @override
  Future<DomainResult<void>> saveFeedback(FeedbackRecord feedback) async {
    saved.add(feedback);
    return const DomainSuccess<void>(null);
  }
}
