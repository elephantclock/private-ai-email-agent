import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';
import 'package:private_email_agent/triage/triage.dart';

final class FixtureWorkspace {
  FixtureWorkspace() {
    _feedbackService = SaveTriageFeedbackService(
      repository: _feedbackRepository,
    );
    _threadFeedbackService = SaveThreadAnalysisFeedbackService(
      repository: _feedbackRepository,
    );
  }

  final _FixtureFeedbackRepository _feedbackRepository =
      _FixtureFeedbackRepository();
  final _FixtureDraftsRepository _draftsRepository = _FixtureDraftsRepository();
  late final SaveTriageFeedbackService _feedbackService;
  late final SaveThreadAnalysisFeedbackService _threadFeedbackService;

  static const _accountId = AccountId('fixture_account');
  static const _inboxId = FolderId('fixture_inbox');

  static final _provenance = AiProvenance(
    kind: AiProvenanceKind.localAi,
    runtime: 'fixture',
    model: 'fixture-rules',
    createdAt: DateTime.utc(2026, 6, 26, 9),
    includedMessageIds: const <MessageId>[
      MessageId('message_supplier_1'),
      MessageId('message_security_1'),
      MessageId('message_candidate_1'),
    ],
  );

  List<TriageItem> loadNeedsYou() {
    return <TriageItem>[
      TriageItem(
        threadId: const ThreadId('thread_supplier_delay'),
        title: 'Approve revised delivery date',
        whyItMatters: 'The supplier needs a decision to keep the order slot.',
        deadlineOrConsequence: DeadlineOrConsequence(
          text: 'Reply by 27 June or the slot may be released.',
          kind: TemporalClaimKind.explicit,
          dateTime: DateTime.parse('2026-06-27T17:00:00+04:00'),
        ),
        recommendedAction: 'Accept 2 July',
        evidence: const <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_supplier_1')),
        ],
        uncertainties: const <Uncertainty>[],
        confidence: ConfidenceLevel.high,
      ),
      TriageItem(
        threadId: const ThreadId('thread_security_notice'),
        title: 'Review account security notice',
        whyItMatters: 'The provider detected a sign-in from a new device.',
        deadlineOrConsequence: const DeadlineOrConsequence(
          text: 'No deadline stated, but security notices should be checked.',
          kind: TemporalClaimKind.inferred,
        ),
        recommendedAction: 'Confirm whether the sign-in was expected.',
        evidence: const <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_security_1')),
        ],
        uncertainties: const <Uncertainty>[
          Uncertainty(
            text: 'The notice does not include the full device name.',
          ),
        ],
        confidence: ConfidenceLevel.medium,
      ),
      TriageItem(
        threadId: const ThreadId('thread_candidate_followup'),
        title: 'Send candidate follow-up',
        whyItMatters: 'The candidate asked for the next interview window.',
        deadlineOrConsequence: const DeadlineOrConsequence(
          text: 'A slow response may make scheduling harder.',
          kind: TemporalClaimKind.inferred,
        ),
        recommendedAction: 'Offer two interview times.',
        evidence: const <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_candidate_1')),
        ],
        uncertainties: const <Uncertainty>[
          Uncertainty(text: 'Calendar availability is not connected.'),
        ],
        confidence: ConfidenceLevel.medium,
      ),
    ];
  }

  TriageResult loadTriage() => TriageResult(
    schemaVersion: SchemaVersion.current(),
    items: loadNeedsYou(),
    provenance: _provenance,
  );

  Future<DomainResult<void>> saveTriageFeedback(
    TriageResult analysis,
    FeedbackKind kind,
    TriageItem? item,
  ) => _feedbackService.call(analysis: analysis, kind: kind, item: item);

  Future<DomainResult<void>> saveThreadAnalysisFeedback(
    ThreadAnalysisResult analysis,
    FeedbackKind kind,
  ) => _threadFeedbackService.call(analysis: analysis, kind: kind);

  FixtureEvidenceMessage? loadEvidenceMessage(MessageId messageId) =>
      switch (messageId.value) {
        'message_supplier_1' => _evidenceMessage(
          messageId: messageId,
          subject: 'Re: Revised delivery date',
          sender: const EmailAddress(
            address: 'supplier@example.com',
            displayName: 'Supplier Team',
          ),
          text:
              'We can hold the current scope and price if you approve the '
              'revised delivery date by 27 June. Without approval, the '
              'delivery slot may be released.',
          receivedAt: DateTime.utc(2026, 6, 27, 8, 30),
        ),
        'message_security_1' => _evidenceMessage(
          messageId: messageId,
          subject: 'New device sign-in',
          sender: const EmailAddress(
            address: 'security@example.com',
            displayName: 'Account Security',
          ),
          text:
              'A new device signed in to your account. Review the activity '
              'and confirm whether it was expected.',
          receivedAt: DateTime.utc(2026, 6, 27, 7, 15),
        ),
        'message_candidate_1' => _evidenceMessage(
          messageId: messageId,
          subject: 'Interview availability',
          sender: const EmailAddress(
            address: 'candidate@example.com',
            displayName: 'Candidate',
          ),
          text:
              'Could you share the available times for the next interview '
              'round?',
          receivedAt: DateTime.utc(2026, 6, 26, 16, 45),
        ),
        _ => null,
      };

  FixtureEvidenceMessage _evidenceMessage({
    required MessageId messageId,
    required String subject,
    required EmailAddress sender,
    required String text,
    required DateTime receivedAt,
  }) => FixtureEvidenceMessage(
    envelope: MailMessageEnvelope(
      id: messageId,
      accountId: _accountId,
      folderId: _inboxId,
      subject: subject,
      from: sender,
      to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
      sentAt: receivedAt,
      receivedAt: receivedAt,
      flags: const <MailFlag>{MailFlag.seen},
    ),
    content: NormalizedMessageContent(
      messageId: messageId,
      normalizedPlainText: text,
      sanitizedDisplayText: text,
      attachments: const <AttachmentMetadata>[],
    ),
  );

  ThreadAnalysisState analyzeThread(ThreadId threadId) {
    final messageId = switch (threadId.value) {
      'thread_security_notice' => const MessageId('message_security_1'),
      'thread_candidate_followup' => const MessageId('message_candidate_1'),
      _ => const MessageId('message_supplier_1'),
    };
    final result = switch (threadId.value) {
      'thread_security_notice' => _securityAnalysis(threadId, messageId),
      'thread_candidate_followup' => _candidateAnalysis(threadId, messageId),
      _ => _supplierAnalysis(threadId, messageId),
    };
    return ThreadAnalysisState(
      analysis: result,
      freshness: AnalysisFreshness.fresh,
      wasContextTruncated: false,
      missingBodyMessageIds: const <MessageId>[],
    );
  }

  ThreadAnalysisResult _supplierAnalysis(
    ThreadId threadId,
    MessageId messageId,
  ) {
    return ThreadAnalysisResult(
      schemaVersion: SchemaVersion.current(),
      threadId: threadId,
      currentState: 'The supplier can deliver four days later if approved.',
      decisions: const <EvidencedText>[
        EvidencedText(
          text: 'Original scope and price are unchanged.',
          evidence: <EvidenceRef>[
            EvidenceRef(messageId: MessageId('message_supplier_1')),
          ],
        ),
      ],
      openQuestions: <EvidencedText>[
        EvidencedText(
          text: 'Whether to approve the revised delivery date.',
          evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
        ),
      ],
      commitments: <EvidencedText>[
        EvidencedText(
          text: 'The supplier will hold the current scope and price.',
          evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
        ),
      ],
      deadlines: <EvidencedDeadline>[
        EvidencedDeadline(
          text: 'Approval is requested by 27 June.',
          kind: TemporalClaimKind.explicit,
          evidence: const <EvidenceRef>[
            EvidenceRef(messageId: MessageId('message_supplier_1')),
          ],
        ),
      ],
      risksOrContradictions: const <EvidencedText>[
        EvidencedText(
          text: 'The delivery slot may be released without a response.',
          evidence: <EvidenceRef>[
            EvidenceRef(messageId: MessageId('message_supplier_1')),
          ],
        ),
      ],
      recommendedNextAction: const EvidencedText(
        text: 'Reply with approval for the revised delivery date.',
        evidence: <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_supplier_1')),
        ],
      ),
      uncertainties: const <Uncertainty>[],
      provenance: _analysisProvenance(messageId),
    );
  }

  ThreadAnalysisResult _securityAnalysis(
    ThreadId threadId,
    MessageId messageId,
  ) => ThreadAnalysisResult(
    schemaVersion: SchemaVersion.current(),
    threadId: threadId,
    currentState: 'A new device sign-in needs confirmation.',
    decisions: const <EvidencedText>[],
    openQuestions: <EvidencedText>[
      EvidencedText(
        text: 'Whether the sign-in was expected.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
      ),
    ],
    commitments: const <EvidencedText>[],
    deadlines: const <EvidencedDeadline>[],
    risksOrContradictions: <EvidencedText>[
      EvidencedText(
        text: 'An unrecognized sign-in could indicate account compromise.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
      ),
    ],
    recommendedNextAction: EvidencedText(
      text: 'Review the activity and confirm whether it was expected.',
      evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
    ),
    uncertainties: <Uncertainty>[
      Uncertainty(
        text: 'The full device name is unavailable.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
      ),
    ],
    provenance: _analysisProvenance(messageId),
  );

  ThreadAnalysisResult _candidateAnalysis(
    ThreadId threadId,
    MessageId messageId,
  ) => ThreadAnalysisResult(
    schemaVersion: SchemaVersion.current(),
    threadId: threadId,
    currentState: 'The candidate is waiting for interview availability.',
    decisions: const <EvidencedText>[],
    openQuestions: <EvidencedText>[
      EvidencedText(
        text: 'Which interview times can be offered.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
      ),
    ],
    commitments: const <EvidencedText>[],
    deadlines: <EvidencedDeadline>[
      EvidencedDeadline(
        text: 'A prompt response is advisable for scheduling.',
        kind: TemporalClaimKind.inferred,
        evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
      ),
    ],
    risksOrContradictions: const <EvidencedText>[],
    recommendedNextAction: EvidencedText(
      text: 'Offer two available interview times.',
      evidence: <EvidenceRef>[EvidenceRef(messageId: messageId)],
    ),
    uncertainties: const <Uncertainty>[
      Uncertainty(text: 'Calendar availability is not connected.'),
    ],
    provenance: _analysisProvenance(messageId),
  );

  AiProvenance _analysisProvenance(MessageId messageId) => AiProvenance(
    kind: _provenance.kind,
    runtime: _provenance.runtime,
    model: _provenance.model,
    createdAt: _provenance.createdAt,
    includedMessageIds: <MessageId>[messageId],
  );

  LocalDraft prepareDraft(ThreadId threadId) {
    final generatedAt = _provenance.createdAt;
    const to = <EmailAddress>[EmailAddress(address: 'supplier@example.com')];
    const subject = 'Re: Revised delivery date';
    const body = 'Thanks for the update. I approve the revised delivery date.';
    const commitments = <EvidencedText>[
      EvidencedText(
        text: 'Approval of the revised delivery date.',
        evidence: <EvidenceRef>[
          EvidenceRef(messageId: MessageId('message_supplier_1')),
        ],
      ),
    ];
    return LocalDraft(
      id: DraftId('draft_${threadId.value}'),
      threadId: threadId,
      fromIdentity: const EmailAddress(address: 'user@example.com'),
      to: to,
      cc: const <EmailAddress>[],
      subject: subject,
      bodyText: body,
      questionsAddressed: const <EvidencedText>[
        EvidencedText(
          text: 'Approval for the four-day delivery delay.',
          evidence: <EvidenceRef>[
            EvidenceRef(messageId: MessageId('message_supplier_1')),
          ],
        ),
      ],
      commitments: commitments,
      factsRequiringConfirmation: const <EvidencedText>[],
      evidence: const <EvidenceRef>[
        EvidenceRef(messageId: MessageId('message_supplier_1')),
      ],
      version: 1,
      baseline: DraftBaseline(
        generatedAt: generatedAt,
        to: to,
        cc: const <EmailAddress>[],
        subject: subject,
        bodyText: body,
        commitmentTexts: commitments.map((item) => item.text).toList(),
      ),
      updatedAt: generatedAt,
      provenance: _provenance,
    );
  }

  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft) =>
      _draftsRepository.saveDraft(draft);

  Future<DomainResult<void>> deleteDraft(DraftId draftId) =>
      _draftsRepository.deleteDraft(draftId);

  Future<DomainResult<LocalDraft>> transformDraft(
    LocalDraft draft,
    DraftTransformation transformation,
  ) async {
    final body = switch (transformation) {
      DraftTransformation.shorter =>
        'I approve the revised delivery date. Thanks for the update.',
      DraftTransformation.warmer =>
        'Thanks for keeping me updated. I am happy to approve the revised '
            'delivery date, and I appreciate your help.',
      DraftTransformation.clearer =>
        'Thanks for the update. The revised delivery date is approved.',
      DraftTransformation.moreDirect =>
        'I approve the revised delivery date. Please proceed.',
    };
    return DomainSuccess<LocalDraft>(
      LocalDraft(
        id: draft.id,
        threadId: draft.threadId,
        fromIdentity: draft.fromIdentity,
        to: draft.to,
        cc: draft.cc,
        subject: draft.subject,
        bodyText: body,
        questionsAddressed: draft.questionsAddressed,
        commitments: draft.commitments,
        factsRequiringConfirmation: draft.factsRequiringConfirmation,
        evidence: draft.evidence,
        version: draft.version,
        baseline: draft.baseline,
        updatedAt: DateTime.now().toUtc(),
        provenance: draft.provenance,
      ),
    );
  }
}

