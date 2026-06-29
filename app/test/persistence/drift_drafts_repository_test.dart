@TestOn('vm')
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/persistence.dart'
    hide LocalDraft;

import 'draft_test_support.dart';

void main() {
  test('saves, versions, orders, and deletes local drafts', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftDraftsRepository(database);
    final original = localDraft();

    final first =
        (await repository.saveDraft(original) as DomainSuccess<LocalDraft>)
            .value;
    expect(first.version, 1);

    final editedInput = localDraft(
      body: 'Thanks. The revised date works for us.',
      updatedAt: DateTime.utc(2026, 6, 28, 11),
    );
    final edited =
        (await repository.saveDraft(editedInput) as DomainSuccess<LocalDraft>)
            .value;
    expect(edited.version, 2);
    expect(edited.baseline.bodyText, original.bodyText);
    expect(edited.bodyChanged, isTrue);
    expect(edited.initialGeneratedLength, original.bodyText.length);

    await repository.saveDraft(
      localDraft(id: 'draft_2', updatedAt: DateTime.utc(2026, 6, 28, 12)),
    );
    var loaded =
        (await repository.loadDraftsForThread(const ThreadId('thread_1'))
                as DomainSuccess<List<LocalDraft>>)
            .value;
    expect(loaded.map((draft) => draft.id.value), <String>[
      'draft_2',
      'draft_1',
    ]);
    expect(loaded.last.version, 2);

    expect(
      await repository.deleteDraft(const DraftId('draft_1')),
      isA<DomainSuccess<void>>(),
    );
    loaded =
        (await repository.loadDraftsForThread(const ThreadId('thread_1'))
                as DomainSuccess<List<LocalDraft>>)
            .value;
    expect(loaded.map((draft) => draft.id.value), <String>['draft_2']);
  });

  test('saved draft and generated baseline survive restart', () async {
    final directory = await Directory.systemTemp.createTemp('pea_draft_test');
    final file = File('${directory.path}/drafts.sqlite');
    try {
      final firstDatabase = AppDatabase.forTesting(NativeDatabase(file));
      await DriftDraftsRepository(firstDatabase).saveDraft(localDraft());
      await firstDatabase.close();

      final secondDatabase = AppDatabase.forTesting(NativeDatabase(file));
      final drafts =
          (await DriftDraftsRepository(
                    secondDatabase,
                  ).loadDraftsForThread(const ThreadId('thread_1'))
                  as DomainSuccess<List<LocalDraft>>)
              .value;
      expect(drafts.single.bodyText, 'Thanks. I confirm the date.');
      expect(drafts.single.baseline.bodyText, drafts.single.bodyText);
      expect(drafts.single.version, 1);
      await secondDatabase.close();
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
