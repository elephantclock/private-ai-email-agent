import 'package:flutter/material.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';

typedef AnswerFeedbackCallback =
    Future<DomainResult<void>> Function(FeedbackKind kind, TriageItem item);
typedef AnswerCorrectionCallback =
    Future<DomainResult<void>> Function(FeedbackKind kind);

class ThreadAnswerSurface extends StatelessWidget {
  const ThreadAnswerSurface({
    required this.items,
    required this.selected,
    required this.state,
    required this.onSelected,
    required this.onEvidence,
    required this.onPrepareDraft,
    required this.onFeedback,
    required this.onCorrection,
    super.key,
  });

  final List<TriageItem> items;
  final TriageItem selected;
  final ThreadAnalysisState state;
  final ValueChanged<TriageItem> onSelected;
  final ValueChanged<EvidenceRef> onEvidence;
  final VoidCallback onPrepareDraft;
  final AnswerFeedbackCallback onFeedback;
  final AnswerCorrectionCallback onCorrection;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final showList = constraints.maxWidth >= 700;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showList)
            SizedBox(
              width: constraints.maxWidth >= 1050 ? 336 : 280,
              child: _ThreadList(
                items: items,
                selected: selected,
                onSelected: onSelected,
              ),
            ),
          Expanded(
            child: ColoredBox(
              color: AppColors.canvas,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  showList ? 58 : 24,
                  showList ? 58 : 24,
                  showList ? 58 : 24,
                  80,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!showList && items.length > 1) ...[
                          _CompactThreadPicker(
                            items: items,
                            selected: selected,
                            onSelected: onSelected,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        _AnswerDocument(
                          selected: selected,
                          state: state,
                          onEvidence: onEvidence,
                          onPrepareDraft: onPrepareDraft,
                          onFeedback: onFeedback,
                          onCorrection: onCorrection,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _ThreadList extends StatelessWidget {
  const _ThreadList({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<TriageItem> items;
  final TriageItem selected;
  final ValueChanged<TriageItem> onSelected;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.canvasLight,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      children: [
        const Text('NEEDS YOU', style: _overlineStyle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${_countLabel(items.length)} decisions',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final item in items)
          Material(
            color: item.threadId == selected.threadId
                ? AppColors.surface
                : Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(item),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minimumTarget,
                ),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: _confidenceColor(item.confidence),
                      width: 3,
                    ),
                    bottom: const BorderSide(color: AppColors.border),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _deadlineLabel(item.deadlineOrConsequence),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedInk,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadii.small),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome, size: 18, color: AppColors.agentDark),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Only conversations requiring your authority or judgment appear here.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CompactThreadPicker extends StatelessWidget {
  const _CompactThreadPicker({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<TriageItem> items;
  final TriageItem selected;
  final ValueChanged<TriageItem> onSelected;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<ThreadId>(
    initialValue: selected.threadId,
    decoration: const InputDecoration(labelText: 'Thread answer'),
    isExpanded: true,
    items: [
      for (final item in items)
        DropdownMenuItem<ThreadId>(
          value: item.threadId,
          child: Text(item.title, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (threadId) {
      if (threadId == null) return;
      onSelected(items.firstWhere((item) => item.threadId == threadId));
    },
  );
}

class _AnswerDocument extends StatelessWidget {
  const _AnswerDocument({
    required this.selected,
    required this.state,
    required this.onEvidence,
    required this.onPrepareDraft,
    required this.onFeedback,
    required this.onCorrection,
  });

  final TriageItem selected;
  final ThreadAnalysisState state;
  final ValueChanged<EvidenceRef> onEvidence;
  final VoidCallback onPrepareDraft;
  final AnswerFeedbackCallback onFeedback;
  final AnswerCorrectionCallback onCorrection;

  @override
  Widget build(BuildContext context) {
    final analysis = state.analysis;
    final allEvidence = _allEvidence(analysis);
    return Container(
      key: ValueKey<String>('thread-answer-${analysis.threadId.value}'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.spaceBetween,
              children: [
                _FreshnessLabel(freshness: state.freshness),
                _LocalLabel(provenance: analysis.provenance),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.freshness == AnalysisFreshness.stale) ...[
                  _ContextNotice(
                    icon: Icons.refresh,
                    title: 'Analysis is out of date',
                    text: state.refreshFailure == null
                        ? 'New mail arrived after this analysis.'
                        : 'New mail arrived and the local refresh did not complete.',
                    color: AppColors.warningSoft,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.wasContextTruncated ||
                    state.missingBodyMessageIds.isNotEmpty) ...[
                  _ContextNotice(
                    icon: Icons.info_outline,
                    title: 'Context was incomplete',
                    text: _incompleteContextText(state),
                    color: AppColors.canvasLight,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  selected.title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  analysis.currentState,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.bodyInk,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Recommendation(
                  label: selected.recommendedAction,
                  action: analysis.recommendedNextAction,
                  onEvidence: onEvidence,
                ),
                const SizedBox(height: AppSpacing.lg),
                _EvidencedSection(
                  title: 'Decisions made',
                  icon: Icons.task_alt,
                  items: analysis.decisions,
                  emptyText: 'No decisions identified.',
                  onEvidence: onEvidence,
                ),
                _EvidencedSection(
                  title: 'Open questions',
                  icon: Icons.help_outline,
                  items: analysis.openQuestions,
                  emptyText: 'No open questions identified.',
                  onEvidence: onEvidence,
                ),
                _EvidencedSection(
                  title: 'Commitments',
                  icon: Icons.handshake_outlined,
                  items: analysis.commitments,
                  emptyText: 'No commitments identified.',
                  onEvidence: onEvidence,
                ),
                _DeadlineSection(
                  deadlines: analysis.deadlines,
                  onEvidence: onEvidence,
                ),
                _EvidencedSection(
                  title: 'Risks or contradictions',
                  icon: Icons.warning_amber_outlined,
                  items: analysis.risksOrContradictions,
                  emptyText: 'No risks or contradictions identified.',
                  onEvidence: onEvidence,
                ),
                if (analysis.uncertainties.isNotEmpty)
                  _UncertaintySection(
                    uncertainties: analysis.uncertainties,
                    onEvidence: onEvidence,
                  ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: allEvidence.isEmpty
                      ? null
                      : () => onEvidence(allEvidence.first),
                  icon: const Icon(Icons.article_outlined, size: 17),
                  label: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_evidenceLabel(allEvidence.length)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Provenance(provenance: analysis.provenance),
                const SizedBox(height: AppSpacing.md),
                _AnswerFeedback(item: selected, onFeedback: onFeedback),
                const SizedBox(height: AppSpacing.md),
                _CorrectionFeedback(onCorrection: onCorrection),
              ],
            ),
          ),
          Semantics(
            label: 'Authority level: Prepare only - never sends',
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  FilledButton.icon(
                    onPressed: onPrepareDraft,
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Prepare acceptance'),
                  ),
                  OutlinedButton(
                    onPressed: onPrepareDraft,
                    child: const Text('Edit reply'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Recommendation extends StatelessWidget {
  const _Recommendation({
    required this.label,
    required this.action,
    required this.onEvidence,
  });

  final String label;
  final EvidencedText action;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    color: AppColors.primarySoft,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.auto_awesome, size: 18, color: AppColors.agentDark),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('RECOMMENDED NEXT ACTION', style: _overlineStyle),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(action.text),
              const SizedBox(height: AppSpacing.xs),
              _EvidenceLinks(evidence: action.evidence, onEvidence: onEvidence),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EvidencedSection extends StatelessWidget {
  const _EvidencedSection({
    required this.title,
    required this.icon,
    required this.items,
    required this.emptyText,
    required this.onEvidence,
  });

  final String title;
  final IconData icon;
  final List<EvidencedText> items;
  final String emptyText;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => _Section(
    title: title,
    icon: icon,
    child: items.isEmpty
        ? Text(emptyText, style: const TextStyle(color: AppColors.mutedInk))
        : Column(
            children: [
              for (final item in items)
                _EvidenceRow(
                  text: item.text,
                  evidence: item.evidence,
                  onEvidence: onEvidence,
                ),
            ],
          ),
  );
}

class _DeadlineSection extends StatelessWidget {
  const _DeadlineSection({required this.deadlines, required this.onEvidence});

  final List<EvidencedDeadline> deadlines;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Deadlines',
    icon: Icons.schedule_outlined,
    child: deadlines.isEmpty
        ? const Text(
            'No deadlines identified.',
            style: TextStyle(color: AppColors.mutedInk),
          )
        : Column(
            children: [
              for (final deadline in deadlines)
                _EvidenceRow(
                  text: deadline.text,
                  evidence: deadline.evidence,
                  onEvidence: onEvidence,
                  tag: deadline.kind == TemporalClaimKind.explicit
                      ? 'EXPLICIT'
                      : 'INFERRED',
                ),
            ],
          ),
  );
}

class _UncertaintySection extends StatelessWidget {
  const _UncertaintySection({
    required this.uncertainties,
    required this.onEvidence,
  });

  final List<Uncertainty> uncertainties;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Uncertainties',
    icon: Icons.help_center_outlined,
    background: AppColors.warningSoft,
    child: Column(
      children: [
        for (final uncertainty in uncertainties)
          _EvidenceRow(
            text: uncertainty.text,
            evidence: uncertainty.evidence,
            onEvidence: onEvidence,
          ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
    this.background,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    color: background,
    decoration: background == null
        ? const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.agentDark),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.text,
    required this.evidence,
    required this.onEvidence,
    this.tag,
  });

  final String text;
  final List<EvidenceRef> evidence;
  final ValueChanged<EvidenceRef> onEvidence;
  final String? tag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tag != null) ...[
          Text(tag!, style: _overlineStyle),
          const SizedBox(height: AppSpacing.xxs),
        ],
        Text(text),
        if (evidence.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          _EvidenceLinks(evidence: evidence, onEvidence: onEvidence),
        ],
      ],
    ),
  );
}

class _EvidenceLinks extends StatelessWidget {
  const _EvidenceLinks({required this.evidence, required this.onEvidence});

  final List<EvidenceRef> evidence;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xxs,
    runSpacing: AppSpacing.xxs,
    children: [
      for (var index = 0; index < evidence.length; index++)
        TextButton.icon(
          onPressed: () => onEvidence(evidence[index]),
          icon: const Icon(Icons.article_outlined, size: 15),
          label: Text('Evidence ${index + 1}'),
        ),
    ],
  );
}

class _ContextNotice extends StatelessWidget {
  const _ContextNotice({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.sm),
    color: color,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(text, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FreshnessLabel extends StatelessWidget {
  const _FreshnessLabel({required this.freshness});

  final AnalysisFreshness freshness;

  @override
  Widget build(BuildContext context) {
    final stale = freshness == AnalysisFreshness.stale;
    return Semantics(
      label: stale ? 'Analysis freshness: stale' : 'Analysis freshness: fresh',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            stale ? Icons.history : Icons.check_circle_outline,
            size: 16,
            color: stale ? AppColors.warning : AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            stale ? 'STALE ANALYSIS' : 'CURRENT ANSWER',
            style: _overlineStyle,
          ),
        ],
      ),
    );
  }
}

class _LocalLabel extends StatelessWidget {
  const _LocalLabel({required this.provenance});

  final AiProvenance provenance;

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.shield_outlined, size: 16, color: AppColors.secondary),
      SizedBox(width: AppSpacing.xxs),
      Text('LOCAL', style: _overlineStyle),
    ],
  );
}

class _Provenance extends StatelessWidget {
  const _Provenance({required this.provenance});

  final AiProvenance provenance;

  @override
  Widget build(BuildContext context) {
    final source = switch (provenance.kind) {
      AiProvenanceKind.localAi => 'Local AI',
      AiProvenanceKind.deterministicRules => 'Local rules',
      AiProvenanceKind.humanEdited => 'Human edited',
    };
    final timestamp = _timestamp(provenance.createdAt);
    return Semantics(
      label: 'Processing provenance: $source, analyzed $timestamp',
      child: Text(
        'Analyzed locally | $timestamp'
        '${provenance.model == null ? '' : ' | ${provenance.model}'}',
        style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
      ),
    );
  }
}

class _AnswerFeedback extends StatefulWidget {
  const _AnswerFeedback({required this.item, required this.onFeedback});

  final TriageItem item;
  final AnswerFeedbackCallback onFeedback;

  @override
  State<_AnswerFeedback> createState() => _AnswerFeedbackState();
}

class _AnswerFeedbackState extends State<_AnswerFeedback> {
  bool _saving = false;
  bool _saved = false;

  Future<void> _save(FeedbackKind kind) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saved = false;
    });
    final result = await widget.onFeedback(kind, widget.item);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = result is DomainSuccess<void>;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('WAS THIS USEFUL?', style: _overlineStyle),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          OutlinedButton.icon(
            onPressed: _saving ? null : () => _save(FeedbackKind.mattered),
            icon: const Icon(Icons.thumb_up_outlined, size: 16),
            label: const Text('This mattered'),
          ),
          OutlinedButton.icon(
            onPressed: _saving ? null : () => _save(FeedbackKind.didNotNeedMe),
            icon: const Icon(Icons.visibility_off_outlined, size: 16),
            label: const Text('This did not need me'),
          ),
        ],
      ),
      if (_saving) const LinearProgressIndicator(),
      if (_saved)
        const Text(
          'Feedback saved locally.',
          style: TextStyle(fontSize: 12, color: AppColors.secondary),
        ),
    ],
  );
}

class _CorrectionFeedback extends StatefulWidget {
  const _CorrectionFeedback({required this.onCorrection});

  final AnswerCorrectionCallback onCorrection;

  @override
  State<_CorrectionFeedback> createState() => _CorrectionFeedbackState();
}

class _CorrectionFeedbackState extends State<_CorrectionFeedback> {
  bool _saving = false;
  FeedbackKind? _saved;

  Future<void> _save(FeedbackKind kind) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saved = null;
    });
    final result = await widget.onCorrection(kind);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (result is DomainSuccess<void>) _saved = kind;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('REPORT AN ISSUE', style: _overlineStyle),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final entry in const <(FeedbackKind, String)>[
            (FeedbackKind.incorrectFact, 'Incorrect fact'),
            (FeedbackKind.missedQuestion, 'Missed question'),
            (FeedbackKind.wrongNextAction, 'Wrong next action'),
            (
              FeedbackKind.incorrectDeadlineOrCommitment,
              'Incorrect deadline or commitment',
            ),
          ])
            OutlinedButton(
              onPressed: _saving ? null : () => _save(entry.$1),
              child: Text(entry.$2),
            ),
        ],
      ),
      if (_saving) const LinearProgressIndicator(),
      if (_saved != null)
        const Text(
          'Correction saved locally.',
          style: TextStyle(fontSize: 12, color: AppColors.secondary),
        ),
    ],
  );
}