final class FixtureEvidenceMessage {
  const FixtureEvidenceMessage({required this.envelope, required this.content});

  final MailMessageEnvelope envelope;
  final NormalizedMessageContent content;
}

final class _FixtureFeedbackRepository implements FeedbackRepository {
  final List<FeedbackRecord> saved = <FeedbackRecord>[];

  @override
  Future<DomainResult<void>> saveFeedback(FeedbackRecord feedback) async {
    saved.add(feedback);
    return const DomainSuccess<void>(null);
  }
}

final class _FixtureDraftsRepository implements DraftsRepository {
  final Map<DraftId, LocalDraft> _drafts = <DraftId, LocalDraft>{};

  @override
  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft) async {
    final existing = _drafts[draft.id];
    final saved = LocalDraft(
      id: draft.id,
      threadId: draft.threadId,
      fromIdentity: draft.fromIdentity,
      to: draft.to,
      cc: draft.cc,
      subject: draft.subject,
      bodyText: draft.bodyText,
      questionsAddressed: draft.questionsAddressed,
      commitments: draft.commitments,
      factsRequiringConfirmation: draft.factsRequiringConfirmation,
      evidence: draft.evidence,
      version: existing == null ? 1 : existing.version + 1,
      baseline: existing?.baseline ?? draft.baseline,
      updatedAt: draft.updatedAt,
      provenance: draft.provenance,
    );
    _drafts[draft.id] = saved;
    return DomainSuccess<LocalDraft>(saved);
  }

  @override
  Future<DomainResult<void>> deleteDraft(DraftId draftId) async {
    _drafts.remove(draftId);
    return const DomainSuccess<void>(null);
  }

  @override
  Future<DomainResult<List<LocalDraft>>> loadDraftsForThread(
    ThreadId threadId,
  ) async => DomainSuccess<List<LocalDraft>>(
    _drafts.values.where((draft) => draft.threadId == threadId).toList(),
  );
}
