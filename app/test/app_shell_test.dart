import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/app/private_email_agent_app.dart';
import 'package:private_email_agent/surfaces/design/design.dart';

void main() {
  void useDesktopView(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    SurfaceStatus status = SurfaceStatus.ready,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: PrivateEmailAgentApp(
          key: ValueKey<SurfaceStatus>(status),
          initialStatus: status,
          workspace: FixtureWorkspace(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('matches the mockup navigation from Brief to Decision and Draft', (
    tester,
  ) async {
    useDesktopView(tester);
    await pumpApp(tester);

    expect(find.text('Private'), findsOneWidget);
    expect(find.text('Email Agent'), findsOneWidget);
    expect(find.text('MAJOR SCREENS'), findsOneWidget);
    expect(find.text('Your email is under control.'), findsOneWidget);
    expect(find.text('decisions need you'), findsOneWidget);
    expect(find.text('outcomes are moving'), findsOneWidget);
    expect(find.text('Ask, delegate, or find anything...'), findsOneWidget);

    await tester.tap(find.text('Review what needs me'));
    await tester.pumpAndSettle();
    expect(find.text('Three decisions'), findsOneWidget);
    expect(find.text('Approve revised delivery date'), findsWidgets);
    expect(find.text('Accept 2 July'), findsOneWidget);
    expect(find.text('Prepare acceptance'), findsOneWidget);

    final evidence = find.text('Evidence from 1 supporting message');
    await tester.ensureVisible(evidence);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    await tester.tap(evidence);
    await tester.pumpAndSettle();
    expect(find.text('Supporting message'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('evidence-message-message_supplier_1')),
      findsOneWidget,
    );
    expect(find.text('Supplier Team'), findsOneWidget);
    expect(find.textContaining('delivery slot may be released'), findsWidgets);
    expect(
      find.text('Remote images and active content are blocked.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    final prepare = find.text('Prepare acceptance');
    await tester.ensureVisible(prepare);
    await tester.pumpAndSettle();
    await tester.tap(prepare);
    await tester.pumpAndSettle();
    expect(find.text('DRAFT READY'), findsOneWidget);
    expect(find.text('Draft body'), findsOneWidget);
    expect(find.text('Save locally'), findsOneWidget);
    expect(find.text('COMMITMENTS'), findsOneWidget);
    expect(find.text('Local draft · Not sent'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('draft-body')),
      'Thanks. I approve the revised delivery date and appreciate the update.',
    );
    expect(
      find.text(
        'Thanks. I approve the revised delivery date and appreciate the update.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'routes supported intents and rejects unsupported intents honestly',
    (tester) async {
      useDesktopView(tester);
      await pumpApp(tester);

      final composer = find.byType(TextField).last;
      await tester.enterText(composer, 'Reply for me');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(find.text('DRAFT READY'), findsOneWidget);
      expect(
        find.text('Reply prepared locally. Nothing was sent.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).last, 'Make it shorter');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      expect(find.text('Draft shortened locally.'), findsOneWidget);
      expect(
        find.text(
          'I approve the revised delivery date. Thanks for the update.',
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).last, 'Archive everything');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      expect(
        find.text(
          'That intent is not supported in Phase 1. Nothing was changed.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'renders loading, empty, error, offline, partial, and ready states',
    (tester) async {
      useDesktopView(tester);

      await pumpApp(tester, status: SurfaceStatus.loading);
      expect(find.text('Preparing your workspace'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await pumpApp(tester, status: SurfaceStatus.empty);
      expect(find.text('Nothing needs your attention'), findsOneWidget);

      await pumpApp(tester, status: SurfaceStatus.error);
      expect(find.text('Workspace unavailable'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text('Your email is under control.'), findsOneWidget);

      await pumpApp(tester, status: SurfaceStatus.offline);
      expect(
        find.textContaining('Offline - showing cached results'),
        findsOneWidget,
      );
      expect(find.text('Your email is under control.'), findsOneWidget);

      await pumpApp(tester, status: SurfaceStatus.partial);
      expect(
        find.textContaining('Some folders could not refresh'),
        findsOneWidget,
      );
      expect(find.text('Your email is under control.'), findsOneWidget);

      await pumpApp(tester);
      expect(find.text('Your email is under control.'), findsOneWidget);
    },
  );

  testWidgets('supports keyboard recall, semantics, targets, and large text', (
    tester,
  ) async {
    useDesktopView(tester);
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    await tester.tap(find.text('Decision').first);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('Processing provenance: Local')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('Authority level: Prepare only - never sends'),
      ),
      findsOneWidget,
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump();
    expect(find.text('BEST MATCH'), findsOneWidget);
    final composer = tester.widget<TextField>(find.byType(TextField).last);
    expect(composer.focusNode!.hasFocus, isTrue);

    final runButton = find.widgetWithIcon(IconButton, Icons.arrow_forward);
    expect(tester.getSize(runButton).height, greaterThanOrEqualTo(44));

    tester.view.physicalSize = const Size(760, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(child: PrivateEmailAgentApp(workspace: FixtureWorkspace())),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Private'), findsOneWidget);
    expect(find.text('Your email is under control.'), findsOneWidget);
    semantics.dispose();
  });
}
