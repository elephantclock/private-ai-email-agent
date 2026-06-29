import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/thread/thread_context_builder.dart';

/// Loads a fresh cached analysis when possible and otherwise refreshes it from
/// bounded local context. If refresh fails after new mail, the stale analysis
/// remains available with the failure attached.
final class AnalyzeThreadUseCaseImpl implements AnalyzeThreadUseCase {
  const AnalyzeThreadUseCaseImpl({
    required ThreadContextBuilder contextBuilder,
    required AiAnalyzer analyzer,
    required AnalysesRepository analyses,
  }) : _contextBuilder = contextBuilder,
       _analyzer = analyzer,
       _analyses = analyses;

  final ThreadContextBuilder _contextBuilder;
  final AiAnalyzer _analyzer;
  final AnalysesRepository _analyses;

  @override
  Future<DomainResult<ThreadAnalysisState>> call(ThreadId threadId) async {
    final contextResult = await _contextBuilder.build(threadId);
    if (contextResult is DomainFailureResult<ThreadContextSelection>) {
      return DomainFailureResult<ThreadAnalysisState>(contextResult.failure);
    }
    final selection =
        (contextResult as DomainSuccess<ThreadContextSelection>).value;

    final cachedResult = await _analyses.loadThreadAnalysis(threadId);
    ThreadAnalysisResult? cached;
    if (cachedResult is DomainSuccess<ThreadAnalysisResult>) {
      cached = cachedResult.value;
      if (_includesLatest(cached, selection.latestMessageId)) {
        return DomainSuccess<ThreadAnalysisState>(
          _state(
            analysis: cached,
            freshness: AnalysisFreshness.fresh,
            selection: selection,
          ),
        );
      }
    } else {
      final failure =
          (cachedResult as DomainFailureResult<ThreadAnalysisResult>).failure;
      if (failure.code != 'thread_analysis_not_cached') {
        return DomainFailureResult<ThreadAnalysisState>(failure);
      }
    }

    final analysisResult = await _analyzer.analyzeThread(
      ThreadAnalysisRequest(
        schemaVersion: SchemaVersion.current(),
        thread: selection.context,
      ),
    );
    if (analysisResult is DomainFailureResult<ThreadAnalysisResult>) {
      if (cached != null) {
        return DomainSuccess<ThreadAnalysisState>(
          _state(
            analysis: cached,
            freshness: AnalysisFreshness.stale,
            selection: selection,
            refreshFailure: analysisResult.failure,
          ),
        );
      }
      return DomainFailureResult<ThreadAnalysisState>(analysisResult.failure);
    }

    final raw = (analysisResult as DomainSuccess<ThreadAnalysisResult>).value;
    final evidenceFailure = _validateEvidence(raw, selection.context);
    if (evidenceFailure != null) {
      if (cached != null) {
        return DomainSuccess<ThreadAnalysisState>(
          _state(
            analysis: cached,
            freshness: AnalysisFreshness.stale,
            selection: selection,
            refreshFailure: evidenceFailure,
          ),
        );
      }
      return DomainFailureResult<ThreadAnalysisState>(evidenceFailure);
    }
    final analysis = _withAuthoritativeProvenance(raw, selection.context);
    final saveResult = await _analyses.saveThreadAnalysis(analysis);
    if (saveResult is DomainFailureResult<void>) {
      if (cached != null) {
        return DomainSuccess<ThreadAnalysisState>(
          _state(
            analysis: cached,
            freshness: AnalysisFreshness.stale,
            selection: selection,
            refreshFailure: saveResult.failure,
          ),
        );
      }
      return DomainFailureResult<ThreadAnalysisState>(saveResult.failure);
    }

    return DomainSuccess<ThreadAnalysisState>(
      _state(
        analysis: analysis,
        freshness: AnalysisFreshness.fresh,
        selection: selection,
      ),
    );
  }

  bool _includesLatest(ThreadAnalysisResult analysis, MessageId latest) =>
      analysis.provenance.includedMessageIds.contains(latest);

  DomainFailure? _validateEvidence(
    ThreadAnalysisResult analysis,
    AiThreadContext context,
  ) {
    if (analysis.threadId != context.threadId) {
      return _evidenceFailure('analysis referenced the wrong thread');
    }
    final allowed = context.messages.map((message) => message.id).toSet();

    bool validRequired(List<EvidenceRef> evidence) =>
        evidence.isNotEmpty &&
        evidence.every((ref) => allowed.contains(ref.messageId));
    bool validOptional(List<EvidenceRef> evidence) =>
        evidence.every((ref) => allowed.contains(ref.messageId));

    final materialEvidence = <List<EvidenceRef>>[
      ...analysis.decisions.map((item) => item.evidence),
      ...analysis.openQuestions.map((item) => item.evidence),
      ...analysis.commitments.map((item) => item.evidence),
      ...analysis.deadlines.map((item) => item.evidence),
      ...analysis.risksOrContradictions.map((item) => item.evidence),
      analysis.recommendedNextAction.evidence,
    ];
    if (materialEvidence.any((evidence) => !validRequired(evidence)) ||
        analysis.uncertainties.any(
          (uncertainty) => !validOptional(uncertainty.evidence),
        )) {
      return _evidenceFailure(
        'analysis contained missing or out-of-thread evidence',
      );
    }
    return null;
  }

  DomainFailure _evidenceFailure(String message) => DomainFailure(
    category: FailureCategory.aiEvidence,
    message: message,
    code: 'thread_analysis_invalid_evidence',
    retryable: false,
  );

  ThreadAnalysisResult _withAuthoritativeProvenance(
    ThreadAnalysisResult result,
    AiThreadContext context,
  ) => ThreadAnalysisResult(
    schemaVersion: result.schemaVersion,
    threadId: result.threadId,
    currentState: result.currentState,
    decisions: result.decisions,
    openQuestions: result.openQuestions,
    commitments: result.commitments,
    deadlines: result.deadlines,
    risksOrContradictions: result.risksOrContradictions,
    recommendedNextAction: result.recommendedNextAction,
    uncertainties: result.uncertainties,
    provenance: AiProvenance(
      kind: result.provenance.kind,
      createdAt: result.provenance.createdAt,
      runtime: result.provenance.runtime,
      model: result.provenance.model,
      includedMessageIds: context.messages
          .map((message) => message.id)
          .toList(),
    ),
  );

  ThreadAnalysisState _state({
    required ThreadAnalysisResult analysis,
    required AnalysisFreshness freshness,
    required ThreadContextSelection selection,
    DomainFailure? refreshFailure,
  }) => ThreadAnalysisState(
    analysis: analysis,
    freshness: freshness,
    wasContextTruncated: selection.wasTruncated,
    missingBodyMessageIds: selection.missingBodyMessageIds,
    refreshFailure: refreshFailure,
  );
}
