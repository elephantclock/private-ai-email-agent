import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

void main() {
  const codec = ThreadAnalysisCodec();

  ThreadAnalysisResult fixture() => ThreadAnalysisResult(
    schemaVersion: SchemaVersion.current(),
    threadId: const ThreadId('thread_1'),
    currentState: 'Waiting for approval.',
    decisions: const <EvidencedText>[
      EvidencedText(
        text: 'Scope is unchanged.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m1'))],
      ),
    ],
    openQuestions: const <EvidencedText>[
      EvidencedText(
        text: 'Is the revised date approved?',
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m2'))],
      ),
    ],
    commitments: const <EvidencedText>[
      EvidencedText(
        text: 'Supplier will reserve the slot.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m2'))],
      ),
    ],
    deadlines: const <EvidencedDeadline>[
      EvidencedDeadline(
        text: 'Approval by Friday.',
        kind: TemporalClaimKind.explicit,
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m2'))],
      ),
      EvidencedDeadline(
        text: 'A response is likely needed before scheduling.',
        kind: TemporalClaimKind.inferred,
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m1'))],
      ),
    ],
    risksOrContradictions: const <EvidencedText>[
      EvidencedText(
        text: 'Two messages give different dates.',
        evidence: <EvidenceRef>[
          EvidenceRef(messageId: MessageId('m1')),
          EvidenceRef(messageId: MessageId('m2')),
        ],
      ),
    ],
    recommendedNextAction: const EvidencedText(
      text: 'Reply with approval or corrections.',
      evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m2'))],
    ),
    uncertainties: const <Uncertainty>[
      Uncertainty(
        text: 'Budget owner is unclear.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('m1'))],
      ),
    ],
    provenance: AiProvenance(
      kind: AiProvenanceKind.localAi,
      createdAt: DateTime.utc(2026, 6, 28, 10),
      runtime: 'ollama',
      model: 'gpt-oss:20b',
      includedMessageIds: const <MessageId>[MessageId('m1'), MessageId('m2')],
    ),
  );

  test('fully populated result round-trips', () {
    final decoded =
        (codec.fromJson(codec.toJson(fixture()))
                as DomainSuccess<ThreadAnalysisResult>)
            .value;

    expect(decoded.threadId, const ThreadId('thread_1'));
    expect(decoded.decisions.single.text, 'Scope is unchanged.');
    expect(
      decoded.openQuestions.single.evidence.single.messageId,
      const MessageId('m2'),
    );
    expect(decoded.commitments.single.text, 'Supplier will reserve the slot.');
    expect(
      decoded.deadlines.map((deadline) => deadline.kind),
      <TemporalClaimKind>[
        TemporalClaimKind.explicit,
        TemporalClaimKind.inferred,
      ],
    );
    expect(decoded.risksOrContradictions.single.evidence, hasLength(2));
    expect(decoded.uncertainties.single.text, 'Budget owner is unclear.');
    expect(decoded.provenance.model, 'gpt-oss:20b');
    expect(decoded.provenance.includedMessageIds, const <MessageId>[
      MessageId('m1'),
      MessageId('m2'),
    ]);
  });

  test('rejects unsupported schema version', () {
    final json = codec.toJson(fixture())..['schema_version'] = '2.0';
    expect(
      codec.fromJson(json),
      isA<DomainFailureResult<ThreadAnalysisResult>>(),
    );
  });
}
