enum PerformanceOperation {
  warmLaunch,
  cachedBriefRender,
  cachedThreadOpen,
  draftSave,
  aiContextBuild,
  aiRuntimeRoundTrip,
  aiValidationAndPersistence,
  largeMailboxRead,
}

/// Content-free local performance observation.
///
/// The schema intentionally has no arbitrary labels, mailbox identifiers,
/// subjects, addresses, prompt text, or response text.
final class PerformanceMetric {
  const PerformanceMetric({
    required this.operation,
    required this.elapsed,
    required this.recordedAt,
    this.itemCount,
  });

  final PerformanceOperation operation;
  final Duration elapsed;
  final DateTime recordedAt;
  final int? itemCount;

  Map<String, Object> toJson() {
    final result = <String, Object>{
      'operation': operation.name,
      'elapsed_microseconds': elapsed.inMicroseconds,
      'recorded_at': recordedAt.toUtc().toIso8601String(),
    };
    final count = itemCount;
    if (count != null) result['item_count'] = count;
    return result;
  }
}

abstract interface class PerformanceRecorder {
  void record(PerformanceMetric metric);
}

final class InMemoryPerformanceRecorder implements PerformanceRecorder {
  final List<PerformanceMetric> _metrics = <PerformanceMetric>[];

  List<PerformanceMetric> get metrics => List.unmodifiable(_metrics);

  @override
  void record(PerformanceMetric metric) => _metrics.add(metric);
}
