import 'package:private_email_agent/core/domain/domain.dart';

/// User-visible availability after an operation has attempted to refresh.
///
/// Cached state is deliberately represented separately from success: a
/// failed network or local-AI refresh must not make valid local data disappear.
enum WorkspaceAvailability { ready, offlineCached, partialCached, unavailable }

final class WorkspaceHealth {
  const WorkspaceHealth({
    required this.availability,
    required this.failures,
    required this.cachedContentAvailable,
  });

  final WorkspaceAvailability availability;
  final List<DomainFailure> failures;
  final bool cachedContentAvailable;

  bool get canUseCachedContent =>
      cachedContentAvailable &&
      availability != WorkspaceAvailability.unavailable;

  bool get retryable => failures.any((failure) => failure.retryable);
}

/// Converts transport, local-runtime, partial-sync, and cache failures into a
/// small honest state model shared by the application and presentation layer.
final class WorkspaceHealthPolicy {
  const WorkspaceHealthPolicy();

  WorkspaceHealth evaluate({
    required bool cachedContentAvailable,
    DomainFailure? failure,
    List<DomainFailure> partialFailures = const <DomainFailure>[],
  }) {
    final failures = failure == null
        ? <DomainFailure>[...partialFailures]
        : <DomainFailure>[failure, ...partialFailures];
    if (failures.isEmpty) {
      return WorkspaceHealth(
        availability: WorkspaceAvailability.ready,
        failures: const <DomainFailure>[],
        cachedContentAvailable: cachedContentAvailable,
      );
    }
    if (!cachedContentAvailable) {
      return WorkspaceHealth(
        availability: WorkspaceAvailability.unavailable,
        failures: failures,
        cachedContentAvailable: false,
      );
    }

    final onlyConnectivityFailures = failures.every(
      (item) => _connectivityFailures.contains(item.category),
    );
    return WorkspaceHealth(
      availability: onlyConnectivityFailures
          ? WorkspaceAvailability.offlineCached
          : WorkspaceAvailability.partialCached,
      failures: failures,
      cachedContentAvailable: true,
    );
  }
}

const _connectivityFailures = <FailureCategory>{
  FailureCategory.dns,
  FailureCategory.tls,
  FailureCategory.authentication,
  FailureCategory.imapUnavailable,
  FailureCategory.smtpUnavailable,
  FailureCategory.rateLimited,
  FailureCategory.temporaryServer,
  FailureCategory.offline,
};
