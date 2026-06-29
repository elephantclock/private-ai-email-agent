import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

LocalDraft localDraft({
  String id = 'draft_1',
  String body = 'Thanks. I confirm the date.',
  String subject = 'Re: Delivery date',
  DateTime? updatedAt,
  DraftBaseline? baseline,
}) {
  const to = <EmailAddress>[EmailAddress(address: 'sender@example.com')];
  const commitments = <EvidencedText>[
    EvidencedText(
      text: 'Confirm the delivery date.',
      evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('message_1'))],
    ),
  ];
  return LocalDraft(
    id: DraftId(id),
    threadId: const ThreadId('thread_1'),
    fromIdentity: const EmailAddress(address: 'me@example.com'),
    to: to,
    cc: const <EmailAddress>[],
    subject: subject,
    bodyText: body,
    questionsAddressed: const <EvidencedText>[
      EvidencedText(
        text: 'Whether the delivery date is accepted.',
        evidence: <EvidenceRef>[EvidenceRef(messageId: MessageId('message_1'))],
      ),
    ],
    commitments: commitments,
    factsRequiringConfirmation: const <EvidencedText>[],
    evidence: const <EvidenceRef>[
      EvidenceRef(messageId: MessageId('message_1')),
    ],
    version: 1,
    baseline:
        baseline ??
        DraftBaseline(
          generatedAt: DateTime.utc(2026, 6, 28, 10),
          to: to,
          cc: const <EmailAddress>[],
          subject: subject,
          bodyText: body,
          commitmentTexts: commitments.map((item) => item.text).toList(),
        ),
    updatedAt: updatedAt ?? DateTime.utc(2026, 6, 28, 10),
    provenance: AiProvenance(
      kind: AiProvenanceKind.localAi,
      createdAt: DateTime.utc(2026, 6, 28, 9, 59),
      runtime: 'ollama',
      model: 'gpt-oss:20b',
      includedMessageIds: const <MessageId>[MessageId('message_1')],
    ),
  );
}
