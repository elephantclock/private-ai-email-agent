import 'dart:developer' as developer;

import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/sync/sync.dart';
import 'package:private_email_agent/thread/thread.dart';
import 'package:private_email_agent/triage/triage.dart';

final class LiveAccountInput {
  const LiveAccountInput({
    required this.displayName,
    required this.emailAddress,
    required this.imapHost,
    required this.imapPort,
    required this.imapTlsMode,
    required this.imapUsername,
    required this.imapSecret,
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpTlsMode,
    required this.smtpUsername,
    required this.smtpSecret,
  });

  final String displayName;
  final String emailAddress;
  final String imapHost;
  final int imapPort;
  final MailTlsMode imapTlsMode;
  final String imapUsername;
  final String imapSecret;
  final String smtpHost;
  final int smtpPort;
  final MailTlsMode smtpTlsMode;
  final String smtpUsername;
  final String smtpSecret;
}

final class LiveWorkspaceState {
  const LiveWorkspaceState({
    required this.account,
    required this.triage,
    required this.syncedMessageCount,
    required this.cachedBodyCount,
    required this.partialSyncFailures,
  });

  final AccountRecord account;
  final TriageResult triage;
  final int syncedMessageCount;
  final int cachedBodyCount;
  final List<DomainFailure> partialSyncFailures;
}

final class LiveEvidenceMessage {
  const LiveEvidenceMessage({required this.envelope, required this.content});

  final MailMessageEnvelope envelope;
  final NormalizedMessageContent content;
}

enum LiveDiagnosticStage {
  accountLoad,
  credentialStore,
  accountValidation,
  mailSync,
  cachedMessageLoad,
  bodyCache,
  triageAnalysis,
  cachedTriageFallback,
}

final class LiveDiagnosticEvent {
  const LiveDiagnosticEvent({
    required this.stage,
    required this.succeeded,
    required this.elapsedMilliseconds,
    required this.recordedAt,
    this.failureCategory,
    this.failureCode,
    this.retryable = false,
    this.itemCount,
  });

  final LiveDiagnosticStage stage;
  final bool succeeded;
  final int elapsedMilliseconds;
  final DateTime recordedAt;
  final FailureCategory? failureCategory;
  final String? failureCode;
  final bool retryable;
  final int? itemCount;

  String get technicalSummary {
    final outcome = succeeded ? 'passed' : 'failed';
    final failure = failureCategory == null
        ? ''
        : ' · ${failureCategory!.name}/${failureCode ?? 'no_code'}'
              '${retryable ? ' · retryable' : ''}';
    final count = itemCount == null ? '' : ' · count=$itemCount';
    return '${stage.name}: $outcome · ${elapsedMilliseconds}ms$failure$count';
  }
}

/// Orchestrates the real mailbox path while keeping platform/network details
/// behind existing application contracts.
final class LiveWorkspaceController {
  LiveWorkspaceController({
    required AccountsRepository accounts,
    required AccountConfigurationService accountConfiguration,
    required ConnectAccountUseCase connectAccount,
    required SynchronizeMailboxUseCase synchronizeMailbox,
    required MailCacheRepository cache,
    required AnalysesRepository analyses,
    required MessageContentService messageContent,
    required RefreshTriageUseCase refreshTriage,
    required AnalyzeThreadUseCase analyzeThread,
    required PrepareDraftUseCase prepareDraft,
    required TransformDraftUseCase transformDraft,
    required DraftsRepository drafts,
    required SaveTriageFeedbackService triageFeedback,
    required SaveThreadAnalysisFeedbackService threadFeedback,
    DateTime Function()? clock,
    this.maxBodiesPerRefresh = 50,
  }) : _accounts = accounts,
       _accountConfiguration = accountConfiguration,
       _connectAccount = connectAccount,
       _synchronizeMailbox = synchronizeMailbox,
       _cache = cache,
       _analyses = analyses,
       _messageContent = messageContent,
       _refreshTriage = refreshTriage,
       _analyzeThread = analyzeThread,
       _prepareDraft = prepareDraft,
       _transformDraft = transformDraft,
       _drafts = drafts,
       _triageFeedback = triageFeedback,
       _threadFeedback = threadFeedback,
       _clock = clock ?? DateTime.now;

