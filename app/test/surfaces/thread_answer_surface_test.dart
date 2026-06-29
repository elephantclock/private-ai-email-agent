import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/surfaces/thread/thread.dart';

void main() {
  final workspace = FixtureWorkspace();
  final items = workspace.loadNeedsYou();

  Future<void> pumpSurface(
    WidgetTester tester, {
    required TriageItem selected,
    ThreadAnalysisState? state,
    ValueChanged<EvidenceRef>? onEvidence,
    AnswerFeedbackCallback? onFeedback,
    AnswerCorrectionCallback? onCorrection,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ThreadAnswerSurface(
            items: items,
            selected: selected,
            state: state ?? workspace.analyzeThread(selected.threadId),
            onSelected: (_) {},
            onEvidence: onEvidence ?? (_) {},
            onPrepareDraft: () {},
            onFeedback:
                onFeedback ?? (_, _) async => const DomainSuccess<void>(null),
            onCorrection:
                onCorrection ?? (_) async => const DomainSuccess<void>(null),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the complete typed answer with navigable evidence', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    EvidenceRef? opened;

    await pumpSurface(
      tester,
      selected: items.first,
      onEvidence: (evidence) => opened = evidence,
    );

    expect(find.text('Three decisions'), findsOneWidget);
    expect(find.text('CURRENT ANSWER'), findsOneWidget);
    expect(
      find.text('The supplier can deliver four days later if approved.'),
      findsOneWidget,
    );
    expect(find.text('Accept 2 July'), findsOneWidget);
    expect(find.text('Decisions made'), findsOneWidget);
    expect(find.text('Open questions'), findsOneWidget);
    expect(find.text('Commitments'), findsOneWidget);
    expect(find.text('Deadlines'), findsOneWidget);
    expect(find.text('Risks or contradictions'), findsOneWidget);
    expect(find.text('EXPLICIT'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Processing provenance: Local AI')),
      findsOneWidget,
    );

    await tester.tap(find.text('Evidence 1').first);
    expect(opened?.messageId, const MessageId('message_supplier_1'));
  });

  testWidgets('keeps inferred deadlines and uncertainty visible', (
    tester,
  ) async {
    final selected = items.last;
    await pumpSurface(tester, selected: selected);

    expect(find.text('INFERRED'), findsOneWidget);
    expect(
      find.text('A prompt response is advisable for scheduling.'),
      findsOneWidget,
    );
    expect(find.text('Uncertainties'), findsOneWidget);
    expect(
      find.text('Calendar availability is not connected.'),
      findsOneWidget,
    );
  });

  testWidgets('distinguishes stale and incomplete analysis', (tester) async {
    final selected = items.first;
    final fresh = workspace.analyzeThread(selected.threadId);
    final stale = ThreadAnalysisState(
      analysis: fresh.analysis,
      freshness: AnalysisFreshness.stale,
      wasContextTruncated: true,
      missingBodyMessageIds: const <MessageId>[MessageId('message_missing_1')],
      refreshFailure: const DomainFailure(
        category: FailureCategory.localAiUnavailable,
        message: 'runtime unavailable',
      ),
    );

    await pumpSurface(tester, selected: selected, state: stale);

    expect(find.text('STALE ANALYSIS'), findsOneWidget);
    expect(find.text('Analysis is out of date'), findsOneWidget);
    expect(find.text('Context was incomplete'), findsOneWidget);
    expect(
      find.textContaining('conversation exceeded the context limit'),
      findsOneWidget,
    );
    expect(
      find.textContaining('1 message body was unavailable'),
      findsOneWidget,
    );
  });

  testWidgets('saves feedback and remains usable at narrow 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(520, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    FeedbackKind? saved;

    await pumpSurface(
      tester,
      selected: items.first,
      onFeedback: (kind, _) async {
        saved = kind;
        return const DomainSuccess<void>(null);
      },
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Thread answer'), findsOneWidget);

    await tester.ensureVisible(find.text('This mattered'));
    await tester.tap(find.text('This mattered'));
    await tester.pump();

    expect(saved, FeedbackKind.mattered);
    expect(find.text('Feedback saved locally.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('captures a typed thread correction locally', (tester) async {
    FeedbackKind? correction;
    await pumpSurface(
      tester,
      selected: items.first,
      onCorrection: (kind) async {
        correction = kind;
        return const DomainSuccess<void>(null);
      },
    );

    await tester.ensureVisible(find.text('Wrong next action'));
    await tester.tap(find.text('Wrong next action'));
    await tester.pump();

    expect(correction, FeedbackKind.wrongNextAction);
    expect(find.text('Correction saved locally.'), findsOneWidget);
  });
}
