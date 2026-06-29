import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/app/live_workspace_controller.dart';
import 'package:private_email_agent/app/production_workspace_root.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';
import 'package:private_email_agent/sync/sync.dart';
import 'package:private_email_agent/thread/thread.dart';
import 'package:private_email_agent/triage/triage.dart';

void main() {
  testWidgets('fresh production workspace opens secure account setup', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ProductionWorkspaceRoot(controller: _controller())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connect your mailbox'), findsOneWidget);
    expect(find.text('IMAP host'), findsOneWidget);
    expect(find.text('SMTP host'), findsOneWidget);
    expect(find.text('Validate and connect'), findsOneWidget);
    expect(find.textContaining('Nothing will be sent'), findsOneWidget);
    expect(find.textContaining('macOS Keychain'), findsOneWidget);
  });

  test(
    'failed validation discards temporary secure-store credentials',
    () async {
      final store = InMemorySecretStore();
      final credentials = SecureCredentialStore(store);
      final controller = _controller(
        credentials: credentials,
        connect: _FailingConnect(),
      );

      final result = await controller.connect(_input());

      expect(result, isA<DomainFailureResult<AccountRecord>>());
      expect(
        await credentials.hasSecret(const CredentialRef('live-imap-1000')),
        isFalse,
      );
      expect(
        await credentials.hasSecret(const CredentialRef('live-smtp-1000')),
        isFalse,
      );
    },
  );

  test('live refresh syncs, caches bodies, and runs local triage', () async {
    final account = AccountRecord(
      id: const AccountId('account'),
      displayName: 'Test',
      emailAddress: const EmailAddress(address: 'user@example.com'),
      createdAt: DateTime.utc(2026, 6, 28),
    );
    final message = MailMessageEnvelope(
      id: const MessageId('message'),
      accountId: account.id,
      folderId: const FolderId('folder'),
      subject: 'Subject',
      from: const EmailAddress(address: 'sender@example.com'),
      to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
      sentAt: DateTime.utc(2026, 6, 28),
      receivedAt: DateTime.utc(2026, 6, 28),
      flags: const <MailFlag>{},
    );
    final cache = _CachedMailRepository(message);
    final controller = _controller(
      accounts: _AccountsRepository(<AccountRecord>[account]),
      cache: cache,
      sync: _SuccessfulSync(),
      refreshTriage: _SuccessfulRefreshTriage(),
    );

    final result = await controller.refresh(account);

    expect(result, isA<DomainSuccess<LiveWorkspaceState>>());
    final state = (result as DomainSuccess<LiveWorkspaceState>).value;
    expect(state.syncedMessageCount, 1);
    expect(state.cachedBodyCount, 1);
    expect(state.triage.provenance.model, 'test-local-model');
  });

  test(
    'mail outage opens cached triage instead of failing workspace',
    () async {
      final account = AccountRecord(
        id: const AccountId('account'),
        displayName: 'Test',
        emailAddress: const EmailAddress(address: 'user@example.com'),
        createdAt: DateTime.utc(2026, 6, 28),
      );
      final cached = _triageResult();
      final controller = _controller(
        accounts: _AccountsRepository(<AccountRecord>[account]),
        cache: _CachedMailRepository(null),
        analyses: _CachedAnalysesRepository(cached),
        sync: _FailingSync(),
      );

      final result = await controller.refresh(account);

      expect(result, isA<DomainSuccess<LiveWorkspaceState>>());
      final state = (result as DomainSuccess<LiveWorkspaceState>).value;
      expect(state.triage, same(cached));
      expect(
        state.partialSyncFailures.single.category,
        FailureCategory.offline,
      );
      expect(
        controller.diagnostics.any(
          (event) =>
              event.stage == LiveDiagnosticStage.mailSync && !event.succeeded,
        ),
        isTrue,
      );
      expect(
        controller.diagnostics.map((event) => event.technicalSummary).join(),
        isNot(contains('sender@example.com')),
      );
    },
  );

  test(
    'reuses cached triage when no new mail (skips the local model)',
    () async {
      final account = AccountRecord(
        id: const AccountId('account'),
        displayName: 'Test',
        emailAddress: const EmailAddress(address: 'user@example.com'),
        createdAt: DateTime.utc(2026, 6, 28),
      );
      // Newest message predates the cached triage (createdAt 2026-06-28), so
      // nothing has arrived since the last run.
      final message = MailMessageEnvelope(
        id: const MessageId('message'),
        accountId: account.id,
        folderId: const FolderId('folder'),
        subject: 'Subject',
        from: const EmailAddress(address: 'sender@example.com'),
        to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
        sentAt: DateTime.utc(2026, 6, 27),
        receivedAt: DateTime.utc(2026, 6, 27),
        flags: const <MailFlag>{},
      );
      final cached = _triageResult();
      final controller = _controller(
        accounts: _AccountsRepository(<AccountRecord>[account]),
        cache: _CachedMailRepository(message),
        sync: _SuccessfulSync(),
        // Would throw via noSuchMethod if the model were invoked.
        refreshTriage: _UnusedRefreshTriage(),
        analyses: _CachedAnalysesRepository(cached),
      );

      final result = await controller.refresh(account);

      expect(result, isA<DomainSuccess<LiveWorkspaceState>>());
      expect(
        (result as DomainSuccess<LiveWorkspaceState>).value.triage,
        same(cached),
      );
      expect(
        controller.diagnostics.any(
          (event) => event.stage == LiveDiagnosticStage.triageAnalysis,
        ),
        isFalse,
      );
    },
  );
}

