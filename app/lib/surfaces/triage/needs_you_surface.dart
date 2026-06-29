import 'package:flutter/material.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';

typedef TriageFeedbackCallback =
    Future<DomainResult<void>> Function(FeedbackKind kind, TriageItem? item);

class NeedsYouSurface extends StatelessWidget {
  const NeedsYouSurface({
    required this.result,
    required this.onSelected,
    required this.onEvidence,
    required this.onPrepareDraft,
    required this.onFeedback,
    super.key,
    this.selectedThreadId,
  });

  final TriageResult result;
  final ThreadId? selectedThreadId;
  final ValueChanged<TriageItem> onSelected;
  final ValueChanged<EvidenceRef> onEvidence;
  final VoidCallback onPrepareDraft;
  final TriageFeedbackCallback onFeedback;

  @override
  Widget build(BuildContext context) {
    if (result.items.isEmpty) {
      return _EmptyNeedsYou(provenance: result.provenance);
    }

    final visibleItems = result.items.take(7).toList(growable: false);
    final selected = visibleItems.firstWhere(
      (item) => item.threadId == selectedThreadId,
      orElse: () => visibleItems.first,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final showList = constraints.maxWidth >= 700;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showList)
              SizedBox(
                width: constraints.maxWidth >= 1050 ? 336 : 280,
                child: _NeedsYouList(
                  items: visibleItems,
                  selected: selected,
                  hiddenItemCount: result.items.length - visibleItems.length,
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
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!showList && visibleItems.length > 1) ...[
                            _CompactItemPicker(
                              items: visibleItems,
                              selected: selected,
                              onSelected: onSelected,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          _NeedsYouDetail(
                            item: selected,
                            provenance: result.provenance,
                            onEvidence: onEvidence,
                            onPrepareDraft: onPrepareDraft,
                            onFeedback: onFeedback,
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
}

class _NeedsYouList extends StatelessWidget {
  const _NeedsYouList({
    required this.items,
    required this.selected,
    required this.hiddenItemCount,
    required this.onSelected,
  });

  final List<TriageItem> items;
  final TriageItem selected;
  final int hiddenItemCount;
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
          _NeedsYouListItem(
            item: item,
            selected: item.threadId == selected.threadId,
            onTap: () => onSelected(item),
          ),
        if (hiddenItemCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(
              '$hiddenItemCount more high-priority '
              '${hiddenItemCount == 1 ? 'item is' : 'items are'} available '
              'through source mail.',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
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

class _NeedsYouListItem extends StatelessWidget {
  const _NeedsYouListItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final TriageItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.surface : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.minimumTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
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
              style: const TextStyle(fontSize: 11, color: AppColors.mutedInk),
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
  );
}

class _CompactItemPicker extends StatelessWidget {
  const _CompactItemPicker({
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
    decoration: const InputDecoration(labelText: 'Needs You'),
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

class _NeedsYouDetail extends StatelessWidget {
  const _NeedsYouDetail({
    required this.item,
    required this.provenance,
    required this.onEvidence,
    required this.onPrepareDraft,
    required this.onFeedback,
  });

  final TriageItem item;
  final AiProvenance provenance;
  final ValueChanged<EvidenceRef> onEvidence;
  final VoidCallback onPrepareDraft;
  final TriageFeedbackCallback onFeedback;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey<String>('needs-you-${item.threadId.value}'),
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
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _StatusLabel(
                label: item.confidence.name.toUpperCase(),
                color: _confidenceColor(item.confidence),
              ),
              Text(
                _deadlineLabel(item.deadlineOrConsequence),
                style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.title,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.whyItMatters,
                style: const TextStyle(fontSize: 17, color: AppColors.bodyInk),
              ),
              const SizedBox(height: AppSpacing.lg),
              _TriageFact(
                icon: Icons.schedule_outlined,
                label: 'CONSEQUENCE',
                text: item.deadlineOrConsequence.text,
                detail:
                    item.deadlineOrConsequence.kind ==
                        TemporalClaimKind.inferred
                    ? 'Inferred from the conversation'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              _TriageFact(
                icon: Icons.auto_awesome,
                label: 'RECOMMENDATION',
                text: item.recommendedAction,
                emphasized: true,
              ),
              if (item.uncertainties.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                _Uncertainties(uncertainties: item.uncertainties),
              ],
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: item.evidence.isEmpty
                    ? null
                    : () => onEvidence(item.evidence.first),
                icon: const Icon(Icons.article_outlined, size: 17),
                label: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_evidenceLabel(item.evidence.length)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _Provenance(provenance: provenance),
              const SizedBox(height: AppSpacing.md),
              _TriageFeedback(item: item, onFeedback: onFeedback),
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
                FilledButton(
                  onPressed: onPrepareDraft,
                  child: const Text('Prepare acceptance'),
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

class _TriageFeedback extends StatefulWidget {
  const _TriageFeedback({required this.item, required this.onFeedback});

  final TriageItem item;
  final TriageFeedbackCallback onFeedback;

  @override
  State<_TriageFeedback> createState() => _TriageFeedbackState();
}

class _TriageFeedbackState extends State<_TriageFeedback> {
  bool _saving = false;
  FeedbackKind? _savedKind;
  String? _error;

  Future<void> _save(FeedbackKind kind) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await widget.onFeedback(
      kind,
      kind == FeedbackKind.importantMissing ? null : widget.item,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (result is DomainSuccess<void>) {
        _savedKind = kind;
      } else {
        _error = 'Feedback could not be saved locally.';
      }
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Triage feedback',
    child: Column(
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
              onPressed: _saving
                  ? null
                  : () => _save(FeedbackKind.didNotNeedMe),
              icon: const Icon(Icons.visibility_off_outlined, size: 16),
              label: const Text('This did not need me'),
            ),
            TextButton.icon(
              onPressed: _saving
                  ? null
                  : () => _save(FeedbackKind.importantMissing),
              icon: const Icon(Icons.report_outlined, size: 16),
              label: const Text('Something important is missing'),
            ),
          ],
        ),
        if (_saving) ...[
          const SizedBox(height: AppSpacing.xs),
          const LinearProgressIndicator(),
        ] else if (_savedKind != null) ...[
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Feedback saved locally.',
            style: TextStyle(fontSize: 12, color: AppColors.secondary),
          ),
        ] else if (_error != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _error!,
            style: const TextStyle(fontSize: 12, color: AppColors.danger),
          ),
        ],
      ],
    ),
  );
}

class _TriageFact extends StatelessWidget {
  const _TriageFact({
    required this.icon,
    required this.label,
    required this.text,
    this.detail,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final String text;
  final String? detail;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: emphasized ? AppColors.primarySoft : AppColors.canvasLight,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadii.small),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.agentDark),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: _overlineStyle),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                text,
                style: TextStyle(
                  fontSize: emphasized ? 20 : 15,
                  fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  detail!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedInk,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Uncertainties extends StatelessWidget {
  const _Uncertainties({required this.uncertainties});

  final List<Uncertainty> uncertainties;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.warningSoft,
      border: Border.all(color: AppColors.warning),
      borderRadius: BorderRadius.circular(AppRadii.small),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('UNCERTAINTY', style: _overlineStyle),
        const SizedBox(height: AppSpacing.xs),
        for (final uncertainty in uncertainties)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text(uncertainty.text),
          ),
      ],
    ),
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
    final runtime = <String>[
      if (provenance.runtime != null) provenance.runtime!,
      if (provenance.model != null) provenance.model!,
    ].join(' | ');
    final timestamp = _timestamp(provenance.createdAt);
    return Semantics(
      label: 'Processing provenance: $source, analyzed $timestamp',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 17,
            color: AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analyzed locally | $timestamp',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (runtime.isNotEmpty)
                  Text(
                    '$source | $runtime',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedInk,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNeedsYou extends StatelessWidget {
  const _EmptyNeedsYou({required this.provenance});

  final AiProvenance provenance;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.canvas,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 48,
                color: AppColors.secondary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Nothing needs your attention',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Recent conversations were reviewed locally. Source mail remains available in Mail.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.bodyInk),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Provenance(provenance: provenance),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xxs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Icon(Icons.circle, size: 8, color: color),
      Text(
        '$label CONFIDENCE',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ],
  );
}

const _overlineStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w800,
  color: AppColors.mutedInk,
);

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
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year} $hour:$minute';
}

Color _confidenceColor(ConfidenceLevel confidence) => switch (confidence) {
  ConfidenceLevel.high => AppColors.secondary,
  ConfidenceLevel.medium => AppColors.warning,
  ConfidenceLevel.low => AppColors.danger,
};
