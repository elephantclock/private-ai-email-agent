import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

void main() {
  test('repository contracts compile against fake storage', () async {
    final accounts = _FakeAccountsRepository();
    final drafts = _FakeDraftsRepository();
    final account = AccountRecord(
      id: const AccountId('account_1'),
      displayName: 'Test User',
      emailAddress: const EmailAddress(address: 'user@example.com'),
      createdAt: DateTime.utc(2026, 6, 26),
    );

    expect(
      (await accounts.saveAccount(account)) as DomainSuccess<AccountRecord>,
      isA<DomainSuccess<AccountRecord>>(),
    );
    expect(
      ((await accounts.loadAccounts()) as DomainSuccess<List<AccountRecord>>)
          .value,
      hasLength(1),
    );

    final draft = _localDraft();
    expect(
      ((await drafts.saveDraft(draft)) as DomainSuccess<LocalDraft>).value.id,
      const DraftId('draft_1'),
    );
  });

  test('use-case boundaries compile against fake implementations', () async {
    final connect = _FakeConnectAccountUseCase();
    final sync = _FakeSynchronizeMailboxUseCase();
    final triage = _FakeRefreshTriageUseCase();
    final analyze = _FakeAnalyzeThreadUseCase();
    final prepareDraft = _FakePrepareDraftUseCase();
    final remove = _FakeRemoveAccountUseCase();

    final connected = await connect(_accountConfig());
    expect((connected as DomainSuccess<AccountRecord>).value.id, _accountId);

    final synced = await sync(_accountId);
    expect((synced as DomainSuccess<MailSyncBatch>).value.messages, isEmpty);

    final refreshed = await triage(_accountId);
    expect((refreshed as DomainSuccess<TriageResult>).value.items, isEmpty);

    final analysis = await analyze(_threadId);
    expect(
      (analysis as DomainSuccess<ThreadAnalysisState>).value.analysis.threadId,
      _threadId,
    );

    final draft = await prepareDraft(
      threadId: _threadId,
      fromIdentity: const EmailAddress(address: 'user@example.com'),
    );
    expect(
      (draft as DomainSuccess<LocalDraft>).value.id,
      const DraftId('draft_1'),
    );

    expect(
      await remove(_accountId),
      isA<DomainSuccess<AccountRemovalReport>>(),
    );
  });
}

const _accountId = AccountId('account_1');
const _threadId = ThreadId('thread_1');

MailAccountConfig _accountConfig() {
  return const MailAccountConfig(
    displayName: 'Test User',
    emailAddress: EmailAddress(address: 'user@example.com'),
    imap: MailEndpointConfig(
      host: 'imap.example.com',
      port: 993,
      tlsMode: MailTlsMode.implicitTls,
      username: 'user@example.com',
      credentialRef: CredentialRef('imap_secret'),
    ),
    smtp: MailEndpointConfig(
      host: 'smtp.example.com',
      port: 587,
      tlsMode: MailTlsMode.startTls,
      username: 'user@example.com',
      credentialRef: CredentialRef('smtp_secret'),
    ),
  );
}

AiProvenance _provenance() {
  return AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: DateTime.utc(2026, 6, 26),
    runtime: 'ollama',
    model: 'fixture-model',
  );
}

LocalDraft _localDraft() {
  return LocalDraft(
    id: const DraftId('draft_1'),
    threadId: _threadId,
    fromIdentity: const EmailAddress(address: 'user@example.com'),
    to: const <EmailAddress>[EmailAddress(address: 'sender@example.com')],
    cc: const <EmailAddress>[],
    subject: 'Re: Follow up',
    bodyText: 'Thanks for the update.',
    questionsAddressed: const <EvidencedText>[],
    commitments: const <EvidencedText>[],
    factsRequiringConfirmation: const <EvidencedText>[],
    evidence: const <EvidenceRef>[
      EvidenceRef(messageId: MessageId('message_1')),
    ],
    version: 1,
    baseline: DraftBaseline(
      generatedAt: DateTime.utc(2026, 6, 26),
      to: const <EmailAddress>[EmailAddress(address: 'sender@example.com')],
      cc: const <EmailAddress>[],
      subject: 'Re: Follow up',
      bodyText: 'Thanks for the update.',
      commitmentTexts: const <String>[],
    ),
    updatedAt: DateTime.utc(2026, 6, 26),
    provenance: _provenance(),
  );
}

