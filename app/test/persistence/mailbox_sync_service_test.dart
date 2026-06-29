import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';

import 'persistence_test_support.dart';

void main() {
  late AppDatabase db;
  late DriftMailCacheRepository cache;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cache = DriftMailCacheRepository(db);
  });
  tearDown(() => db.close());

  test('initial sync fetches bounded window and persists checkpoint', () async {
    final provider = _StubProvider(
      initial: DomainSuccess<MailSyncBatch>(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
        ),
      ),
    );
    final service = MailboxSyncService(provider: provider, cache: cache);

    final result = await service(testAccountId);

    expect(result, isA<DomainSuccess<MailSyncBatch>>());
    expect(provider.initialCalls, 1);
    expect(provider.incrementalCalls, 0);
    final checkpoints =
        (await cache.loadSyncCheckpoints(testAccountId)
                as DomainSuccess<List<FolderSyncCheckpoint>>)
            .value;
    expect(checkpoints.single.opaqueCursor, 'uidvalidity=7;uid=1');
  });

  test('incremental sync uses durable checkpoints and upserts once', () async {
    await cache.saveSyncBatch(
      MailSyncBatch(
        messages: <MailMessageEnvelope>[envelope(1)],
        checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
      ),
    );
    final provider = _StubProvider(
      incremental: DomainSuccess<MailSyncBatch>(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(2)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(2)],
        ),
      ),
    );

    final result = await MailboxSyncService(provider: provider, cache: cache)(
      testAccountId,
    );

    expect(result, isA<DomainSuccess<MailSyncBatch>>());
    expect(provider.incrementalCalls, 1);
    expect(provider.lastCheckpoints.single.opaqueCursor, 'uidvalidity=7;uid=1');
    final messages =
        (await cache.loadAccountMessages(testAccountId)
                as DomainSuccess<List<MailMessageEnvelope>>)
            .value;
    expect(messages.map((message) => message.subject), <String>[
      'Subject 1',
      'Subject 2',
    ]);
  });

  test('partial folder failure preserves previously valid cache', () async {
    await cache.saveSyncBatch(
      MailSyncBatch(
        messages: <MailMessageEnvelope>[envelope(1)],
        checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
      ),
    );
    final provider = _StubProvider(
      incremental: DomainSuccess<MailSyncBatch>(
        MailSyncBatch(
          messages: const <MailMessageEnvelope>[],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
          partialFailures: const <DomainFailure>[
            DomainFailure(
              category: FailureCategory.sync,
              message: 'Sent folder unavailable',
              code: 'folder_sync_failed',
            ),
          ],
        ),
      ),
    );

    final result = await MailboxSyncService(provider: provider, cache: cache)(
      testAccountId,
    );

    expect(result, isA<DomainSuccess<MailSyncBatch>>());
    final messages =
        (await cache.loadAccountMessages(testAccountId)
                as DomainSuccess<List<MailMessageEnvelope>>)
            .value;
    expect(messages.single.id, messageId(1));
  });

  test(
    'UIDVALIDITY change replaces cache and invalidates analyses atomically',
    () async {
      await cache.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
        ),
      );
      await cache.cacheMessageContent(
        NormalizedMessageContent(
          messageId: messageId(1),
          normalizedPlainText: 'old body',
          sanitizedDisplayText: 'old body',
          attachments: const <AttachmentMetadata>[],
        ),
      );
      await db
          .into(db.threads)
          .insert(
            ThreadsCompanion.insert(
              id: 'thread_1',
              accountId: testAccountId.value,
              normalizedSubject: const Value('subject'),
              messageCount: const Value(1),
              updatedAt: DateTime.utc(2026, 6, 27),
            ),
          );
      await db
          .into(db.threadAnalyses)
          .insert(
            ThreadAnalysesCompanion.insert(
              threadId: 'thread_1',
              payloadJson: '{}',
              createdAt: DateTime.utc(2026, 6, 27),
            ),
          );
      await db
          .into(db.triageResults)
          .insert(
            TriageResultsCompanion.insert(
              accountId: testAccountId.value,
              payloadJson: '{}',
              createdAt: DateTime.utc(2026, 6, 27),
            ),
          );
      await db
          .into(db.localDrafts)
          .insert(
            LocalDraftsCompanion.insert(
              id: 'draft_1',
              threadId: 'thread_1',
              payloadJson: '{}',
              updatedAt: DateTime.utc(2026, 6, 27),
            ),
          );

      final fresh = envelope(1, uidValidity: 8);
      final provider = _StubProvider(
        incremental: DomainSuccess<MailSyncBatch>(
          MailSyncBatch(
            messages: const <MailMessageEnvelope>[],
            checkpoints: <FolderSyncCheckpoint>[checkpoint(1)],
            partialFailures: const <DomainFailure>[
              DomainFailure(
                category: FailureCategory.sync,
                message: 'uidvalidity changed; full resync required',
                code: 'uidvalidity_changed',
              ),
            ],
          ),
        ),
        initial: DomainSuccess<MailSyncBatch>(
          MailSyncBatch(
            messages: <MailMessageEnvelope>[fresh],
            checkpoints: <FolderSyncCheckpoint>[checkpoint(1, uidValidity: 8)],
          ),
        ),
      );

      final result = await MailboxSyncService(provider: provider, cache: cache)(
        testAccountId,
      );

      expect(result, isA<DomainSuccess<MailSyncBatch>>());
      expect(provider.incrementalCalls, 1);
      expect(provider.initialCalls, 1);
      final messages =
          (await cache.loadAccountMessages(testAccountId)
                  as DomainSuccess<List<MailMessageEnvelope>>)
              .value;
      expect(messages.single.id, fresh.id);
      expect(
        await cache.loadMessageContent(messageId(1)),
        isA<DomainFailureResult<NormalizedMessageContent>>(),
      );
      expect(await db.select(db.threadAnalyses).get(), isEmpty);
      expect(await db.select(db.triageResults).get(), isEmpty);
      expect(await db.select(db.localDrafts).get(), hasLength(1));
    },
  );
}

final class _StubProvider implements MailProvider {
  _StubProvider({
    this.initial = const DomainFailureResult<MailSyncBatch>(
      DomainFailure(
        category: FailureCategory.unknown,
        message: 'unexpected initial',
      ),
    ),
    this.incremental = const DomainFailureResult<MailSyncBatch>(
      DomainFailure(
        category: FailureCategory.unknown,
        message: 'unexpected incremental',
      ),
    ),
  });

  final DomainResult<MailSyncBatch> initial;
  final DomainResult<MailSyncBatch> incremental;
  int initialCalls = 0;
  int incrementalCalls = 0;
  List<FolderSyncCheckpoint> lastCheckpoints = const [];

  @override
  Future<DomainResult<MailSyncBatch>> fetchInitialWindow({
    required AccountId accountId,
    required InitialSyncWindow window,
  }) async {
    initialCalls++;
    return initial;
  }

  @override
  Future<DomainResult<MailSyncBatch>> fetchIncrementalChanges({
    required AccountId accountId,
    required List<FolderSyncCheckpoint> checkpoints,
  }) async {
    incrementalCalls++;
    lastCheckpoints = checkpoints;
    return incremental;
  }

  @override
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  ) => throw UnimplementedError();

  @override
  Future<DomainResult<List<MailFolder>>> discoverFolders(AccountId accountId) =>
      throw UnimplementedError();

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) => throw UnimplementedError();

  @override
  Future<DomainResult<SmtpValidation>> validateSmtpConnection(
    MailEndpointConfig config,
  ) => throw UnimplementedError();
}