  final AccountsRepository _accounts;
  final AccountConfigurationService _accountConfiguration;
  final ConnectAccountUseCase _connectAccount;
  final SynchronizeMailboxUseCase _synchronizeMailbox;
  final MailCacheRepository _cache;
  final AnalysesRepository _analyses;
  final MessageContentService _messageContent;
  final RefreshTriageUseCase _refreshTriage;
  final AnalyzeThreadUseCase _analyzeThread;
  final PrepareDraftUseCase _prepareDraft;
  final TransformDraftUseCase _transformDraft;
  final DraftsRepository _drafts;
  final SaveTriageFeedbackService _triageFeedback;
  final SaveThreadAnalysisFeedbackService _threadFeedback;
  final DateTime Function() _clock;
  final int maxBodiesPerRefresh;
  final List<LiveDiagnosticEvent> _diagnostics = <LiveDiagnosticEvent>[];

  List<LiveDiagnosticEvent> get diagnostics => List.unmodifiable(_diagnostics);

  final Map<MessageId, MailMessageEnvelope> _envelopes =
      <MessageId, MailMessageEnvelope>{};

  Future<DomainResult<AccountRecord?>> loadAccount() async {
    final result = await _recordStage(
      LiveDiagnosticStage.accountLoad,
      _accounts.loadAccounts,
    );
    if (result is DomainFailureResult<List<AccountRecord>>) {
      return DomainFailureResult<AccountRecord?>(result.failure);
    }
    final accounts = (result as DomainSuccess<List<AccountRecord>>).value;
    return DomainSuccess<AccountRecord?>(accounts.firstOrNull);
  }

  Future<DomainResult<AccountRecord>> connect(LiveAccountInput input) async {
    final now = _clock().toUtc().microsecondsSinceEpoch;
    final config = MailAccountConfig(
      displayName: input.displayName.trim(),
      emailAddress: EmailAddress(address: input.emailAddress.trim()),
      imap: MailEndpointConfig(
        host: input.imapHost.trim(),
        port: input.imapPort,
        tlsMode: input.imapTlsMode,
        username: input.imapUsername.trim(),
        credentialRef: CredentialRef('live-imap-$now'),
      ),
      smtp: MailEndpointConfig(
        host: input.smtpHost.trim(),
        port: input.smtpPort,
        tlsMode: input.smtpTlsMode,
        username: input.smtpUsername.trim(),
        credentialRef: CredentialRef('live-smtp-$now'),
      ),
    );
    final stored = await _recordStage(
      LiveDiagnosticStage.credentialStore,
      () => _accountConfiguration.storeCredentials(
        config: config,
        imapSecret: input.imapSecret,
        smtpSecret: input.smtpSecret,
      ),
    );
    if (stored is DomainFailureResult<void>) {
      return DomainFailureResult<AccountRecord>(stored.failure);
    }
    final connected = await _recordStage(
      LiveDiagnosticStage.accountValidation,
      () => _connectAccount(config),
    );
    if (connected is DomainFailureResult<AccountRecord>) {
      await _accountConfiguration.discardCredentials(config);
    }
    return connected;
  }

  /// Loads the last persisted triage plus cached envelopes WITHOUT syncing the
  /// mailbox or running the local model, so the workspace can open instantly.
  ///
  /// Returns a success holding `null` when nothing is cached yet (the caller
  /// should fall back to a full [refresh] in that case).
  Future<DomainResult<LiveWorkspaceState?>> loadCachedWorkspace(
    AccountRecord account,
  ) async {
    final messagesResult = await _cache.loadAccountMessages(account.id);
    if (messagesResult is DomainFailureResult<List<MailMessageEnvelope>>) {
      return DomainFailureResult<LiveWorkspaceState?>(messagesResult.failure);
    }
    final messages =
        (messagesResult as DomainSuccess<List<MailMessageEnvelope>>).value;
    _envelopes
      ..clear()
      ..addEntries(messages.map((message) => MapEntry(message.id, message)));
    final cached = await _analyses.loadLatestTriage(account.id);
    if (cached is! DomainSuccess<TriageResult>) {
      return const DomainSuccess<LiveWorkspaceState?>(null);
    }
    return DomainSuccess<LiveWorkspaceState?>(
      LiveWorkspaceState(
        account: account,
        triage: cached.value,
        syncedMessageCount: messages.length,
        // Not recomputed here to keep the instant open cheap; the background
        // refresh fills in the real cached-body count within seconds.
        cachedBodyCount: 0,
        partialSyncFailures: const <DomainFailure>[],
      ),
    );
  }

