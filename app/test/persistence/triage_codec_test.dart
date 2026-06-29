import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

/// Locks the hand-written `toJson` half of the triage payload against the
/// `fromJson` half in `ai_models.dart`. Uses a fully-populated fixture so a
/// key-name drift in any nested/optional field fails here rather than silently
/// in production. `TriageResult`/`TriageItem` have no `==`, so fields are
/// compared explicitly.
void main() {
  const codec = TriageCodec();

  TriageResult fixture() => TriageResult(
    schemaVersion: const SchemaVersion(major: 1, minor: 0),
    provenance: AiProvenance(
      kind: AiProvenanceKind.localAi,
      createdAt: DateTime.utc(2026, 6, 28, 9, 30),
      runtime: 'ollama',
      model: 'gpt-oss:20b',
      includedMessageIds: const <MessageId>[
        MessageId('m1:abc:def:7:42'),
        MessageId('m1:abc:def:7:43'),
      ],
    ),
    items: <TriageItem>[
      TriageItem(
        threadId: const ThreadId('thread_1'),
        title: 'Contract renewal needs sign-off',
        whyItMatters: 'Vendor renewal lapses without your approval.',
        deadlineOrConsequence: DeadlineOrConsequence(
          text: 'Respond by Friday',
          kind: TemporalClaimKind.explicit,
          dateTime: DateTime.utc(2026, 7, 3, 17),
        ),
        recommendedAction: 'Approve or request changes.',
        evidence: const <EvidenceRef>[
          EvidenceRef(messageId: MessageId('m1:abc:def:7:42')),
        ],
        uncertainties: const <Uncertainty>[
          Uncertainty(
            text: 'Budget owner unclear',
            evidence: <EvidenceRef>[
              EvidenceRef(messageId: MessageId('m1:abc:def:7:43')),
            ],
          ),
        ],
        confidence: ConfidenceLevel.high,
      ),
    ],
  );

  test('TriageResult round-trips through toJson -> fromJson', () {
    final original = fixture();

    final decoded =
        (codec.fromJson(codec.toJson(original)) as DomainSuccess<TriageResult>)
            .value;

    expect(decoded.schemaVersion, original.schemaVersion);
    // Provenance.
    expect(decoded.provenance.kind, AiProvenanceKind.localAi);
    expect(decoded.provenance.createdAt, original.provenance.createdAt);
    expect(decoded.provenance.runtime, 'ollama');
    expect(decoded.provenance.model, 'gpt-oss:20b');
    expect(
      decoded.provenance.includedMessageIds.map((m) => m.value),
      original.provenance.includedMessageIds.map((m) => m.value),
    );
    // Item fields.
    expect(decoded.items, hasLength(1));
    final item = decoded.items.single;
    final expected = original.items.single;
    expect(item.threadId, expected.threadId);
    expect(item.title, expected.title);
    expect(item.whyItMatters, expected.whyItMatters);
    expect(item.recommendedAction, expected.recommendedAction);
    expect(item.confidence, ConfidenceLevel.high);
    expect(item.deadlineOrConsequence.text, 'Respond by Friday');
    expect(item.deadlineOrConsequence.kind, TemporalClaimKind.explicit);
    expect(item.deadlineOrConsequence.dateTime, DateTime.utc(2026, 7, 3, 17));
    expect(item.evidence.map((e) => e.messageId.value), <String>[
      'm1:abc:def:7:42',
    ]);
    expect(item.uncertainties, hasLength(1));
    expect(item.uncertainties.single.text, 'Budget owner unclear');
    expect(
      item.uncertainties.single.evidence.single.messageId.value,
      'm1:abc:def:7:43',
    );
  });

  test('rejects an unsupported schema major version on read', () {
    final json = codec.toJson(fixture())..['schema_version'] = '2.0';
    expect(codec.fromJson(json), isA<DomainFailureResult<TriageResult>>());
  });
}
