import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

/// Serializes local-only draft state and its generated edit baseline.
final class DraftCodec {
  const DraftCodec();

  Map<String, Object?> toJson(LocalDraft draft) => <String, Object?>{
    'payload_version': '1.0',
    'id': draft.id.value,
    'thread_id': draft.threadId.value,
    'from_identity': _addressToJson(draft.fromIdentity),
    'to': draft.to.map(_addressToJson).toList(),
    'cc': draft.cc.map(_addressToJson).toList(),
    'subject': draft.subject,
    'body_text': draft.bodyText,
    'questions_addressed': draft.questionsAddressed
        .map(_evidencedTextToJson)
        .toList(),
    'commitments': draft.commitments.map(_evidencedTextToJson).toList(),
    'facts_requiring_confirmation': draft.factsRequiringConfirmation
        .map(_evidencedTextToJson)
        .toList(),
    'evidence_message_ids': _evidenceIds(draft.evidence),
    'version': draft.version,
    'baseline': <String, Object?>{
      'generated_at': draft.baseline.generatedAt.toUtc().toIso8601String(),
      'to': draft.baseline.to.map(_addressToJson).toList(),
      'cc': draft.baseline.cc.map(_addressToJson).toList(),
      'subject': draft.baseline.subject,
      'body_text': draft.baseline.bodyText,
      'commitment_texts': draft.baseline.commitmentTexts,
    },
    'updated_at': draft.updatedAt.toUtc().toIso8601String(),
    'provenance': <String, Object?>{
      'kind': draft.provenance.kind.name,
      'created_at': draft.provenance.createdAt.toUtc().toIso8601String(),
      if (draft.provenance.runtime != null) 'runtime': draft.provenance.runtime,
      if (draft.provenance.model != null) 'model': draft.provenance.model,
      'included_message_ids': draft.provenance.includedMessageIds
          .map((id) => id.value)
          .toList(),
    },
  };

  DomainResult<LocalDraft> fromJson(Map<String, Object?> json) {
    if (json['payload_version'] != '1.0') {
      return const DomainFailureResult<LocalDraft>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'unsupported local draft payload version',
          code: 'draft_payload_version',
        ),
      );
    }
    try {
      final baseline = json['baseline']! as Map<String, Object?>;
      final provenance = json['provenance']! as Map<String, Object?>;
      return DomainSuccess<LocalDraft>(
        LocalDraft(
          id: DraftId(json['id']! as String),
          threadId: ThreadId(json['thread_id']! as String),
          fromIdentity: _addressFromJson(
            json['from_identity']! as Map<String, Object?>,
          ),
          to: _addressesFromJson(json['to']),
          cc: _addressesFromJson(json['cc']),
          subject: json['subject']! as String,
          bodyText: json['body_text']! as String,
          questionsAddressed: _evidencedTextsFromJson(
            json['questions_addressed'],
          ),
          commitments: _evidencedTextsFromJson(json['commitments']),
          factsRequiringConfirmation: _evidencedTextsFromJson(
            json['facts_requiring_confirmation'],
          ),
          evidence: _evidenceFromJson(json['evidence_message_ids']),
          version: json['version']! as int,
          baseline: DraftBaseline(
            generatedAt: DateTime.parse(baseline['generated_at']! as String),
            to: _addressesFromJson(baseline['to']),
            cc: _addressesFromJson(baseline['cc']),
            subject: baseline['subject']! as String,
            bodyText: baseline['body_text']! as String,
            commitmentTexts: _strings(baseline['commitment_texts']),
          ),
          updatedAt: DateTime.parse(json['updated_at']! as String),
          provenance: AiProvenance(
            kind: AiProvenanceKind.values.byName(provenance['kind']! as String),
            createdAt: DateTime.parse(provenance['created_at']! as String),
            runtime: provenance['runtime'] as String?,
            model: provenance['model'] as String?,
            includedMessageIds: _strings(
              provenance['included_message_ids'],
            ).map(MessageId.new).toList(),
          ),
        ),
      );
    } on Object {
      return const DomainFailureResult<LocalDraft>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'local draft payload is malformed',
          code: 'draft_payload_malformed',
        ),
      );
    }
  }

  Map<String, Object?> _addressToJson(EmailAddress address) =>
      <String, Object?>{
        'address': address.address,
        if (address.displayName != null) 'display_name': address.displayName,
      };

  EmailAddress _addressFromJson(Map<String, Object?> json) => EmailAddress(
    address: json['address']! as String,
    displayName: json['display_name'] as String?,
  );

  List<EmailAddress> _addressesFromJson(Object? value) =>
      (value! as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(_addressFromJson)
          .toList();

  Map<String, Object?> _evidencedTextToJson(EvidencedText item) =>
      <String, Object?>{
        'text': item.text,
        'evidence_message_ids': _evidenceIds(item.evidence),
      };

  List<EvidencedText> _evidencedTextsFromJson(Object? value) =>
      (value! as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(EvidencedText.fromJson)
          .toList();

  List<String> _evidenceIds(List<EvidenceRef> evidence) =>
      evidence.map((item) => item.messageId.value).toList();

  List<EvidenceRef> _evidenceFromJson(Object? value) => _strings(
    value,
  ).map((id) => EvidenceRef(messageId: MessageId(id))).toList();

  List<String> _strings(Object? value) =>
      (value! as List<Object?>).cast<String>();
}
