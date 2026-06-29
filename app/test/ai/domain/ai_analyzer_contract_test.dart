import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

void main() {
  test('AiAnalyzer contract compiles against a fake analyzer', () async {
    final analyzer = _FakeAiAnalyzer();
    final thread = _threadContext();

    final triage = await analyzer.triage(
      TriageRequest(
        schemaVersion: SchemaVersion.current(),
        threads: <AiThreadContext>[thread],
      ),
    );
    expect((triage as DomainSuccess<TriageResult>).value.items, hasLength(1));

    final analysis = await analyzer.analyzeThread(
      ThreadAnalysisRequest(
        schemaVersion: SchemaVersion.current(),
        thread: thread,
      ),
    );
    expect(
      (analysis as DomainSuccess<ThreadAnalysisResult>).value.currentState,
      contains('waiting'),
    );

    final draft = await analyzer.prepareDraft(
      DraftRequest(
        schemaVersion: SchemaVersion.current(),
        thread: thread,
        fromIdentity: const EmailAddress(address: 'user@example.com'),
      ),
    );
    expect(
      (draft as DomainSuccess<DraftResult>).value.bodyText,
      contains('Thanks'),
    );
  });

  test('unknown schema major versions fail safely', () {
    final result = TriageResult.fromJson(
      json: <String, Object?>{'schema_version': '2.0', 'items': <Object?>[]},
      provenance: _provenance(),
    );

    expect(result, isA<DomainFailureResult<TriageResult>>());
    final failure = (result as DomainFailureResult<TriageResult>).failure;
    expect(failure.category, FailureCategory.aiSchema);
    expect(failure.retryable, isFalse);
  });

  test('triage JSON supports canonical PRD fields', () {
    final result = TriageResult.fromJson(
      json: <String, Object?>{
        'schema_version': '1.0',
        'items': <Object?>[
          <String, Object?>{
            'thread_id': 'thread_123',
            'title': 'Approve revised delivery date',
            'why_it_matters': 'The supplier needs a decision.',
            'deadline_or_consequence': <String, Object?>{
              'text': 'Reply by 27 June or the slot may be released.',
              'kind': 'explicit',
              'date_time': '2026-06-27T17:00:00+04:00',
            },
            'recommended_action': 'Accept the four-day delay.',
            'evidence_message_ids': <Object?>['message_10', 'message_12'],
            'uncertainties': <Object?>[],
            'confidence': 'high',
          },
        ],
      },
      provenance: _provenance(),
    );

    final item = (result as DomainSuccess<TriageResult>).value.items.single;
    expect(item.threadId, const ThreadId('thread_123'));
    expect(item.evidence, hasLength(2));
    expect(item.confidence, ConfidenceLevel.high);
    expect(item.deadlineOrConsequence.kind, TemporalClaimKind.explicit);
  });
}

final class _FakeAiAnalyzer implements AiAnalyzer {
  @override
  Future<DomainResult<ThreadAnalysisResult>> analyzeThread(
    ThreadAnalysisRequest request,
  ) async {
    return DomainSuccess<ThreadAnalysisResult>(
      ThreadAnalysisResult(
        schemaVersion: SchemaVersion.current(),
        threadId: request.thread.threadId,
        currentState: 'The supplier is waiting for approval.',
        decisions: const <EvidencedText>[],
        openQuestions: const <EvidencedText>[],
        commitments: const <EvidencedText>[],
        deadlines: const <EvidencedDeadline>[],
        risksOrContradictions: const <EvidencedText>[],
        recommendedNextAction: const EvidencedText(
          text: 'Approve the revised date.',
          evidence: <EvidenceRef>[
            EvidenceRef(messageId: MessageId('message_10')),
          ],
        ),
        uncertainties: const <Uncertainty>[],
        provenance: _provenance(),
      ),
    );
  }

  @override
  Future<DomainResult<DraftResult>> prepareDraft(DraftRequest request) async {
    return DomainSuccess<DraftResult>(
      DraftResult(
        schemaVersion: SchemaVersion.current(),
        threadId: request.thread.threadId,
        fromIdentity: request.fromIdentity,
        to: const <EmailAddress>[EmailAddress(address: 'sender@example.com')],
        cc: const <EmailAddress>[],
        subject: 'Re: Revised delivery date',
        bodyText: 'Thanks. I approve the revised date.',
        questionsAddressed: const <EvidencedText>[],
        commitments: const <EvidencedText>[],
        factsRequiringConfirmation: const <EvidencedText>[],
        evidence: const <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_10')),
        ],
        provenance: _provenance(),
      ),
    );
  }

  @override
  Future<DomainResult<DraftResult>> transformDraft(
    DraftTransformRequest request,
  ) async => DomainSuccess<DraftResult>(
    DraftResult(
      schemaVersion: request.schemaVersion,
      threadId: request.thread.threadId,
      fromIdentity: request.fromIdentity,
      to: request.to,
      cc: request.cc,
      subject: request.subject,
      bodyText: request.bodyText,
      questionsAddressed: request.questionsAddressed,
      commitments: request.commitments,
      factsRequiringConfirmation: request.factsRequiringConfirmation,
      evidence: request.evidence,
      provenance: _provenance(),
    ),
  );

  @override
  Future<DomainResult<TriageResult>> triage(TriageRequest request) async {
    return DomainSuccess<TriageResult>(
      TriageResult(
        schemaVersion: SchemaVersion.current(),
        items: <TriageItem>[
          TriageItem(
            threadId: request.threads.single.threadId,
            title: 'Approve revised delivery date',
            whyItMatters: 'The supplier needs a decision.',
            deadlineOrConsequence: DeadlineOrConsequence(
              text: 'Reply by 27 June.',
              kind: TemporalClaimKind.explicit,
              dateTime: DateTime.parse('2026-06-27T17:00:00+04:00'),
            ),
            recommendedAction: 'Accept the four-day delay.',
            evidence: const <EvidenceRef>[
              EvidenceRef(messageId: MessageId('message_10')),
            ],
            uncertainties: const <Uncertainty>[],
            confidence: ConfidenceLevel.high,
          ),
        ],
        provenance: _provenance(),
      ),
    );
  }
}

AiThreadContext _threadContext() {
  return AiThreadContext(
    threadId: const ThreadId('thread_123'),
    messages: <AiThreadMessage>[
      AiThreadMessage(
        id: const MessageId('message_10'),
        subject: 'Revised delivery date',
        from: const EmailAddress(address: 'sender@example.com'),
        sentAt: DateTime.utc(2026, 6, 26, 8),
        normalizedPlainText: 'Can you approve the revised date?',
      ),
    ],
  );
}

AiProvenance _provenance() {
  return AiProvenance(
    kind: AiProvenanceKind.localAi,
    runtime: 'ollama',
    model: 'fixture-model',
    createdAt: DateTime.utc(2026, 6, 26, 9),
    includedMessageIds: const <MessageId>[MessageId('message_10')],
  );
}
