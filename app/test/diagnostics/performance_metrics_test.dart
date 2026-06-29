import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/diagnostics/diagnostics.dart';

void main() {
  test(
    'performance metrics contain timing and counts but no content fields',
    () {
      final recorder = InMemoryPerformanceRecorder();
      recorder.record(
        PerformanceMetric(
          operation: PerformanceOperation.largeMailboxRead,
          elapsed: const Duration(milliseconds: 12),
          recordedAt: DateTime.utc(2026, 6, 28),
          itemCount: 500,
        ),
      );

      final json = recorder.metrics.single.toJson();
      expect(json, <String, Object>{
        'operation': 'largeMailboxRead',
        'elapsed_microseconds': 12000,
        'recorded_at': '2026-06-28T00:00:00.000Z',
        'item_count': 500,
      });
      expect(
        json.keys,
        isNot(containsAll(<String>['subject', 'address', 'body', 'prompt'])),
      );
    },
  );
}
