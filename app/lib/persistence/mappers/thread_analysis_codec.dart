import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';

/// Serializes the latest thread analysis and its provenance for local storage.
final class ThreadAnalysisCodec {
  const ThreadAnalysisCodec();

  Map<String, Object?> toJson(ThreadAnalysisResult result) => <String, Object?>{
    'schema_version': result.schemaVersion.toJson(),
    'thread_id': result.threadId.toJson(),
    'current_state': result.currentState,
    'decisions': result.decisions.map(_evidencedTextToJson).toList(),
    'open_questions': result.openQuestions.map(_evidencedTextToJson).toList(),
    'commitments': result.commitments.map(_evidencedTextToJson).toList(),
    'deadlines': result.deadlines
        .map(
          (deadline) => <String, Object?>{
            'text': deadline.text,
            'kind': deadline.kind.name,
            'evidence_message_ids': _evidenceIds(deadline.evidence),
          },
        )
        .toList(),
    'risks_or_contradictions': result.risksOrContradictions
        .map(_evidencedTextToJson)
        .toList(),
    'recommended_next_action': _evidencedTextToJson(
      result.recommendedNextAction,
    ),
    'uncertainties': result.uncertainties
        .map(
          (uncertainty) => <String, Object?>{
            'text': uncertainty.text,
            'evidence_message_ids': _evidenceIds(uncertainty.evidence),
          },
        )
        .toList(),
    'provenance': <String, Object?>{
      'kind': result.provenance.kind.name,
      'created_at': result.provenance.createdAt.toUtc().toIso8601String(),
      if (result.provenance.runtime != null)
        'runtime': result.provenance.runtime,
      if (result.provenance.model != null) 'model': result.provenance.model,
      'included_message_ids': result.provenance.includedMessageIds
          .map((id) => id.value)
          .toList(),
    },
  };

  DomainResult<ThreadAnalysisResult> fromJson(Map<String, Object?> json) {
    final provenanceJson = json['provenance']! as Map<String, Object?>;
    final provenance = AiProvenance(
      kind: AiProvenanceKind.values.byName(provenanceJson['kind']! as String),
      createdAt: DateTime.parse(provenanceJson['created_at']! as String),
      runtime: provenanceJson['runtime'] as String?,
      model: provenanceJson['model'] as String?,
      includedMessageIds:
          (provenanceJson['included_message_ids'] as List<Object?>? ??
                  const <Object?>[])
              .cast<String>()
              .map(MessageId.new)
              .toList(),
    );
    return ThreadAnalysisResult.fromJson(json: json, provenance: provenance);
  }

  Map<String, Object?> _evidencedTextToJson(EvidencedText value) =>
      <String, Object?>{
        'text': value.text,
        'evidence_message_ids': _evidenceIds(value.evidence),
      };

  List<String> _evidenceIds(List<EvidenceRef> evidence) =>
      evidence.map((ref) => ref.messageId.value).toList();
}
