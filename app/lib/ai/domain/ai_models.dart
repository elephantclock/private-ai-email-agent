import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

enum AiProvenanceKind { deterministicRules, localAi, humanEdited }

enum ConfidenceLevel { low, medium, high }

enum TemporalClaimKind { explicit, inferred, none }

final class SchemaVersion {
  const SchemaVersion({required this.major, required this.minor});

  factory SchemaVersion.current() {
    return const SchemaVersion(major: 1, minor: 0);
  }

  static DomainResult<SchemaVersion> parseSupported(String value) {
    final parts = value.split('.');
    if (parts.length != 2) {
      return DomainFailureResult<SchemaVersion>(
        _schemaFailure('Invalid schema version: $value'),
      );
    }

    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    if (major == null || minor == null) {
      return DomainFailureResult<SchemaVersion>(
        _schemaFailure('Invalid schema version: $value'),
      );
    }
    if (major != 1) {
      return DomainFailureResult<SchemaVersion>(
        _schemaFailure('Unsupported schema major version: $major'),
      );
    }

    return DomainSuccess<SchemaVersion>(
      SchemaVersion(major: major, minor: minor),
    );
  }

  final int major;
  final int minor;

  String toJson() => '$major.$minor';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SchemaVersion && other.major == major && other.minor == minor;
  }

  @override
  int get hashCode => Object.hash(major, minor);
}

final class AiProvenance {
  const AiProvenance({
    required this.kind,
    required this.createdAt,
    this.runtime,
    this.model,
    this.includedMessageIds = const <MessageId>[],
  });

  final AiProvenanceKind kind;
  final DateTime createdAt;
  final String? runtime;
  final String? model;
  final List<MessageId> includedMessageIds;
}

final class Uncertainty {
  const Uncertainty({required this.text, this.evidence = const <EvidenceRef>[]})
    : assert(text.length > 0);

  factory Uncertainty.fromJson(Map<String, Object?> json) {
    return Uncertainty(
      text: json['text']! as String,
      evidence: _evidenceFromIds(json['evidence_message_ids']),
    );
  }

  final String text;
  final List<EvidenceRef> evidence;
}

final class EvidencedText {
  const EvidencedText({required this.text, required this.evidence})
    : assert(text.length > 0);

  factory EvidencedText.fromJson(Map<String, Object?> json) {
    return EvidencedText(
      text: json['text']! as String,
      evidence: _evidenceFromIds(json['evidence_message_ids']),
    );
  }

  final String text;
  final List<EvidenceRef> evidence;
}

final class EvidencedDeadline {
  const EvidencedDeadline({
    required this.text,
    required this.kind,
    required this.evidence,
  }) : assert(text.length > 0),
       assert(kind != TemporalClaimKind.none);

  factory EvidencedDeadline.fromJson(Map<String, Object?> json) {
    return EvidencedDeadline(
      text: json['text']! as String,
      kind: TemporalClaimKind.values.byName(json['kind']! as String),
      evidence: _evidenceFromIds(json['evidence_message_ids']),
    );
  }

  final String text;
  final TemporalClaimKind kind;
  final List<EvidenceRef> evidence;
}

final class DeadlineOrConsequence {
  const DeadlineOrConsequence({
    required this.text,
    required this.kind,
    this.dateTime,
  });

  factory DeadlineOrConsequence.fromJson(Map<String, Object?> json) {
    final rawDateTime = json['date_time'];
    return DeadlineOrConsequence(
      text: json['text']! as String,
      kind: TemporalClaimKind.values.byName(json['kind']! as String),
      dateTime: rawDateTime == null
          ? null
          : DateTime.parse(rawDateTime as String),
    );
  }

  final String text;
  final TemporalClaimKind kind;
  final DateTime? dateTime;
}

final class AiThreadMessage {
  const AiThreadMessage({
    required this.id,
    required this.subject,
    required this.from,
    required this.sentAt,
    required this.normalizedPlainText,
  });

  final MessageId id;
  final String subject;
  final EmailAddress from;
  final DateTime sentAt;
  final String normalizedPlainText;
}

final class AiThreadContext {
  const AiThreadContext({required this.threadId, required this.messages});

  final ThreadId threadId;
  final List<AiThreadMessage> messages;
}

final class TriageRequest {
  const TriageRequest({
    required this.schemaVersion,
    required this.threads,
    this.maxItems = 7,
  }) : assert(maxItems > 0);

  final SchemaVersion schemaVersion;
  final List<AiThreadContext> threads;
  final int maxItems;
}

