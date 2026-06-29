import 'package:drift/drift.dart';

/// Drift table definitions for the local-first mailbox cache.
///
/// Storage rules:
/// - Opaque domain ids (`AccountId`/`FolderId`/`MessageId`/`ThreadId`/`DraftId`)
///   are stored as their `.value` text and used as primary keys.
/// - **No credential/secret columns exist.** Host and username are metadata and
///   are fine; the password stays in the platform secure store (Keychain),
///   referenced only by `credentialRef`.
/// - Address lists, references, flags, and attachment metadata are stored as
///   JSON text on the cache rows (a read cache, not a relational query surface).

/// Account display record (the `AccountsRepository` surface).
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get emailAddress => text()();
  TextColumn get emailDisplayName => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Full endpoint configuration (the `MailAccountConfigStore` surface).
///
/// `*CredentialRef` columns hold the secure-store *reference*, never a secret.
class AccountConfigs extends Table {
  TextColumn get accountId => text()();
  TextColumn get displayName => text()();
  TextColumn get emailAddress => text()();
  TextColumn get emailDisplayName => text().nullable()();

  TextColumn get imapHost => text()();
  IntColumn get imapPort => integer()();
  TextColumn get imapTlsMode => text()();
  TextColumn get imapUsername => text()();
  TextColumn get imapCredentialRef => text()();

  TextColumn get smtpHost => text()();
  IntColumn get smtpPort => integer()();
  TextColumn get smtpTlsMode => text()();
  TextColumn get smtpUsername => text()();
  TextColumn get smtpCredentialRef => text()();

  @override
  Set<Column<Object>> get primaryKey => {accountId};
}

class Folders extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text()();
  TextColumn get displayName => text()();
  TextColumn get path => text()();
  TextColumn get role => text()();
  BoolColumn get selectable => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cached message envelopes. `uid`/`uidValidity` are first-class columns (the
/// source of truth for incremental sync), even though they are also encoded
/// inside the opaque [id].
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text()();
  TextColumn get folderId => text()();
  IntColumn get uid => integer()();
  IntColumn get uidValidity => integer()();
  TextColumn get threadId => text().nullable()();
  TextColumn get internetMessageId => text().nullable()();
  TextColumn get inReplyTo => text().nullable()();
  TextColumn get subject => text()();
  TextColumn get fromAddress => text()();
  TextColumn get fromDisplayName => text().nullable()();
  TextColumn get toRecipientsJson => text()();
  TextColumn get ccJson => text()();
  TextColumn get replyToJson => text()();
  TextColumn get referencesJson => text()();
  TextColumn get flagsJson => text()();
  DateTimeColumn get sentAt => dateTime()();
  DateTimeColumn get receivedAt => dateTime()();
  BoolColumn get hasAttachments => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Normalized, sanitized message bodies, loaded on demand.
class MessageContents extends Table {
  TextColumn get messageId => text()();
  TextColumn get normalizedPlainText => text()();
  TextColumn get sanitizedDisplayText => text()();
  TextColumn get attachmentsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {messageId};
}

/// Thread-level metadata (populated by P6-T04 reconstruction; membership is
/// also carried by [Messages.threadId]).
class Threads extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text()();
  TextColumn get normalizedSubject => text().nullable()();
  BoolColumn get isUncertain => boolean().withDefault(const Constant(false))();
  IntColumn get messageCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Per-folder incremental sync cursor (the `opaqueCursor` is the
/// `uidvalidity=N;uid=M` string).
class SyncCheckpoints extends Table {
  TextColumn get folderId => text()();
  TextColumn get accountId => text()();
  TextColumn get opaqueCursor => text()();

  @override
  Set<Column<Object>> get primaryKey => {folderId};
}

/// Latest triage result per account, stored as the versioned AI JSON payload.
@DataClassName('TriageResultRow')
class TriageResults extends Table {
  TextColumn get accountId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {accountId};
}

/// Latest thread analysis per thread, stored as the versioned AI JSON payload.
class ThreadAnalyses extends Table {
  TextColumn get threadId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {threadId};
}

/// Locally prepared drafts (never sent). Stored as a JSON payload keyed by id.
class LocalDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get threadId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// User feedback records, stored as a JSON payload.
class FeedbackEntries extends Table {
  IntColumn get rowId => integer().autoIncrement()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
}