LiveWorkspaceController _controller({
  SecureCredentialStore? credentials,
  ConnectAccountUseCase? connect,
  _AccountsRepository? accounts,
  MailCacheRepository? cache,
  SynchronizeMailboxUseCase? sync,
  RefreshTriageUseCase? refreshTriage,
  AnalysesRepository? analyses,
}) {
  final secureCredentials =
      credentials ?? SecureCredentialStore(InMemorySecretStore());
  final accountsRepository = accounts ?? _AccountsRepository();
  final cacheRepository = cache ?? _UnusedCacheRepository();
  final feedback = _UnusedFeedbackRepository();
  final configuration = AccountConfigurationService(
    credentials: secureCredentials,
    accountStore: InMemoryMailAccountConfigStore(),
    accounts: accountsRepository,
  );
  return LiveWorkspaceController(
    accounts: accountsRepository,
    accountConfiguration: configuration,
    connectAccount: connect ?? _FailingConnect(),
    synchronizeMailbox: sync ?? _UnusedSync(),
    cache: cacheRepository,
    analyses: analyses ?? _UnusedAnalysesRepository(),
    messageContent: MessageContentService(
      provider: _UnusedMailProvider(),
      cache: cacheRepository,
    ),
    refreshTriage: refreshTriage ?? _UnusedRefreshTriage(),
    analyzeThread: _UnusedAnalyzeThread(),
    prepareDraft: _UnusedPrepareDraft(),
    transformDraft: _UnusedTransformDraft(),
    drafts: _UnusedDraftsRepository(),
    triageFeedback: SaveTriageFeedbackService(repository: feedback),
    threadFeedback: SaveThreadAnalysisFeedbackService(repository: feedback),
    clock: () => DateTime.fromMicrosecondsSinceEpoch(1000, isUtc: true),
  );
}

LiveAccountInput _input() => const LiveAccountInput(
  displayName: 'Test Account',
  emailAddress: 'user@example.com',
  imapHost: 'imap.example.com',
  imapPort: 993,
  imapTlsMode: MailTlsMode.implicitTls,
  imapUsername: 'user@example.com',
  imapSecret: 'imap-secret',
  smtpHost: 'smtp.example.com',
  smtpPort: 587,
  smtpTlsMode: MailTlsMode.startTls,
  smtpUsername: 'user@example.com',
  smtpSecret: 'smtp-secret',
);