final class TriageResult {
  const TriageResult({
    required this.schemaVersion,
    required this.items,
    required this.provenance,
  });

  static DomainResult<TriageResult> fromJson({
    required Map<String, Object?> json,
    required AiProvenance provenance,
  }) {
    final version = SchemaVersion.parseSupported(
      json['schema_version']! as String,
    );
    if (version is DomainFailureResult<SchemaVersion>) {
      return DomainFailureResult<TriageResult>(version.failure);
    }

    return DomainSuccess<TriageResult>(
      TriageResult(
        schemaVersion: (version as DomainSuccess<SchemaVersion>).value,
        items: _maps(json['items']).map(TriageItem.fromJson).toList(),
        provenance: provenance,
      ),
    );
  }

  final SchemaVersion schemaVersion;
  final List<TriageItem> items;
  final AiProvenance provenance;
}

final class TriageItem {
  const TriageItem({
    required this.threadId,
    required this.title,
    required this.whyItMatters,
    required this.deadlineOrConsequence,
    required this.recommendedAction,
    required this.evidence,
    required this.uncertainties,
    required this.confidence,
  });

  factory TriageItem.fromJson(Map<String, Object?> json) {
    return TriageItem(
      threadId: ThreadId.fromJson(json['thread_id']! as String),
      title: json['title']! as String,
      whyItMatters: json['why_it_matters']! as String,
      deadlineOrConsequence: DeadlineOrConsequence.fromJson(
        json['deadline_or_consequence']! as Map<String, Object?>,
      ),
      recommendedAction: json['recommended_action']! as String,
      evidence: _evidenceFromIds(json['evidence_message_ids']),
      uncertainties: _maps(
        json['uncertainties'],
      ).map(Uncertainty.fromJson).toList(),
      confidence: ConfidenceLevel.values.byName(json['confidence']! as String),
    );
  }

  final ThreadId threadId;
  final String title;
  final String whyItMatters;
  final DeadlineOrConsequence deadlineOrConsequence;
  final String recommendedAction;
  final List<EvidenceRef> evidence;
  final List<Uncertainty> uncertainties;
  final ConfidenceLevel confidence;
}

final class ThreadAnalysisRequest {
  const ThreadAnalysisRequest({
    required this.schemaVersion,
    required this.thread,
  });

  final SchemaVersion schemaVersion;
  final AiThreadContext thread;
}

final class ThreadAnalysisResult {
  const ThreadAnalysisResult({
    required this.schemaVersion,
    required this.threadId,
    required this.currentState,
    required this.decisions,
    required this.openQuestions,
    required this.commitments,
    required this.deadlines,
    required this.risksOrContradictions,
    required this.recommendedNextAction,
    required this.uncertainties,
    required this.provenance,
  });

  static DomainResult<ThreadAnalysisResult> fromJson({
    required Map<String, Object?> json,
    required AiProvenance provenance,
  }) {
    final version = SchemaVersion.parseSupported(
      json['schema_version']! as String,
    );
    if (version is DomainFailureResult<SchemaVersion>) {
      return DomainFailureResult<ThreadAnalysisResult>(version.failure);
    }

    return DomainSuccess<ThreadAnalysisResult>(
      ThreadAnalysisResult(
        schemaVersion: (version as DomainSuccess<SchemaVersion>).value,
        threadId: ThreadId.fromJson(json['thread_id']! as String),
        currentState: json['current_state']! as String,
        decisions: _maps(
          json['decisions'],
        ).map(EvidencedText.fromJson).toList(),
        openQuestions: _maps(
          json['open_questions'],
        ).map(EvidencedText.fromJson).toList(),
        commitments: _maps(
          json['commitments'],
        ).map(EvidencedText.fromJson).toList(),
        deadlines: _maps(
          json['deadlines'],
        ).map(EvidencedDeadline.fromJson).toList(),
        risksOrContradictions: _maps(
          json['risks_or_contradictions'],
        ).map(EvidencedText.fromJson).toList(),
        recommendedNextAction: EvidencedText.fromJson(
          json['recommended_next_action']! as Map<String, Object?>,
        ),
        uncertainties: _maps(
          json['uncertainties'],
        ).map(Uncertainty.fromJson).toList(),
        provenance: provenance,
      ),
    );
  }