List<EvidenceRef> _allEvidence(ThreadAnalysisResult analysis) {
  final byId = <String, EvidenceRef>{};
  void addAll(Iterable<EvidenceRef> evidence) {
    for (final ref in evidence) {
      byId[ref.messageId.value] = ref;
    }
  }

  addAll(analysis.decisions.expand((item) => item.evidence));
  addAll(analysis.openQuestions.expand((item) => item.evidence));
  addAll(analysis.commitments.expand((item) => item.evidence));
  addAll(analysis.deadlines.expand((item) => item.evidence));
  addAll(analysis.risksOrContradictions.expand((item) => item.evidence));
  addAll(analysis.recommendedNextAction.evidence);
  addAll(analysis.uncertainties.expand((item) => item.evidence));
  return byId.values.toList(growable: false);
}

String _incompleteContextText(ThreadAnalysisState state) {
  final parts = <String>[
    if (state.wasContextTruncated)
      'The conversation exceeded the context limit.',
    if (state.missingBodyMessageIds.isNotEmpty)
      '${state.missingBodyMessageIds.length} message '
          '${state.missingBodyMessageIds.length == 1 ? 'body was' : 'bodies were'} unavailable.',
  ];
  return parts.join(' ');
}

String _countLabel(int count) => switch (count) {
  0 => 'No',
  1 => 'One',
  2 => 'Two',
  3 => 'Three',
  4 => 'Four',
  5 => 'Five',
  6 => 'Six',
  7 => 'Seven',
  _ => '$count',
};

String _deadlineLabel(DeadlineOrConsequence value) {
  final date = value.dateTime;
  if (date == null) {
    return value.kind == TemporalClaimKind.inferred
        ? 'Inferred consequence'
        : 'No deadline stated';
  }
  final local = date.toLocal();
  return 'Due ${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year}';
}

String _evidenceLabel(int count) =>
    'Evidence from $count supporting ${count == 1 ? 'message' : 'messages'}';

String _timestamp(DateTime value) {
  final local = value.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year} '
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

Color _confidenceColor(ConfidenceLevel confidence) => switch (confidence) {
  ConfidenceLevel.high => AppColors.secondary,
  ConfidenceLevel.medium => AppColors.warning,
  ConfidenceLevel.low => AppColors.danger,
};

const _overlineStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w800,
  color: AppColors.mutedInk,
);
