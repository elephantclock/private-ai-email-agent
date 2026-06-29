import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

void main() {
  test('persists local feedback with its analysis version', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftFeedbackRepository(database);
    final analysisCreatedAt = DateTime.utc(2026, 6, 28, 8);
    final createdAt = DateTime.utc(2026, 6, 28, 10);

    final result = await repository.saveFeedback(
      FeedbackRecord(
        targetType: FeedbackTargetType.triageItem,
        targetId: 'thread_1',
        kind: FeedbackKind.didNotNeedMe,
        analysisCreatedAt: analysisCreatedAt,
        createdAt: createdAt,
        note: 'No action was required.',
      ),
    );

    expect(result, isA<DomainSuccess<void>>());
    final row = await database.select(database.feedbackEntries).getSingle();
    final payload = jsonDecode(row.payloadJson) as Map<String, Object?>;
    expect(payload['target_type'], 'triageItem');
    expect(payload['target_id'], 'thread_1');
    expect(payload['kind'], 'didNotNeedMe');
    expect(payload['analysis_created_at'], analysisCreatedAt.toIso8601String());
    expect(payload['created_at'], createdAt.toIso8601String());
    expect(payload['note'], 'No action was required.');
    expect(row.createdAt.toUtc(), createdAt);
  });
}