ThreadAnalysisResult _threadAnalysis() {
  return ThreadAnalysisResult(
    schemaVersion: SchemaVersion.current(),
    threadId: _threadId,
    currentState: 'No action is currently required.',
    decisions: const <EvidencedText>[],
    openQuestions: const <EvidencedText>[],
    commitments: const <EvidencedText>[],
    deadlines: const <EvidencedDeadline>[],
    risksOrContradictions: const <EvidencedText>[],
    recommendedNextAction: const EvidencedText(
      text: 'No reply needed.',
      evidence: <EvidenceRef>[],
    ),
    uncertainties: const <Uncertainty>[],
    provenance: _provenance(),
  );
}

final class _FakeAccountsRepository implements AccountsRepository {
  final _accounts = <AccountRecord>[];

  @override
  Future<DomainResult<List<AccountRecord>>> loadAccounts() async {
    return DomainSuccess<List<AccountRecord>>(_accounts);
  }

  @override
  Future<DomainResult<void>> removeAccount(AccountId accountId) async {
    _accounts.removeWhere((account) => account.id == accountId);
    return const DomainSuccess<void>(null);
  }

  @override
  Future<DomainResult<AccountRecord>> saveAccount(AccountRecord account) async {
    _accounts.add(account);
    return DomainSuccess<AccountRecord>(account);
  }
}

final class _FakeDraftsRepository implements DraftsRepository {
  final _drafts = <LocalDraft>[];

  @override
  Future<DomainResult<void>> deleteDraft(DraftId draftId) async {
    _drafts.removeWhere((draft) => draft.id == draftId);
    return const DomainSuccess<void>(null);
  }

  @override
  Future<DomainResult<List<LocalDraft>>> loadDraftsForThread(
    ThreadId threadId,
  ) async {
    return DomainSuccess<List<LocalDraft>>(
      _drafts.where((draft) => draft.threadId == threadId).toList(),
    );
  }

  @override
  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft) async {
    _drafts.add(draft);
    return DomainSuccess<LocalDraft>(draft);
  }
}

final class _FakeConnectAccountUseCase implements ConnectAccountUseCase {
  @override
  Future<DomainResult<AccountRecord>> call(MailAccountConfig config) async {
    return DomainSuccess<AccountRecord>(
      AccountRecord(
        id: _accountId,
        displayName: config.displayName,
        emailAddress: config.emailAddress,
        createdAt: DateTime.utc(2026, 6, 26),
      ),
    );
  }
}

final class _FakeSynchronizeMailboxUseCase
    implements SynchronizeMailboxUseCase {
  @override
  Future<DomainResult<MailSyncBatch>> call(AccountId accountId) async {
    return const DomainSuccess<MailSyncBatch>(
      MailSyncBatch(
        messages: <MailMessageEnvelope>[],
        checkpoints: <FolderSyncCheckpoint>[],
      ),
    );
  }
}

final class _FakeRefreshTriageUseCase implements RefreshTriageUseCase {
  @override
  Future<DomainResult<TriageResult>> call(AccountId accountId) async {
    return DomainSuccess<TriageResult>(
      TriageResult(
        schemaVersion: SchemaVersion.current(),
        items: const <TriageItem>[],
        provenance: _provenance(),
      ),
    );
  }
}

final class _FakeAnalyzeThreadUseCase implements AnalyzeThreadUseCase {
  @override
  Future<DomainResult<ThreadAnalysisState>> call(ThreadId threadId) async {
    return DomainSuccess<ThreadAnalysisState>(
      ThreadAnalysisState(
        analysis: _threadAnalysis(),
        freshness: AnalysisFreshness.fresh,
        wasContextTruncated: false,
        missingBodyMessageIds: const <MessageId>[],
      ),
    );
  }
}

final class _FakePrepareDraftUseCase implements PrepareDraftUseCase {
  @override
  Future<DomainResult<LocalDraft>> call({
    required ThreadId threadId,
    required EmailAddress fromIdentity,
    String? userInstruction,
  }) async {
    return DomainSuccess<LocalDraft>(_localDraft());
  }
}

final class _FakeRemoveAccountUseCase implements RemoveAccountUseCase {
  @override
  Future<DomainResult<AccountRemovalReport>> call(AccountId accountId) async {
    return DomainSuccess<AccountRemovalReport>(
      AccountRemovalReport(
        accountId: accountId,
        removed: AccountDataKind.values.toSet(),
        remaining: const <AccountDataKind>{},
      ),
    );
  }
}