  Future<DomainResult<LiveWorkspaceState>> refresh(
    AccountRecord account,
  ) async {
    final sync = await _recordStage(
      LiveDiagnosticStage.mailSync,
      () => _synchronizeMailbox(account.id),
    );
    final syncFailure = sync is DomainFailureResult<MailSyncBatch>
        ? sync.failure
        : null;
    final batch = sync is DomainSuccess<MailSyncBatch>
        ? sync.value
        : const MailSyncBatch(
            messages: <MailMessageEnvelope>[],
            checkpoints: <FolderSyncCheckpoint>[],
          );
    final messagesResult = await _recordStage(
      LiveDiagnosticStage.cachedMessageLoad,
      () => _cache.loadAccountMessages(account.id),
    );
    if (messagesResult is DomainFailureResult<List<MailMessageEnvelope>>) {
      return DomainFailureResult<LiveWorkspaceState>(messagesResult.failure);
    }
    final messages =
        (messagesResult as DomainSuccess<List<MailMessageEnvelope>>).value;
    _envelopes
      ..clear()
      ..addEntries(messages.map((message) => MapEntry(message.id, message)));
    final newest = messages.toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    var cachedBodies = 0;
    final bodyStopwatch = Stopwatch()..start();
    for (final message in newest.take(maxBodiesPerRefresh)) {
      final content = await _messageContent(
        message.id,
        allowNetwork: syncFailure == null,
      );
      if (content is DomainSuccess<NormalizedMessageContent>) cachedBodies++;
    }
    bodyStopwatch.stop();
    _appendDiagnostic(
      LiveDiagnosticEvent(
        stage: LiveDiagnosticStage.bodyCache,
        succeeded: true,
        elapsedMilliseconds: bodyStopwatch.elapsedMilliseconds,
        recordedAt: _clock().toUtc(),
        itemCount: cachedBodies,
      ),
    );
    DomainResult<TriageResult> triage;
    DomainFailure? analysisFailure;
    if (syncFailure == null) {
      // Freshness skip: reuse the cached triage when no message has arrived
      // since it was produced, so ordinary launches don't re-run the local LLM.
      final cached = await _analyses.loadLatestTriage(account.id);
      final newestReceivedAt = newest.isEmpty ? null : newest.first.receivedAt;
      final canReuseCached =
          cached is DomainSuccess<TriageResult> &&
          newestReceivedAt != null &&
          !cached.value.provenance.createdAt.toUtc().isBefore(
            newestReceivedAt.toUtc(),
          );
      if (canReuseCached) {
        triage = cached;
      } else {
        triage = await _recordStage(
          LiveDiagnosticStage.triageAnalysis,
          () => _refreshTriage(account.id),
        );
        if (triage is DomainFailureResult<TriageResult>) {
          analysisFailure = triage.failure;
          triage = await _recordStage(
            LiveDiagnosticStage.cachedTriageFallback,
            () => _analyses.loadLatestTriage(account.id),
          );
        }
      }
    } else {
      triage = await _recordStage(
        LiveDiagnosticStage.cachedTriageFallback,
        () => _analyses.loadLatestTriage(account.id),
      );
    }
    if (triage is DomainFailureResult<TriageResult>) {
      return DomainFailureResult<LiveWorkspaceState>(
        syncFailure ?? analysisFailure ?? triage.failure,
      );
    }
    final partialFailures = <DomainFailure>[
      ...batch.partialFailures,
      ?syncFailure,
      ?analysisFailure,
    ];
    return DomainSuccess<LiveWorkspaceState>(
      LiveWorkspaceState(
        account: account,
        triage: (triage as DomainSuccess<TriageResult>).value,
        syncedMessageCount: messages.length,
        cachedBodyCount: cachedBodies,
        partialSyncFailures: partialFailures,
      ),
    );
  }

