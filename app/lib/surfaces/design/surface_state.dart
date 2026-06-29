import 'package:flutter/material.dart';
import 'package:private_email_agent/application/workspace_health.dart';
import 'package:private_email_agent/surfaces/design/design_tokens.dart';

enum SurfaceStatus { loading, empty, offline, error, partial, ready }

extension WorkspaceAvailabilityPresentation on WorkspaceAvailability {
  SurfaceStatus get surfaceStatus => switch (this) {
    WorkspaceAvailability.ready => SurfaceStatus.ready,
    WorkspaceAvailability.offlineCached => SurfaceStatus.offline,
    WorkspaceAvailability.partialCached => SurfaceStatus.partial,
    WorkspaceAvailability.unavailable => SurfaceStatus.error,
  };
}

extension SurfaceStatusPresentation on SurfaceStatus {
  String get label => switch (this) {
    SurfaceStatus.loading => 'Loading',
    SurfaceStatus.empty => 'Empty',
    SurfaceStatus.offline => 'Offline',
    SurfaceStatus.error => 'Error',
    SurfaceStatus.partial => 'Partial',
    SurfaceStatus.ready => 'Ready',
  };

  IconData get icon => switch (this) {
    SurfaceStatus.loading => Icons.sync,
    SurfaceStatus.empty => Icons.inbox_outlined,
    SurfaceStatus.offline => Icons.cloud_off_outlined,
    SurfaceStatus.error => Icons.error_outline,
    SurfaceStatus.partial => Icons.warning_amber_outlined,
    SurfaceStatus.ready => Icons.check_circle_outline,
  };
}

class SurfaceStateView extends StatelessWidget {
  const SurfaceStateView({
    required this.status,
    required this.child,
    super.key,
    this.title,
    this.message,
    this.onRetry,
  });

  final SurfaceStatus status;
  final Widget child;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (status == SurfaceStatus.ready) {
      return child;
    }
    if (status == SurfaceStatus.offline || status == SurfaceStatus.partial) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StateBanner(status: status, title: title, message: message),
          Expanded(child: child),
        ],
      );
    }

    return Semantics(
      liveRegion: true,
      label: '${status.label} state',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status == SurfaceStatus.loading)
                  const SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                else
                  Icon(status.icon, size: 30, color: _statusColor(status)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title ?? status.label,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SurfaceStatusLabel extends StatelessWidget {
  const SurfaceStatusLabel({required this.status, super.key});

  final SurfaceStatus status;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Surface status: ${status.label}',
      child: _MetadataLabel(
        icon: status.icon,
        text: status.label,
        foreground: _statusColor(status),
      ),
    );
  }
}

class _StateBanner extends StatelessWidget {
  const _StateBanner({
    required this.status,
    required this.title,
    required this.message,
  });

  final SurfaceStatus status;
  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final background = status == SurfaceStatus.offline
        ? AppColors.secondarySoft
        : AppColors.warningSoft;
    return Semantics(
      liveRegion: true,
      label: '${status.label} state',
      child: ColoredBox(
        color: background,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(status.icon, color: _statusColor(status)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message == null
                      ? title ?? status.label
                      : '${title ?? status.label}: $message',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataLabel extends StatelessWidget {
  const _MetadataLabel({
    required this.icon,
    required this.text,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.08),
        border: Border.all(color: foreground.withValues(alpha: 0.28)),
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

Color _statusColor(SurfaceStatus status) => switch (status) {
  SurfaceStatus.error => AppColors.danger,
  SurfaceStatus.partial => AppColors.warning,
  SurfaceStatus.offline => AppColors.secondary,
  _ => AppColors.primary,
};