  final SchemaVersion schemaVersion;
  final ThreadId threadId;
  final String currentState;
  final List<EvidencedText> decisions;
  final List<EvidencedText> openQuestions;
  final List<EvidencedText> commitments;
  final List<EvidencedDeadline> deadlines;
  final List<EvidencedText> risksOrContradictions;
  final EvidencedText recommendedNextAction;
  final List<Uncertainty> uncertainties;
  final AiProvenance provenance;
}

final class DraftRequest {
  const DraftRequest({
    required this.schemaVersion,
    required this.thread,
    required this.fromIdentity,
    this.userInstruction,
  });

  final SchemaVersion schemaVersion;
  final AiThreadContext thread;
  final EmailAddress fromIdentity;
  final String? userInstruction;
}

enum DraftTransformation { shorter, warmer, clearer, moreDirect }

final class DraftTransformRequest {
  const DraftTransformRequest({
    required this.schemaVersion,
    required this.thread,
    required this.transformation,
    required this.fromIdentity,
    required this.to,
    required this.cc,
    required this.subject,
    required this.bodyText,
    required this.questionsAddressed,
    required this.commitments,
    required this.factsRequiringConfirmation,
    required this.evidence,
  });

  final SchemaVersion schemaVersion;
  final AiThreadContext thread;
  final DraftTransformation transformation;
  final EmailAddress fromIdentity;
  final List<EmailAddress> to;
  final List<EmailAddress> cc;
  final String subject;
  final String bodyText;
  final List<EvidencedText> questionsAddressed;
  final List<EvidencedText> commitments;
  final List<EvidencedText> factsRequiringConfirmation;
  final List<EvidenceRef> evidence;
}

final class DraftResult {
  const DraftResult({
    required this.schemaVersion,
    required this.threadId,
    required this.fromIdentity,
    required this.to,
    required this.cc,
    required this.subject,
    required this.bodyText,
    required this.questionsAddressed,
    required this.commitments,
    required this.factsRequiringConfirmation,
    required this.evidence,
    required this.provenance,
  });

  static DomainResult<DraftResult> fromJson({
    required Map<String, Object?> json,
    required AiProvenance provenance,
  }) {
    final version = SchemaVersion.parseSupported(
      json['schema_version']! as String,
    );
    if (version is DomainFailureResult<SchemaVersion>) {
      return DomainFailureResult<DraftResult>(version.failure);
    }

    return DomainSuccess<DraftResult>(
      DraftResult(
        schemaVersion: (version as DomainSuccess<SchemaVersion>).value,
        threadId: ThreadId.fromJson(json['thread_id']! as String),
        fromIdentity: EmailAddress(address: json['from_identity']! as String),
        to: _stringList(
          json['to'],
        ).map((address) => EmailAddress(address: address)).toList(),
        cc: _stringList(
          json['cc'],
        ).map((address) => EmailAddress(address: address)).toList(),
        subject: json['subject']! as String,
        bodyText: json['body_text']! as String,
        questionsAddressed: _maps(
          json['questions_addressed'],
        ).map(EvidencedText.fromJson).toList(),
        commitments: _maps(
          json['commitments'],
        ).map(EvidencedText.fromJson).toList(),
        factsRequiringConfirmation: _maps(
          json['facts_requiring_confirmation'],
        ).map(EvidencedText.fromJson).toList(),
        evidence: _evidenceFromIds(json['evidence_message_ids']),
        provenance: provenance,
      ),
    );
  }

  final SchemaVersion schemaVersion;
  final ThreadId threadId;
  final EmailAddress fromIdentity;
  final List<EmailAddress> to;
  final List<EmailAddress> cc;
  final String subject;
  final String bodyText;
  final List<EvidencedText> questionsAddressed;
  final List<EvidencedText> commitments;
  final List<EvidencedText> factsRequiringConfirmation;
  final List<EvidenceRef> evidence;
  final AiProvenance provenance;
}

DomainFailure _schemaFailure(String message) {
  return DomainFailure(
    category: FailureCategory.aiSchema,
    message: message,
    retryable: false,
  );
}

List<String> _stringList(Object? value) {
  if (value == null) {
    return const <String>[];
  }
  return (value as List<Object?>).cast<String>();
}

List<Map<String, Object?>> _maps(Object? value) {
  if (value == null) {
    return const <Map<String, Object?>>[];
  }
  return (value as List<Object?>).cast<Map<String, Object?>>();
}

List<EvidenceRef> _evidenceFromIds(Object? value) {
  return _stringList(
    value,
  ).map((id) => EvidenceRef(messageId: MessageId.fromJson(id))).toList();
}
