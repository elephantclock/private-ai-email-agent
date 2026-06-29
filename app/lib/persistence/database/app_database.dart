import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:private_email_agent/persistence/database/tables.dart';

part 'app_database.g.dart';

/// Local-first SQLite cache for mailbox state (ADR 0002: Drift + drift_flutter).
///
/// Holds no secrets — only account metadata and cached mail/analysis state.
/// Construct with the default constructor in the app, or [AppDatabase.forTesting]
/// with an injected executor (in-memory or a temp file) in tests.
@DriftDatabase(
  tables: [
    Accounts,
    AccountConfigs,
    Folders,
    Messages,
    MessageContents,
    Threads,
    SyncCheckpoints,
    TriageResults,
    ThreadAnalyses,
    LocalDrafts,
    FeedbackEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'private_email_agent'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (Migrator m) => m.createAll());
}