  Future<DomainResult<ThreadAnalysisState>> analyze(ThreadId threadId) async {
    final prepared = await _cacheThreadBodies(threadId);
    if (prepared is DomainFailureResult<void>) {
      return DomainFailureResult<ThreadAnalysisState>(prepared.failure);
    }
    return _analyzeThread(threadId);
  }

  Future<DomainResult<LocalDraft>> prepare({
    required ThreadId threadId,
    required EmailAddress fromIdentity,
  }) async {
    final prepared = await _cacheThreadBodies(threadId);
    if (prepared is DomainFailureResult<void>) {
      return DomainFailureResult<LocalDraft>(prepared.failure);
    }
    return _prepareDraft(threadId: threadId, fromIdentity: fromIdentity);
  }

  Future<DomainResult<LiveEvidenceMessage>> loadEvidence(MessageId id) async {
    final envelope = _envelopes[id];
    if (envelope == null) {
      return const DomainFailureResult<LiveEvidenceMessage>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'supporting message is not in the local cache',
          code: 'evidence_envelope_missing',
        ),
      );
    }
    final content = await _messageContent(id);
    if (content is DomainFailureResult<NormalizedMessageContent>) {
      return DomainFailureResult<LiveEvidenceMessage>(content.failure);
    }
    return DomainSuccess<LiveEvidenceMessage>(
      LiveEvidenceMessage(
        envelope: envelope,
        content: (content as DomainSuccess<NormalizedMessageContent>).value,
      ),
    );
  }

  Future<DomainResult<void>> saveTriageFeedback(
    TriageResult analysis,
    FeedbackKind kind,
    TriageItem? item,
  ) => _triageFeedback.call(analysis: analysis, kind: kind, item: item);

  Future<DomainResult<void>> saveThreadFeedback(
    ThreadAnalysisResult analysis,
    FeedbackKind kind,
  ) => _threadFeedback.call(analysis: analysis, kind: kind);

  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft) =>
      _drafts.saveDraft(draft);

  Future<DomainResult<void>> deleteDraft(DraftId id) => _drafts.deleteDraft(id);

  Future<DomainResult<LocalDraft>> transformDraft(
    LocalDraft draft,
    DraftTransformation transformation,
  ) => _transformDraft(draft: draft, transformation: transformation);

  Future<DomainResult<void>> _cacheThreadBodies(ThreadId threadId) async {
    final thread = await _cache.loadThread(threadId);
    if (thread is DomainFailureResult<CachedThread>) {
      return DomainFailureResult<void>(thread.failure);
    }
    for (final message
        in (thread as DomainSuccess<CachedThread>).value.messages) {
      _envelopes[message.id] = message;
      final content = await _messageContent(message.id);
      if (content is DomainFailureResult<NormalizedMessageContent>) {
        return DomainFailureResult<void>(content.failure);
      }
    }
    return const DomainSuccess<void>(null);
  }

  Future<DomainResult<T>> _recordStage<T>(
    LiveDiagnosticStage stage,
    Future<DomainResult<T>> Function() operation,
  ) async {
    final stopwatch = Stopwatch()..start();
    final result = await operation();
    stopwatch.stop();
    final failure = result is DomainFailureResult<T> ? result.failure : null;
    _appendDiagnostic(
      LiveDiagnosticEvent(
        stage: stage,
        succeeded: failure == null,
        elapsedMilliseconds: stopwatch.elapsedMilliseconds,
        recordedAt: _clock().toUtc(),
        failureCategory: failure?.category,
        failureCode: failure?.code,
        retryable: failure?.retryable ?? false,
      ),
    );
    return result;
  }

  void _appendDiagnostic(LiveDiagnosticEvent event) {
    _diagnostics.add(event);
    if (_diagnostics.length > 100) _diagnostics.removeAt(0);
    developer.log(
      event.technicalSummary,
      name: 'private_email_agent.workspace',
    );
  }
}
