import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/draft/draft.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import '../thread/thread_test_support.dart';

void main() {
  const me = EmailAddress(address: 'me@example.com');
  const sender = EmailAddress(address: 'sender@example.com');
  final now = DateTime.utc(2026, 6, 28, 12);

  ThreadFakeCache cache({bool includeBody = true}) => ThreadFakeCache(
    messages: <MailMessageEnvelope>[threadEnvelope(1)],
    bodies: includeBody
        ? const <String, String>{'message_1': 'Please confirm the date.'}
        : const <String, String>{},
  );

  PrepareDraftUseCaseImpl useCase(
    ThreadFakeCache cache,
    _DraftStubAnalyzer analyzer,
  ) => PrepareDraftUseCaseImpl(
    contextBuilder: DraftContextBuilder(
      threadContextBuilder: ThreadContextBuilder(cache: cache),
    ),
    analyzer: analyzer,
    clock: () => now,
    idFactory: (threadId, createdAt) => const DraftId('draft_1'),
  );

  test('prepares a bounded reply with disclosures and edit baseline', () async {
    final analyzer = _DraftStubAnalyzer(
      DomainSuccess<DraftResult>(_result(to: const <EmailAddress>[sender])),
    );

    final result = await useCase(
      cache(),
      analyzer,
    ).call(threadId: testThreadId, fromIdentity: me, userInstruction: ' warm ');
    final draft = (result as DomainSuccess<LocalDraft>).value;

    expect(analyzer.request!.userInstruction, 'warm');
    expect(draft.id, const DraftId('draft_1'));
    expect(draft.to.single, sender);
    expect(draft.cc, isEmpty);
    expect(draft.commitments.single.text, 'Confirm the requested date.');
    expect(draft.version, 1);
    expect(draft.initialGeneratedLength, draft.bodyText.length);
    expect(draft.bodyChanged, isFalse);
    expect(draft.recipientsChanged, isFalse);
    expect(draft.provenance.includedMessageIds, const <MessageId>[
      MessageId('message_1'),
    ]);
  });

  test('makes missing message content visible for confirmation', () async {
    final result = await useCase(
      cache(includeBody: false),
      _DraftStubAnalyzer(
        DomainSuccess<DraftResult>(_result(to: const <EmailAddress>[sender])),
      ),
    ).call(threadId: testThreadId, fromIdentity: me);
    final draft = (result as DomainSuccess<LocalDraft>).value;

    expect(
      draft.factsRequiringConfirmation.map((item) => item.text),
      contains(contains('was unavailable')),
    );
    expect(
      draft.factsRequiringConfirmation.last.evidence.single.messageId,
      const MessageId('message_1'),
    );
  });

  test('rejects model recipient expansion', () async {
    final result = await useCase(
      cache(),
      _DraftStubAnalyzer(
        DomainSuccess<DraftResult>(
          _result(
            to: const <EmailAddress>[sender],
            cc: const <EmailAddress>[
              EmailAddress(address: 'other@example.com'),
            ],
          ),
        ),
      ),
    ).call(threadId: testThreadId, fromIdentity: me);

    expect(
      (result as DomainFailureResult<LocalDraft>).failure.code,
      'draft_unsafe_recipients',
    );
  });

  test('rejects unsupported commitment evidence', () async {
    final result = await useCase(
      cache(),
      _DraftStubAnalyzer(
        DomainSuccess<DraftResult>(
          _result(
            to: const <EmailAddress>[sender],
            commitmentEvidence: const <EvidenceRef>[
              EvidenceRef(messageId: MessageId('outside_thread')),
            ],
          ),
        ),
      ),
    ).call(threadId: testThreadId, fromIdentity: me);

    expect(
      (result as DomainFailureResult<LocalDraft>).failure.code,
      'draft_invalid_evidence',
    );
  });
}

DraftResult _result({
  required List<EmailAddress> to,
  List<EmailAddress> cc = const <EmailAddress>[],
  List<EvidenceRef> commitmentEvidence = const <EvidenceRef>[
    EvidenceRef(messageId: MessageId('message_1')),
  ],
}) => DraftResult(
  schemaVersion: SchemaVersion.current(),
  threadId: testThreadId,
  fromIdentity: const EmailAddress(address: 'me@example.com'),
  to: to,
  cc: cc,
  subject: 'Re: Subject 1',
  bodyText: 'Thanks. I confirm the requested date.',
  questionsAddressed: const <EvidencedText>[
    EvidencedText(
      text: 'The requested date.',
      evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('message_1'))],
    ),
  ],
  commitments: <EvidencedText>[
    EvidencedText(
      text: 'Confirm the requested date.',
      evidence: commitmentEvidence,
    ),
  ],
  factsRequiringConfirmation: const <EvidencedText>[],
  evidence: const <EvidenceRef>[EvidenceRef(messageId: MessageId('message_1'))],
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: DateTime.utc(2026, 6, 28, 11),
    runtime: 'ollama',
    model: 'gpt-oss:20b',
  ),
);

final class _DraftStubAnalyzer implements AiAnalyzer {
  _DraftStubAnalyzer(this.result);

  final DomainResult<DraftResult> result;
  DraftRequest? request;

  @override
  Future<DomainResult<DraftResult>> prepareDraft(DraftRequest request) async {
    this.request = request;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}
