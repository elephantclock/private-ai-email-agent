import 'package:flutter/material.dart';
import 'package:private_email_agent/surfaces/design/design_tokens.dart';
import 'package:private_email_agent/surfaces/design/surface_state.dart';

class SurfaceFrame extends StatelessWidget {
  const SurfaceFrame({
    required this.title,
    required this.outcome,
    required this.scope,
    required this.status,
    required this.provenance,
    required this.authority,
    required this.child,
    super.key,
    this.actions = const <Widget>[],
    this.evidence = const <Widget>[],
    this.takeover,
    this.expanded = true,
    this.onToggleExpanded,
  });

  final String title;
  final String outcome;
  final String scope;
  final SurfaceStatus status;
  final String provenance;
  final String authority;
  final Widget child;
  final List<Widget> actions;
  final List<Widget> evidence;
  final Widget? takeover;
  final bool expanded;
  final VoidCallback? onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$title surface',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(outcome, style: textTheme.bodyLarge),
                    ],
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ...actions,
                    if (onToggleExpanded != null)
                      Tooltip(
                        message: expanded
                            ? 'Collapse surface'
                            : 'Expand surface',
                        child: IconButton(
                          onPressed: onToggleExpanded,
                          icon: Icon(
                            expanded ? Icons.unfold_less : Icons.unfold_more,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                SurfaceStatusLabel(status: status),
                _FrameMetadata(
                  semanticLabel: 'Processing provenance: $provenance',
                  icon: Icons.memory_outlined,
                  text: provenance,
                ),
                _FrameMetadata(
                  semanticLabel: 'Authority level: $authority',
                  icon: Icons.lock_outline,
                  text: authority,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              scope,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
            ),
            if (expanded) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Divider(height: 1),
              ),
              child,
              if (evidence.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('Evidence', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: evidence,
                ),
              ],
              if (takeover != null) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Divider(height: 1),
                ),
                takeover!,
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _FrameMetadata extends StatelessWidget {
  const _FrameMetadata({
    required this.semanticLabel,
    required this.icon,
    required this.text,
  });

  final String semanticLabel;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.mutedInk),
            const SizedBox(width: 6),
            Text(text, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
