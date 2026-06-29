import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/persistence/persistence.dart';

void main() {
  test('schema version 1 creates the complete expected Drift schema', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 1);
    await db.validateDatabaseSchema(
      options: const ValidationOptions(validateDropped: true),
    );
  });

  test(
    'account configuration schema contains references but no secrets',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final columns = await db
          .customSelect('PRAGMA table_info(account_configs)')
          .get();
      final names = columns.map((row) => row.read<String>('name')).toSet();

      expect(
        names,
        containsAll(<String>{'imap_credential_ref', 'smtp_credential_ref'}),
      );
      expect(names.where((name) => name.contains('password')), isEmpty);
      expect(names.where((name) => name.contains('secret')), isEmpty);
    },
  );
}
