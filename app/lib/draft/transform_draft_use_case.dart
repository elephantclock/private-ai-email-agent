import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/draft/draft_context_builder.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

final class TransformDraftUseCaseImpl implements TransformDraftUseCase {
  TransformDraftUseCaseImpl({
    required DraftContextBuilder contextBuilder,
    required AiAnalyzer analyzer,
    DateTime Function()? clock,
  }) : _contextBuilder = contextBuilder,
       _analyzer = analyzer,
       _clock = clock ?? DateTime.now;

  final DraftContextBuilder _contextBuilder;
  final AiAnalyzer _analyzer;
  final DateTime Function() _clock;

  @override
  Future<DomainResult<LocalDraft>> call({
    required LocalDraft draft,
    required DraftTransformation transformation,
  }) async {
    final contextResult = await _contextBuilder.build(
      threadId: draft.threadId,
      fromIdentity: draft.fromIdentity,
    );
    if (contextResult is DomainFailureResult<DraftContextSelection>) {
      return DomainFailureResult<LocalDraft>(contextResult.failure);
    }
    final selection =
        (contextResult as DomainSuccess<DraftContextSelection>).value;
    final result = await _analyzer.transformDraft(
      DraftTransformRequest(
        schemaVersion: SchemaVersion.current(),
        thread: selection.context,
        transformation: transformation,
        fromIdentity: draft.fromIdentity,
        to: draft.to,
        cc: draft.cc,
        subject: draft.subject,
        bodyText: draft.bodyText,
        questionsAddressed: draft.questionsAddressed,
        commitments: draft.commitments,
        factsRequiringConfirmation: draft.factsRequiringConfirmation,
        evidence: draft.evidence,
      ),
    );
    if (result is DomainFailureResult<DraftResult>) {
      return DomainFailureResult<LocalDraft>(result.failure);
    }
    final transformed = (result as DomainSuccess<DraftResult>).value;
    final failure = _validate(draft, transformed);
    if (failure != null) return DomainFailureResult<LocalDraft>(failure);

    return DomainSuccess<LocalDraft>(
      LocalDraft(
        id: draft.id,
        threadId: draft.threadId,
        fromIdentity: draft.fromIdentity,
        to: draft.to,
        cc: draft.cc,
        subject: draft.subject,
        bodyText: transformed.bodyText,
        questionsAddressed: draft.questionsAddressed,
        commitments: draft.commitments,
        factsRequiringConfirmation: draft.factsRequiringConfirmation,
        evidence: draft.evidence,
        version: draft.version,
        baseline: draft.baseline,
        updatedAt: _clock().toUtc(),
        provenance: AiProvenance(
          kind: transformed.provenance.kind,
          createdAt: transformed.provenance.createdAt,
          runtime: transformed.provenance.runtime,
          model: transformed.provenance.model,
          includedMessageIds: selection.context.messages
              .map((message) => message.id)
              .toList(),
        ),
      ),
    );
  }

  DomainFailure? _validate(LocalDraft original, DraftResult transformed) {
    if (transformed.threadId != original.threadId ||
        transformed.fromIdentity.address.toLowerCase() !=
            original.fromIdentity.address.toLowerCase() ||
        !_addressesEqual(transformed.to, original.to) ||
        !_addressesEqual(transformed.cc, original.cc) ||
        transformed.subject != original.subject ||
        transformed.bodyText.trim().isEmpty ||
        !_claimsEqual(
          transformed.questionsAddressed,
          original.questionsAddressed,
        ) ||
        !_claimsEqual(transformed.commitments, original.commitments) ||
        !_claimsEqual(
          transformed.factsRequiringConfirmation,
          original.factsRequiringConfirmation,
        ) ||
        !_evidenceEqual(transformed.evidence, original.evidence)) {
      return const DomainFailure(
        category: FailureCategory.aiEvidence,
        message: 'draft transformation changed protected draft content',
        code: 'draft_transformation_not_bounded',
        retryable: false,
      );
    }
    return null;
  }
}

bool _addressesEqual(List<EmailAddress> left, List<EmailAddress> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index += 1) {
    if (left[index].address.toLowerCase() !=
        right[index].address.toLowerCase()) {
      return false;
    }
  }
  return true;
}

bool _claimsEqual(List<EvidencedText> left, List<EvidencedText> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index += 1) {
    if (left[index].text != right[index].text ||
        !_evidenceEqual(left[index].evidence, right[index].evidence)) {
      return false;
    }
  }
  return true;
}

bool _evidenceEqual(List<EvidenceRef> left, List<EvidenceRef> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index += 1) {
    if (left[index].messageId != right[index].messageId) return false;
  }
  return true;
}
