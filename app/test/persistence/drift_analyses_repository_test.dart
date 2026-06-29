import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';
import 'package:private_email_agent/persistence/persistence.dart';

void main() {
  const codec = MailLocatorCodec();
  const accountId = AccountId('acct_1');

  // A properly-encoded message id so the repository can derive the account.
  MessageId encodedMessageId(int uid) => codec.encodeMessageId(
    MailMessageLocator(
      accountId: accountId,
      encodedFolderPath: 'INBOX',
      uidValidity: 7,
      uid: uid,
    ),
  );

  late AppDatabase db;
  late DriftAnalysesRepository analyses;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    analyses = DriftAnalysesRepository(db);
  });
  tearDown(() => db.close());

  TriageResult result({List<MessageId>? included}) => TriageResult(
    schemaVersion: SchemaVersion.current(),
    provenance: AiProvenance(
      kind: AiProvenanceKind.localAi,
      createdAt: DateTime.utc(2026, 6, 28, 9),
      runtime: 'ollama',
      model: 'gpt-oss:20b',
      includedMessageIds: included ?? <MessageId>[encodedMessageId(1)],
    ),
    items: <TriageItem>[
      TriageItem(
        threadId: const ThreadId('t1'),
        title: 'Renewal',
        whyItMatters: 'matters',
        deadlineOrConsequence: const DeadlineOrConsequence(
          text: 'soon',
          kind: TemporalClaimKind.none,
        ),
        recommendedAction: 'act',
        evidence: <EvidenceRef>[EvidenceRef(messageId: encodedMessageId(1))],
        uncertainties: const <Uncertainty>[],
        confidence: ConfidenceLevel.high,
      ),
    ],
  );

  test('round-trips a triage result keyed by the derived account', () async {
    expect(
      await analyses.saveTriageResult(result()),
      isA<DomainSuccess<void>>(),
    );

    final loaded =
        (await analyses.loadLatestTriage(accountId)
                as DomainSuccess<TriageResult>)
            .value;
    expect(loaded.items.single.title, 'Renewal');
    expect(loaded.items.single.confidence, ConfidenceLevel.high);
    expect(loaded.provenance.model, 'gpt-oss:20b');
  });

  test('latest save overwrites the previous result for the account', () async {
    await analyses.saveTriageResult(result());
    await analyses.saveTriageResult(result()); // upsert, not duplicate
    final loaded =
        (await analyses.loadLatestTriage(accountId)
                as DomainSuccess<TriageResult>)
            .value;
    expect(loaded.items, hasLength(1));
  });

  test('fails to save when no account can be derived', () async {
    final res = await analyses.saveTriageResult(
      result(included: const <MessageId>[]),
    );
    expect(
      (res as DomainFailureResult<void>).failure.code,
      'triage_account_unknown',
    );
  });

  test('loadLatestTriage fails for an account with no result', () async {
    final res = await analyses.loadLatestTriage(const AccountId('nobody'));
    expect(
      (res as DomainFailureResult<TriageResult>).failure.code,
      'triage_not_cached',
    );
  });

  test('round-trips and overwrites latest thread analysis', () async {
    final original = _stubThreadAnalysis();
    expect(
      await analyses.saveThreadAnalysis(original),
      isA<DomainSuccess<void>>(),
    );
    expect(
      await analyses.saveThreadAnalysis(original),
      isA<DomainSuccess<void>>(),
    );

    final loaded =
        (await analyses.loadThreadAnalysis(const ThreadId('t1'))
                as DomainSuccess<ThreadAnalysisResult>)
            .value;
    expect(loaded.threadId, const ThreadId('t1'));
    expect(loaded.recommendedNextAction.text, 'next');
    expect(loaded.provenance.model, 'gpt-oss:20b');
    expect(await db.select(db.threadAnalyses).get(), hasLength(1));
  });

  test('missing thread analysis has a stable not-cached code', () async {
    final result = await analyses.loadThreadAnalysis(const ThreadId('missing'));
    expect(
      (result as DomainFailureResult<ThreadAnalysisResult>).failure.code,
      'thread_analysis_not_cached',
    );
  });
}

ThreadAnalysisResult _stubThreadAnalysis() => ThreadAnalysisResult(
  schemaVersion: SchemaVersion.current(),
  threadId: const ThreadId('t1'),
  currentState: 'state',
  decisions: const <EvidencedText>[],
  openQuestions: const <EvidencedText>[],
  commitments: const <EvidencedText>[],
  deadlines: const <EvidencedDeadline>[],
  risksOrContradictions: const <EvidencedText>[],
  recommendedNextAction: const EvidencedText(
    text: 'next',
    evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m'))],
  ),
  uncertainties: const <Uncertainty>[],
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: DateTime.utc(2026, 6, 28),
    runtime: 'ollama',
    model: 'gpt-oss:20b',
    includedMessageIds: const <MessageId>[MessageId('m')],
  ),
);
