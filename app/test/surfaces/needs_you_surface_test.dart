import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';
import 'package:private_email_agent/surfaces/triage/triage.dart';

void main() {
  Future<void> pumpSurface(
    WidgetTester tester, {
    required TriageResult result,
    ThreadId? selectedThreadId,
    ValueChanged<TriageItem>? onSelected,
    ValueChanged<EvidenceRef>? onEvidence,
    TriageFeedbackCallback? onFeedback,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PrivateEmailTheme.light(),
        home: Scaffold(
          body: NeedsYouSurface(
            result: result,
            selectedThreadId: selectedThreadId,
            onSelected: onSelected ?? (_) {},
            onEvidence: onEvidence ?? (_) {},
            onPrepareDraft: () {},
            onFeedback:
                onFeedback ??
                (kind, item) async => const DomainSuccess<void>(null),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows every required triage field and routes evidence', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final result = FixtureWorkspace().loadTriage();
    EvidenceRef? openedEvidence;
    TriageItem? selectedItem;

    await pumpSurface(
      tester,
      result: result,
      selectedThreadId: const ThreadId('thread_supplier_delay'),
      onSelected: (item) => selectedItem = item,
      onEvidence: (evidence) => openedEvidence = evidence,
    );

    expect(find.text('Three decisions'), findsOneWidget);
    expect(find.text('Approve revised delivery date'), findsWidgets);
    expect(
      find.text('The supplier needs a decision to keep the order slot.'),
      findsOneWidget,
    );
    expect(
      find.text('Reply by 27 June or the slot may be released.'),
      findsOneWidget,
    );
    expect(find.text('Accept 2 July'), findsOneWidget);
    expect(find.text('HIGH CONFIDENCE'), findsOneWidget);
    expect(find.text('Analyzed locally | 26/06/2026 13:00'), findsOneWidget);
    expect(find.text('Local AI | fixture | fixture-rules'), findsOneWidget);

    await tester.tap(find.text('Evidence from 1 supporting message'));
    expect(openedEvidence?.messageId, const MessageId('message_supplier_1'));

    await tester.tap(find.text('Review account security notice'));
    expect(selectedItem?.threadId, const ThreadId('thread_security_notice'));
  });

  testWidgets('empty result is calm and distinct from failure', (tester) async {
    await pumpSurface(
      tester,
      result: TriageResult(
        schemaVersion: SchemaVersion.current(),
        items: const <TriageItem>[],
        provenance: AiProvenance(
          kind: AiProvenanceKind.localAi,
          runtime: 'Ollama',
          model: 'gpt-oss:20b',
          createdAt: DateTime.utc(2026, 6, 28, 8),
        ),
      ),
    );

    expect(find.text('Nothing needs your attention'), findsOneWidget);
    expect(find.textContaining('reviewed locally'), findsOneWidget);
    expect(find.textContaining('unavailable'), findsNothing);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('shows confidence and uncertainty without hiding inference', (
    tester,
  ) async {
    await pumpSurface(
      tester,
      result: FixtureWorkspace().loadTriage(),
      selectedThreadId: const ThreadId('thread_security_notice'),
    );

    expect(find.text('MEDIUM CONFIDENCE'), findsOneWidget);
    expect(find.text('Inferred consequence'), findsWidgets);
    expect(find.text('UNCERTAINTY'), findsOneWidget);
    expect(
      find.text('The notice does not include the full device name.'),
      findsOneWidget,
    );
  });

  testWidgets('saves item and result feedback through the typed callback', (
    tester,
  ) async {
    final submissions = <(FeedbackKind, TriageItem?)>[];
    await pumpSurface(
      tester,
      result: FixtureWorkspace().loadTriage(),
      onFeedback: (kind, item) async {
        submissions.add((kind, item));
        return const DomainSuccess<void>(null);
      },
    );

    await tester.ensureVisible(find.text('This mattered'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('This mattered'));
    await tester.pump();
    expect(submissions.single.$1, FeedbackKind.mattered);
    expect(
      submissions.single.$2?.threadId,
      const ThreadId('thread_supplier_delay'),
    );
    expect(find.text('Feedback saved locally.'), findsOneWidget);

    await tester.ensureVisible(find.text('Something important is missing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Something important is missing'));
    await tester.pump();
    expect(submissions.last.$1, FeedbackKind.importantMissing);
    expect(submissions.last.$2, isNull);
  });

  testWidgets('narrow large-text layout remains usable', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpSurface(tester, result: FixtureWorkspace().loadTriage());

    expect(find.byType(DropdownButtonFormField<ThreadId>), findsOneWidget);
    expect(find.text('Approve revised delivery date'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
