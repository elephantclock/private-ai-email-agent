import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';
import 'package:private_email_agent/surfaces/draft/draft.dart';

import '../persistence/draft_test_support.dart';

void main() {
  Future<void> pumpSurface(
    WidgetTester tester, {
    required SaveLocalDraftCallback onSave,
    DiscardLocalDraftCallback? onDiscard,
    TransformLocalDraftCallback? onTransform,
    ValueChanged<EvidenceRef>? onEvidence,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PrivateEmailTheme.light(),
        home: Scaffold(
          body: DraftEditorSurface(
            draft: localDraft(),
            onSave: onSave,
            onDiscard: onDiscard ?? () async => const DomainSuccess<void>(null),
            onTransform:
                onTransform ??
                (draft, transformation) async =>
                    DomainSuccess<LocalDraft>(draft),
            onEvidence: onEvidence ?? (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'shows editable fields, disclosures, evidence, and no send path',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      EvidenceRef? opened;

      await pumpSurface(
        tester,
        onSave: (draft) async => DomainSuccess<LocalDraft>(draft),
        onEvidence: (evidence) => opened = evidence,
      );

      expect(find.text('DRAFT READY'), findsOneWidget);
      expect(find.text('Local draft · Not sent'), findsOneWidget);
      expect(find.text('From'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('draft-to')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('draft-cc')), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('draft-subject')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey<String>('draft-body')), findsOneWidget);
      expect(find.text('QUESTIONS ADDRESSED'), findsOneWidget);
      expect(find.text('COMMITMENTS'), findsOneWidget);
      expect(find.text('FACTS REQUIRING CONFIRMATION'), findsOneWidget);
      expect(find.text('No missing facts identified.'), findsOneWidget);
      expect(find.text('Save locally'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
      expect(find.text('Send'), findsNothing);

      await tester.tap(find.text('Evidence 1').first);
      expect(opened?.messageId, const MessageId('message_1'));
    },
  );

  testWidgets('saves edited recipients, subject, and body locally', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    LocalDraft? saved;

    await pumpSurface(
      tester,
      onSave: (draft) async {
        saved = draft;
        return DomainSuccess<LocalDraft>(draft);
      },
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('draft-to')),
      'other@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('draft-subject')),
      'Re: Confirmed date',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('draft-body')),
      'The revised date works for us.',
    );
    await tester.pump();

    expect(
      find.text('The recipient set differs from the generated reply.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Save locally'));
    await tester.tap(find.text('Save locally'));
    await tester.pumpAndSettle();

    expect(saved?.to.single.address, 'other@example.com');
    expect(saved?.subject, 'Re: Confirmed date');
    expect(saved?.bodyText, 'The revised date works for us.');
    expect(find.text('Saved locally. Nothing was sent.'), findsOneWidget);
  });

  testWidgets('remains usable on a narrow viewport with 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpSurface(
      tester,
      onSave: (draft) async => DomainSuccess<LocalDraft>(draft),
    );
    await tester.ensureVisible(find.text('COMMITMENTS'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('COMMITMENTS'), findsOneWidget);
    expect(find.text('Local draft · Not sent'), findsOneWidget);
  });

  testWidgets('applies a selected bounded transformation locally', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    DraftTransformation? selected;

    await pumpSurface(
      tester,
      onSave: (draft) async => DomainSuccess<LocalDraft>(draft),
      onTransform: (draft, transformation) async {
        selected = transformation;
        return DomainSuccess<LocalDraft>(
          _withBody(draft, 'A warmer transformed reply.'),
        );
      },
    );
    await tester.ensureVisible(find.text('Transform'));
    await tester.tap(find.text('Transform'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Warmer'));
    await tester.pumpAndSettle();

    expect(selected, DraftTransformation.warmer);
    expect(find.text('A warmer transformed reply.'), findsOneWidget);
    expect(find.text('Warmer applied locally.'), findsOneWidget);
  });
}

LocalDraft _withBody(LocalDraft draft, String body) => LocalDraft(
  id: draft.id,
  threadId: draft.threadId,
  fromIdentity: draft.fromIdentity,
  to: draft.to,
  cc: draft.cc,
  subject: draft.subject,
  bodyText: body,
  questionsAddressed: draft.questionsAddressed,
  commitments: draft.commitments,
  factsRequiringConfirmation: draft.factsRequiringConfirmation,
  evidence: draft.evidence,
  version: draft.version,
  baseline: draft.baseline,
  updatedAt: draft.updatedAt,
  provenance: draft.provenance,
);
