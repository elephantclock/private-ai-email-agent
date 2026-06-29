import 'dart:convert';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/ai/infrastructure/ai_infrastructure.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/app/private_email_agent_app.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/diagnostics/diagnostics.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart'
    hide LocalDraft;

import '../persistence/persistence_test_support.dart';

void main() {
  testWidgets('records a content-free P10 performance baseline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final metrics = InMemoryPerformanceRecorder();
    final workspace = FixtureWorkspace();

    var stopwatch = Stopwatch()..start();
    await tester.pumpWidget(PrivateEmailAgentApp(workspace: workspace));
    await tester.pumpAndSettle();
    _record(metrics, PerformanceOperation.warmLaunch, stopwatch.elapsed);

    stopwatch = Stopwatch()..start();
    await tester.pump();
    _record(metrics, PerformanceOperation.cachedBriefRender, stopwatch.elapsed);

    stopwatch = Stopwatch()..start();
    await tester.tap(find.text('Decision').first);
    await tester.pumpAndSettle();
    _record(metrics, PerformanceOperation.cachedThreadOpen, stopwatch.elapsed);

    final draft = workspace.prepareDraft(
      const ThreadId('thread_supplier_delay'),
    );
    stopwatch = Stopwatch()..start();
    final savedDraft = await workspace.saveDraft(draft);
    _record(metrics, PerformanceOperation.draftSave, stopwatch.elapsed);
    expect(savedDraft, isA<DomainSuccess<LocalDraft>>());

    stopwatch = Stopwatch()..start();
    final aiMessages = List<AiThreadMessage>.generate(
      100,
      (index) => AiThreadMessage(
        id: MessageId('message_$index'),
        subject: 'Synthetic subject',
        from: const EmailAddress(address: 'sender@example.com'),
        sentAt: DateTime.utc(2026, 6, 28).add(Duration(minutes: index)),
        normalizedPlainText: 'Synthetic fixture body.',
      ),
    );
    final request = TriageRequest(
      schemaVersion: SchemaVersion.current(),
      threads: <AiThreadContext>[
        AiThreadContext(
          threadId: const ThreadId('thread_performance'),
          messages: aiMessages,
        ),
      ],
    );
    _record(
      metrics,
      PerformanceOperation.aiContextBuild,
      stopwatch.elapsed,
      itemCount: aiMessages.length,
    );

    final analyzer = OllamaAiAnalyzer(
      client: MockClient((_) async {
        return http.Response(
          jsonEncode(<String, Object?>{
            'message': <String, Object?>{
              'content': jsonEncode(<String, Object?>{
                'schema_version': '1.0',
                'items': <Object?>[],
              }),
            },
          }),
          200,
        );
      }),
      clock: () => DateTime.utc(2026, 6, 28),
    );
    stopwatch = Stopwatch()..start();
    final aiResult = await analyzer.triage(request);
    _record(
      metrics,
      PerformanceOperation.aiRuntimeRoundTrip,
      stopwatch.elapsed,
      itemCount: aiMessages.length,
    );
    expect(aiResult, isA<DomainSuccess<TriageResult>>());

    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final cache = DriftMailCacheRepository(database);
    final messages = List<MailMessageEnvelope>.generate(
      500,
      (index) => envelope(index + 1, threadId: 'thread_${index ~/ 5}'),
    );
    await cache.saveSyncBatch(
      MailSyncBatch(
        messages: messages,
        checkpoints: <FolderSyncCheckpoint>[checkpoint(500)],
      ),
    );
    stopwatch = Stopwatch()..start();
    final loaded = await cache.loadAccountMessages(testAccountId);
    _record(
      metrics,
      PerformanceOperation.largeMailboxRead,
      stopwatch.elapsed,
      itemCount: messages.length,
    );
    expect(
      (loaded as DomainSuccess<List<MailMessageEnvelope>>).value,
      hasLength(500),
    );

    stopwatch = Stopwatch()..start();
    await database
        .into(database.triageResults)
        .insertOnConflictUpdate(
          TriageResultsCompanion.insert(
            accountId: testAccountId.value,
            payloadJson: '{"schema_version":"1.0","items":[]}',
            createdAt: DateTime.utc(2026, 6, 28),
          ),
        );
    _record(
      metrics,
      PerformanceOperation.aiValidationAndPersistence,
      stopwatch.elapsed,
    );

    // ignore: avoid_print
    print(
      'PERFORMANCE_BASELINE ${jsonEncode(metrics.metrics.map((item) => item.toJson()).toList())}',
    );
  });
}

void _record(
  PerformanceRecorder recorder,
  PerformanceOperation operation,
  Duration elapsed, {
  int? itemCount,
}) {
  recorder.record(
    PerformanceMetric(
      operation: operation,
      elapsed: elapsed,
      recordedAt: DateTime.now().toUtc(),
      itemCount: itemCount,
    ),
  );
}
