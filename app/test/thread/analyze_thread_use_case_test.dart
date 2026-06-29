import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import 'thread_test_support.dart';

void main() {
  AnalyzeThreadUseCaseImpl useCase({
    required ThreadFakeCache cache,
    required ThreadStubAnalyzer analyzer,
    required ThreadMemoryAnalyses analyses,
  }) => AnalyzeThreadUseCaseImpl(
    contextBuilder: ThreadContextBuilder(cache: cache),
    analyzer: analyzer,
    analyses: analyses,
  );

  ThreadFakeCache cache(int count) => ThreadFakeCache(
    messages: <MailMessageEnvelope>[
      for (var i = 1; i <= count; i++) threadEnvelope(i),
    ],
    bodies: <String, String>{
      for (var i = 1; i <= count; i++) 'message_$i': 'body $i',
    },
  );

  test('analyzes uncached thread and persists authoritative context', () async {
    final analyzer = ThreadStubAnalyzer(
      DomainSuccess<ThreadAnalysisResult>(threadAnalysis()),
    );
    final analyses = ThreadMemoryAnalyses();

    final result = await useCase(
      cache: cache(2),
      analyzer: analyzer,
      analyses: analyses,
    ).call(testThreadId);
    final state = (result as DomainSuccess<ThreadAnalysisState>).value;

    expect(state.freshness, AnalysisFreshness.fresh);
    expect(analyzer.calls, 1);
    expect(state.analysis.provenance.includedMessageIds, const <MessageId>[
      MessageId('message_1'),
      MessageId('message_2'),
    ]);
    expect(analyses.cached, same(state.analysis));
  });

  test('reuses cached analysis that includes the newest message', () async {
    final cached = threadAnalysis(
      included: const <MessageId>[
        MessageId('message_1'),
        MessageId('message_2'),
      ],
    );
    final analyzer = ThreadStubAnalyzer(
      DomainSuccess<ThreadAnalysisResult>(threadAnalysis()),
    );

    final result = await useCase(
      cache: cache(2),
      analyzer: analyzer,
      analyses: ThreadMemoryAnalyses(cached: cached),
    ).call(testThreadId);
    final state = (result as DomainSuccess<ThreadAnalysisState>).value;

    expect(state.analysis, same(cached));
    expect(state.freshness, AnalysisFreshness.fresh);
    expect(analyzer.calls, 0);
  });

  test('new mail marks old analysis stale when refresh fails', () async {
    final cached = threadAnalysis(
      included: const <MessageId>[MessageId('message_1')],
    );
    final analyzer = ThreadStubAnalyzer(
      const DomainFailureResult<ThreadAnalysisResult>(
        DomainFailure(
          category: FailureCategory.localAiUnavailable,
          message: 'runtime unavailable',
          code: 'local_ai',
          retryable: true,
        ),
      ),
    );

    final result = await useCase(
      cache: cache(2),
      analyzer: analyzer,
      analyses: ThreadMemoryAnalyses(cached: cached),
    ).call(testThreadId);
    final state = (result as DomainSuccess<ThreadAnalysisState>).value;

    expect(state.analysis, same(cached));
    expect(state.freshness, AnalysisFreshness.stale);
    expect(state.refreshFailure?.code, 'local_ai');
    expect(analyzer.calls, 1);
  });

  test('new mail replaces stale analysis after successful refresh', () async {
    final analyses = ThreadMemoryAnalyses(
      cached: threadAnalysis(
        included: const <MessageId>[MessageId('message_1')],
      ),
    );
    final refreshed = threadAnalysis(createdAt: DateTime.utc(2026, 6, 28));

    final result = await useCase(
      cache: cache(2),
      analyzer: ThreadStubAnalyzer(
        DomainSuccess<ThreadAnalysisResult>(refreshed),
      ),
      analyses: analyses,
    ).call(testThreadId);
    final state = (result as DomainSuccess<ThreadAnalysisState>).value;

    expect(state.freshness, AnalysisFreshness.fresh);
    expect(state.analysis.provenance.createdAt, DateTime.utc(2026, 6, 28));
    expect(
      analyses.cached!.provenance.includedMessageIds.last,
      const MessageId('message_2'),
    );
  });

  test('uncached analyzer failure remains a failure', () async {
    final result = await useCase(
      cache: cache(1),
      analyzer: ThreadStubAnalyzer(
        const DomainFailureResult<ThreadAnalysisResult>(
          DomainFailure(
            category: FailureCategory.localAiUnavailable,
            message: 'runtime unavailable',
          ),
        ),
      ),
      analyses: ThreadMemoryAnalyses(),
    ).call(testThreadId);

    expect(result, isA<DomainFailureResult<ThreadAnalysisState>>());
  });

  test('rejects material output without valid thread evidence', () async {
    final result = await useCase(
      cache: cache(1),
      analyzer: ThreadStubAnalyzer(
        DomainSuccess<ThreadAnalysisResult>(
          threadAnalysis(recommendedEvidence: const <EvidenceRef>[]),
        ),
      ),
      analyses: ThreadMemoryAnalyses(),
    ).call(testThreadId);

    expect(
      (result as DomainFailureResult<ThreadAnalysisState>).failure.code,
      'thread_analysis_invalid_evidence',
    );
  });
}
