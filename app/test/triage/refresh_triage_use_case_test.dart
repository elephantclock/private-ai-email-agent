import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/triage/triage.dart';

import 'triage_test_support.dart';

void main() {
  DateTime now() => DateTime.utc(2026, 6, 28, 12);

  // Two eligible inbox threads, t1 (msg uid 1) and t2 (msg uid 2).
  FakeMailCache twoThreadCache() => FakeMailCache(
    messages: <MailMessageEnvelope>[
      env(
        path: 'INBOX',
        uid: 1,
        thread: 't1',
        sentAt: DateTime.utc(2026, 6, 27),
      ),
      env(
        path: 'INBOX',
        uid: 2,
        thread: 't2',
        sentAt: DateTime.utc(2026, 6, 27),
      ),
    ],
    bodies: <String, String>{
      msgId('INBOX', 1).value: 'body 1',
      msgId('INBOX', 2).value: 'body 2',
    },
  );

  RefreshTriageUseCaseImpl useCase(
    FakeMailCache cache,
    DomainResult<TriageResult> analyzerResult,
    CapturingAnalyses analyses,
  ) => RefreshTriageUseCaseImpl(
    contextBuilder: TriageContextBuilder(cache: cache, clock: now),
    analyzer: StubAnalyzer(analyzerResult),
    analyses: analyses,
  );

  test('keeps valid items, ranks them, and persists', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      DomainSuccess<TriageResult>(
        triageResult(<TriageItem>[
          triageItem(
            thread: 't1',
            evidence: <MessageId>[msgId('INBOX', 1)],
            confidence: ConfidenceLevel.low,
          ),
          triageItem(
            thread: 't2',
            evidence: <MessageId>[msgId('INBOX', 2)],
            confidence: ConfidenceLevel.high,
          ),
        ]),
      ),
      analyses,
    ).call(triageAccountId);

    final triage = (result as DomainSuccess<TriageResult>).value;
    // High confidence (t2) ranks before low (t1).
    expect(triage.items.map((i) => i.threadId.value), <String>['t2', 't1']);
    // Persisted, with provenance listing the analyzed messages.
    expect(analyses.saved, isNotNull);
    expect(
      analyses.saved!.provenance.includedMessageIds.map((m) => m.value),
      containsAll(<String>[msgId('INBOX', 1).value, msgId('INBOX', 2).value]),
    );
  });

  test('collapses multiple model items for the same thread to one', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      DomainSuccess<TriageResult>(
        triageResult(<TriageItem>[
          triageItem(
            thread: 't1',
            evidence: <MessageId>[msgId('INBOX', 1)],
            confidence: ConfidenceLevel.low,
            title: 'dropped',
          ),
          triageItem(
            thread: 't1',
            evidence: <MessageId>[msgId('INBOX', 1)],
            confidence: ConfidenceLevel.high,
            title: 'kept',
          ),
        ]),
      ),
      analyses,
    ).call(triageAccountId);

    final triage = (result as DomainSuccess<TriageResult>).value;
    // One item for t1 (the higher-confidence representative is kept).
    expect(triage.items.length, 1);
    expect(triage.items.single.threadId.value, 't1');
    expect(triage.items.single.title, 'kept');
  });

  test('drops an item whose evidence belongs to another thread', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      DomainSuccess<TriageResult>(
        triageResult(<TriageItem>[
          // t1 item citing t2's message as evidence -> invalid -> dropped.
          triageItem(thread: 't1', evidence: <MessageId>[msgId('INBOX', 2)]),
          triageItem(thread: 't2', evidence: <MessageId>[msgId('INBOX', 2)]),
        ]),
      ),
      analyses,
    ).call(triageAccountId);

    final triage = (result as DomainSuccess<TriageResult>).value;
    expect(triage.items.map((i) => i.threadId.value), <String>['t2']);
  });

  test('drops an item referencing a thread not in the context', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      DomainSuccess<TriageResult>(
        triageResult(<TriageItem>[
          triageItem(thread: 'ghost', evidence: <MessageId>[msgId('INBOX', 1)]),
        ]),
      ),
      analyses,
    ).call(triageAccountId);

    expect((result as DomainSuccess<TriageResult>).value.items, isEmpty);
  });

  test('ranks equal-confidence items by nearest deadline', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      DomainSuccess<TriageResult>(
        triageResult(<TriageItem>[
          triageItem(
            thread: 't1',
            evidence: <MessageId>[msgId('INBOX', 1)],
            deadline: DateTime.utc(2026, 7, 5),
          ),
          triageItem(
            thread: 't2',
            evidence: <MessageId>[msgId('INBOX', 2)],
            deadline: DateTime.utc(2026, 7, 1),
          ),
        ]),
      ),
      analyses,
    ).call(triageAccountId);

    final triage = (result as DomainSuccess<TriageResult>).value;
    expect(triage.items.map((i) => i.threadId.value), <String>['t2', 't1']);
  });

  test('empty inbox returns an empty result without persisting', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      FakeMailCache(messages: const <MailMessageEnvelope>[]),
      // Analyzer should not even be consulted; supply a failure to prove it.
      const DomainFailureResult<TriageResult>(
        DomainFailure(
          category: FailureCategory.localAiUnavailable,
          message: 'should not be called',
          code: 'x',
        ),
      ),
      analyses,
    ).call(triageAccountId);

    expect((result as DomainSuccess<TriageResult>).value.items, isEmpty);
    expect(analyses.saved, isNull);
  });

  test(
    'end to end: persists through the real Drift repository and reloads',
    () async {
      // Wires the real use case to the real DriftAnalysesRepository so the
      // account-derivation seam (provenance.includedMessageIds must be decodable)
      // is exercised — not just the use case against a fake repo.
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final analyses = DriftAnalysesRepository(db);

      final useCase = RefreshTriageUseCaseImpl(
        contextBuilder: TriageContextBuilder(
          cache: twoThreadCache(),
          clock: now,
        ),
        analyzer: StubAnalyzer(
          DomainSuccess<TriageResult>(
            triageResult(<TriageItem>[
              triageItem(
                thread: 't2',
                evidence: <MessageId>[msgId('INBOX', 2)],
              ),
            ]),
          ),
        ),
        analyses: analyses,
      );

      expect(
        await useCase.call(triageAccountId),
        isA<DomainSuccess<TriageResult>>(),
      );

      final reloaded =
          (await analyses.loadLatestTriage(triageAccountId)
                  as DomainSuccess<TriageResult>)
              .value;
      expect(reloaded.items.single.threadId.value, 't2');
    },
  );

  test('propagates an analyzer failure', () async {
    final analyses = CapturingAnalyses();
    final result = await useCase(
      twoThreadCache(),
      const DomainFailureResult<TriageResult>(
        DomainFailure(
          category: FailureCategory.localAiUnavailable,
          message: 'down',
          code: 'local_ai',
        ),
      ),
      analyses,
    ).call(triageAccountId);

    expect(
      (result as DomainFailureResult<TriageResult>).failure.category,
      FailureCategory.localAiUnavailable,
    );
    expect(analyses.saved, isNull);
  });
}
