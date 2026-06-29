import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/draft/draft_context_builder.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

typedef DraftClock = DateTime Function();
typedef DraftIdFactory = DraftId Function(ThreadId threadId, DateTime now);

final class PrepareDraftUseCaseImpl implements PrepareDraftUseCase {
  PrepareDraftUseCaseImpl({
    required DraftContextBuilder contextBuilder,
    required AiAnalyzer analyzer,
    DraftClock clock = _systemClock,
    DraftIdFactory idFactory = _timestampDraftId,
  }) : _contextBuilder = contextBuilder,
       _analyzer = analyzer,
       _clock = clock,
       _idFactory = idFactory;

  final DraftContextBuilder _contextBuilder;
  final AiAnalyzer _analyzer;
  final DraftClock _clock;
  final DraftIdFactory _idFactory;

  @override
  Future<DomainResult<LocalDraft>> call({
    required ThreadId threadId,
    required EmailAddress fromIdentity,
    String? userInstruction,
  }) async {
    final contextResult = await _contextBuilder.build(
      threadId: threadId,
      fromIdentity: fromIdentity,
    );
    if (contextResult is DomainFailureResult<DraftContextSelection>) {
      return DomainFailureResult<LocalDraft>(contextResult.failure);
    }
    final selection =
        (contextResult as DomainSuccess<DraftContextSelection>).value;
    final result = await _analyzer.prepareDraft(
      DraftRequest(
        schemaVersion: SchemaVersion.current(),
        thread: selection.context,
        fromIdentity: fromIdentity,
        userInstruction: userInstruction?.trim(),
      ),
    );
    if (result is DomainFailureResult<DraftResult>) {
      return DomainFailureResult<LocalDraft>(result.failure);
    }
    final generated = (result as DomainSuccess<DraftResult>).value;
    final validationFailure = _validate(generated, selection, fromIdentity);
    if (validationFailure != null) {
      return DomainFailureResult<LocalDraft>(validationFailure);
    }

    final now = _clock().toUtc();
    final facts = <EvidencedText>[
      ...generated.factsRequiringConfirmation,
      ..._contextWarnings(selection),
    ];
    final provenance = AiProvenance(
      kind: generated.provenance.kind,
      createdAt: generated.provenance.createdAt,
      runtime: generated.provenance.runtime,
      model: generated.provenance.model,
      includedMessageIds: selection.context.messages
          .map((message) => message.id)
          .toList(),
    );
    final commitments = List<EvidencedText>.of(generated.commitments);
    final to = <EmailAddress>[selection.replyRecipient];
    final cc = <EmailAddress>[];
    final baseline = DraftBaseline(
      generatedAt: now,
      to: List<EmailAddress>.of(to),
      cc: List<EmailAddress>.of(cc),
      subject: generated.subject,
      bodyText: generated.bodyText,
      commitmentTexts: commitments.map((item) => item.text).toList(),
    );

    return DomainSuccess<LocalDraft>(
      LocalDraft(
        id: _idFactory(threadId, now),
        threadId: threadId,
        fromIdentity: fromIdentity,
        to: to,
        cc: cc,
        subject: generated.subject,
        bodyText: generated.bodyText,
        questionsAddressed: List<EvidencedText>.of(
          generated.questionsAddressed,
        ),
        commitments: commitments,
        factsRequiringConfirmation: facts,
        evidence: List<EvidenceRef>.of(generated.evidence),
        version: 1,
        baseline: baseline,
        updatedAt: now,
        provenance: provenance,
      ),
    );
  }

  DomainFailure? _validate(
    DraftResult result,
    DraftContextSelection selection,
    EmailAddress fromIdentity,
  ) {
    if (result.threadId != selection.context.threadId) {
      return _failure('draft referenced the wrong thread');
    }
    if (result.fromIdentity.address.toLowerCase() !=
        fromIdentity.address.toLowerCase()) {
      return _failure('draft changed the selected sender identity');
    }
    if (result.to.length != 1 ||
        result.to.single.address.toLowerCase() !=
            selection.replyRecipient.address.toLowerCase() ||
        result.cc.isNotEmpty) {
      return DomainFailure(
        category: FailureCategory.permission,
        message: 'draft attempted to expand or change the recipient set',
        code: 'draft_unsafe_recipients',
        retryable: false,
      );
    }
    if (result.subject.trim().isEmpty || result.bodyText.trim().isEmpty) {
      return _failure('draft subject and body must not be empty');
    }

    final allowed = selection.context.messages
        .map((message) => message.id)
        .toSet();
    bool valid(List<EvidenceRef> evidence) =>
        evidence.isNotEmpty &&
        evidence.every((ref) => allowed.contains(ref.messageId));
    final claims = <List<EvidenceRef>>[
      ...result.questionsAddressed.map((item) => item.evidence),
      ...result.commitments.map((item) => item.evidence),
      ...result.factsRequiringConfirmation.map((item) => item.evidence),
      result.evidence,
    ];
    if (claims.any((evidence) => !valid(evidence))) {
      return _failure('draft contained missing or out-of-thread evidence');
    }
    return null;
  }

  List<EvidencedText> _contextWarnings(DraftContextSelection selection) {
    final messagesById = <MessageId, AiThreadMessage>{
      for (final message in selection.context.messages) message.id: message,
    };
    final warnings = <EvidencedText>[
      for (final messageId in selection.missingBodyMessageIds)
        EvidencedText(
          text:
              'Content for "${messagesById[messageId]?.subject ?? 'a message'}" '
              'was unavailable. Confirm facts that may depend on it.',
          evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
        ),
    ];
    if (selection.wasTruncated) {
      warnings.add(
        EvidencedText(
          text:
              'Some middle messages were omitted from the bounded draft '
              'context. Confirm facts that may depend on them.',
          evidence: <EvidenceRef>[
            EvidenceRef(messageId: selection.context.messages.first.id),
          ],
        ),
      );
    }
    return warnings;
  }

  DomainFailure _failure(String message) => DomainFailure(
    category: FailureCategory.aiEvidence,
    message: message,
    code: 'draft_invalid_evidence',
    retryable: false,
  );
}

DateTime _systemClock() => DateTime.now();

DraftId _timestampDraftId(ThreadId threadId, DateTime now) =>
    DraftId('draft_${now.microsecondsSinceEpoch}');