final class _AccountsRepository implements AccountsRepository {
  _AccountsRepository([this.records = const <AccountRecord>[]]);

  final List<AccountRecord> records;

  @override
  Future<DomainResult<List<AccountRecord>>> loadAccounts() async =>
      DomainSuccess<List<AccountRecord>>(records);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FailingConnect implements ConnectAccountUseCase {
  @override
  Future<DomainResult<AccountRecord>> call(MailAccountConfig config) async =>
      const DomainFailureResult<AccountRecord>(
        DomainFailure(
          category: FailureCategory.authentication,
          message: 'credentials were rejected',
          code: 'authentication_failed',
        ),
      );
}

final class _UnusedSync implements SynchronizeMailboxUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _SuccessfulSync implements SynchronizeMailboxUseCase {
  @override
  Future<DomainResult<MailSyncBatch>> call(AccountId accountId) async =>
      const DomainSuccess<MailSyncBatch>(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[],
          checkpoints: <FolderSyncCheckpoint>[],
        ),
      );
}

final class _FailingSync implements SynchronizeMailboxUseCase {
  @override
  Future<DomainResult<MailSyncBatch>> call(AccountId accountId) async =>
      const DomainFailureResult<MailSyncBatch>(
        DomainFailure(
          category: FailureCategory.offline,
          message: 'mail server unavailable',
          code: 'offline',
          retryable: true,
        ),
      );
}

final class _UnusedRefreshTriage implements RefreshTriageUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _SuccessfulRefreshTriage implements RefreshTriageUseCase {
  @override
  Future<DomainResult<TriageResult>> call(AccountId accountId) async =>
      DomainSuccess<TriageResult>(_triageResult());
}

TriageResult _triageResult() => TriageResult(
  schemaVersion: SchemaVersion.current(),
  items: const <TriageItem>[],
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    runtime: 'test',
    model: 'test-local-model',
    createdAt: DateTime.utc(2026, 6, 28),
  ),
);

final class _UnusedAnalyzeThread implements AnalyzeThreadUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedPrepareDraft implements PrepareDraftUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedTransformDraft implements TransformDraftUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedCacheRepository implements MailCacheRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedAnalysesRepository implements AnalysesRepository {
  // refresh() probes the cache for a fresh result before running the model;
  // report "nothing cached" so the analyzer still runs.
  @override
  Future<DomainResult<TriageResult>> loadLatestTriage(
    AccountId accountId,
  ) async => const DomainFailureResult<TriageResult>(
    DomainFailure(
      category: FailureCategory.storage,
      message: 'no cached triage',
      code: 'triage_not_cached',
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _CachedAnalysesRepository implements AnalysesRepository {
  _CachedAnalysesRepository(this.triage);

  final TriageResult triage;

  @override
  Future<DomainResult<TriageResult>> loadLatestTriage(
    AccountId accountId,
  ) async => DomainSuccess<TriageResult>(triage);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _CachedMailRepository implements MailCacheRepository {
  _CachedMailRepository(this.message);

  final MailMessageEnvelope? message;

  @override
  Future<DomainResult<List<MailMessageEnvelope>>> loadAccountMessages(
    AccountId accountId,
  ) async => DomainSuccess<List<MailMessageEnvelope>>(
    message == null
        ? const <MailMessageEnvelope>[]
        : <MailMessageEnvelope>[message!],
  );

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async => DomainSuccess<NormalizedMessageContent>(
    NormalizedMessageContent(
      messageId: messageId,
      normalizedPlainText: 'Body',
      sanitizedDisplayText: 'Body',
      attachments: const <AttachmentMetadata>[],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedDraftsRepository implements DraftsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedFeedbackRepository implements FeedbackRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedMailProvider implements MailProvider {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
