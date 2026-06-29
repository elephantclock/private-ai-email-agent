import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/use_cases.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/triage/triage_context_builder.dart';

/// P7-T02 triage pipeline:
///
/// ```text
/// build bounded inbox context
/// → call the analyzer
/// → drop items whose evidence leaves their own thread (invalid evidence
///   cannot reach the UI)
/// → rank deterministically
/// → persist
/// ```
///
/// The analyzer also validates evidence against the request; this re-validation
/// is defence-in-depth and tightens the rule to the item's own thread.
final class RefreshTriageUseCaseImpl implements RefreshTriageUseCase {
  const RefreshTriageUseCaseImpl({
    required TriageContextBuilder contextBuilder,
    required AiAnalyzer analyzer,
    required AnalysesRepository analyses,
    int maxItems = 7,
  }) : _contextBuilder = contextBuilder,
       _analyzer = analyzer,
       _analyses = analyses,
       _maxItems = maxItems;

  final TriageContextBuilder _contextBuilder;
  final AiAnalyzer _analyzer;
  final AnalysesRepository _analyses;
  final int _maxItems;

  @override
  Future<DomainResult<TriageResult>> call(AccountId accountId) async {
    final contextResult = await _contextBuilder.build(accountId);
    if (contextResult is DomainFailureResult<List<AiThreadContext>>) {
      return DomainFailureResult<TriageResult>(contextResult.failure);
    }
    final contexts =
        (contextResult as DomainSuccess<List<AiThreadContext>>).value;

    // Nothing eligible: an empty inbox is not a failure. There are no message
    // ids to key a persisted result on, so return without persisting.
    //
    // Asymmetry (intentional): an empty *context* skips persistence, whereas a
    // non-empty context whose items are all dropped DOES persist an empty
    // result (overwriting any prior one). A consequence is that clearing the
    // inbox leaves the last persisted triage in place until the next non-empty
    // run; refreshing that stale view is a T03/refresh-semantics concern.
    if (contexts.isEmpty) {
      return DomainSuccess<TriageResult>(
        TriageResult(
          schemaVersion: SchemaVersion.current(),
          items: const <TriageItem>[],
          provenance: AiProvenance(
            kind: AiProvenanceKind.localAi,
            createdAt: DateTime.now().toUtc(),
          ),
        ),
      );
    }

    final analysis = await _analyzer.triage(
      TriageRequest(
        schemaVersion: SchemaVersion.current(),
        threads: contexts,
        maxItems: _maxItems,
      ),
    );
    if (analysis is DomainFailureResult<TriageResult>) {
      return DomainFailureResult<TriageResult>(analysis.failure);
    }
    final raw = (analysis as DomainSuccess<TriageResult>).value;

    final allowedByThread = _allowedEvidenceByThread(contexts);
    final cleanItems =
        raw.items
            .where((item) => _evidenceWithinOwnThread(item, allowedByThread))
            .toList()
          ..sort(_byPriority);
    // Collapse multiple items the model may emit for the same thread; keep the
    // highest-priority one (the list is already priority-sorted).
    final seenThreads = <String>{};
    final rankedItems = <TriageItem>[];
    for (final item in cleanItems) {
      if (seenThreads.add(item.threadId.value)) {
        rankedItems.add(item);
        if (rankedItems.length == _maxItems) break;
      }
    }

    final result = TriageResult(
      schemaVersion: raw.schemaVersion,
      items: rankedItems,
      provenance: AiProvenance(
        kind: raw.provenance.kind,
        createdAt: raw.provenance.createdAt,
        runtime: raw.provenance.runtime,
        model: raw.provenance.model,
        // Authoritative: exactly the messages we sent to the analyzer. Also lets
        // persistence derive the account.
        includedMessageIds: contexts
            .expand((c) => c.messages.map((m) => m.id))
            .toList(),
      ),
    );

    final saved = await _analyses.saveTriageResult(result);
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<TriageResult>(saved.failure);
    }
    return DomainSuccess<TriageResult>(result);
  }

  Map<String, Set<String>> _allowedEvidenceByThread(
    List<AiThreadContext> contexts,
  ) {
    return <String, Set<String>>{
      for (final context in contexts)
        context.threadId.value: context.messages.map((m) => m.id.value).toSet(),
    };
  }

  bool _evidenceWithinOwnThread(
    TriageItem item,
    Map<String, Set<String>> allowedByThread,
  ) {
    final allowed = allowedByThread[item.threadId.value];
    if (allowed == null) {
      return false; // Item references a thread that was not in the context.
    }
    bool refsAllowed(List<EvidenceRef> refs) =>
        refs.every((ref) => allowed.contains(ref.messageId.value));
    return refsAllowed(item.evidence) &&
        item.uncertainties.every((u) => refsAllowed(u.evidence));
  }

  /// Confidence desc, then nearest deadline first (undated last), then thread id.
  int _byPriority(TriageItem a, TriageItem b) {
    final byConfidence = b.confidence.index.compareTo(a.confidence.index);
    if (byConfidence != 0) {
      return byConfidence;
    }
    final aDate = a.deadlineOrConsequence.dateTime;
    final bDate = b.deadlineOrConsequence.dateTime;
    if (aDate != null && bDate != null) {
      final byDate = aDate.compareTo(bDate);
      if (byDate != 0) {
        return byDate;
      }
    } else if (aDate != null) {
      return -1;
    } else if (bDate != null) {
      return 1;
    }
    return a.threadId.value.compareTo(b.threadId.value);
  }
}
