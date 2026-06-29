import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';

/// Serializes a [TriageResult] to/from the JSON payload stored in the
/// `triage_results` table.
///
/// The read path reuses [TriageResult.fromJson] so the persisted shape stays in
/// lock-step with the analyzer's contract. `fromJson` takes provenance as a
/// separate argument (it is not in the analyzer's JSON), so this codec
/// serializes provenance into the payload and re-supplies it on read.
///
/// DRIFT HAZARD: this hand-writes the `toJson` half of a contract whose
/// `fromJson` half lives in `ai_models.dart` (owned elsewhere). The round-trip
/// test (`triage_codec_test.dart`) is what catches key-name drift — keep it
/// fully populated.
final class TriageCodec {
  const TriageCodec();

  Map<String, Object?> toJson(TriageResult result) => <String, Object?>{
    'schema_version': result.schemaVersion.toJson(),
    'provenance': _provenanceToJson(result.provenance),
    'items': result.items.map(_itemToJson).toList(),
  };

  DomainResult<TriageResult> fromJson(Map<String, Object?> json) {
    final provenance = _provenanceFromJson(
      json['provenance']! as Map<String, Object?>,
    );
    return TriageResult.fromJson(json: json, provenance: provenance);
  }

  Map<String, Object?> _itemToJson(TriageItem item) => <String, Object?>{
    'thread_id': item.threadId.toJson(),
    'title': item.title,
    'why_it_matters': item.whyItMatters,
    'deadline_or_consequence': <String, Object?>{
      'text': item.deadlineOrConsequence.text,
      'kind': item.deadlineOrConsequence.kind.name,
      if (item.deadlineOrConsequence.dateTime != null)
        'date_time': item.deadlineOrConsequence.dateTime!
            .toUtc()
            .toIso8601String(),
    },
    'recommended_action': item.recommendedAction,
    'evidence_message_ids': _evidenceIds(item.evidence),
    'uncertainties': item.uncertainties
        .map(
          (u) => <String, Object?>{
            'text': u.text,
            'evidence_message_ids': _evidenceIds(u.evidence),
          },
        )
        .toList(),
    'confidence': item.confidence.name,
  };

  Map<String, Object?> _provenanceToJson(AiProvenance provenance) =>
      <String, Object?>{
        'kind': provenance.kind.name,
        'created_at': provenance.createdAt.toUtc().toIso8601String(),
        if (provenance.runtime != null) 'runtime': provenance.runtime,
        if (provenance.model != null) 'model': provenance.model,
        'included_message_ids': provenance.includedMessageIds
            .map((id) => id.value)
            .toList(),
      };

  AiProvenance _provenanceFromJson(Map<String, Object?> json) => AiProvenance(
    kind: AiProvenanceKind.values.byName(json['kind']! as String),
    createdAt: DateTime.parse(json['created_at']! as String),
    runtime: json['runtime'] as String?,
    model: json['model'] as String?,
    includedMessageIds:
        (json['included_message_ids'] as List<Object?>? ?? const <Object?>[])
            .cast<String>()
            .map(MessageId.new)
            .toList(),
  );

  List<String> _evidenceIds(List<EvidenceRef> evidence) =>
      evidence.map((e) => e.messageId.value).toList();
}
