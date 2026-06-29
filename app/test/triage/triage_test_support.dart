import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

const triageCodec = MailLocatorCodec();
const triageAccountId = AccountId('acct_1');

FolderId folderId(String encodedPath) => triageCodec.encodeFolderId(
  MailFolderLocator(
    accountId: triageAccountId,
    encodedPath: encodedPath,
    pathSeparator: '/',
  ),
);

MessageId msgId(String encodedPath, int uid) => triageCodec.encodeMessageId(
  MailMessageLocator(
    accountId: triageAccountId,
    encodedFolderPath: encodedPath,
    uidValidity: 1,
    uid: uid,
  ),
);

MailMessageEnvelope env({
  required String path,
  required int uid,
  required String thread,
  required DateTime sentAt,
  // Distinct threads default to distinct subjects so candidate de-duplication
  // (same sender + subject) does not merge unrelated test threads.
  String? subject,
  String from = 'sender@example.com',
  List<String> references = const <String>[],
  String? inReplyTo,
}) => MailMessageEnvelope(
  id: msgId(path, uid),
  accountId: triageAccountId,
  folderId: folderId(path),
  threadId: ThreadId(thread),
  subject: subject ?? 'Subject for $thread',
  from: EmailAddress(address: from),
  to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
  references: references,
  inReplyTo: inReplyTo,
  sentAt: sentAt,
  receivedAt: sentAt,
  flags: const <MailFlag>{},
);

/// Fake [MailCacheRepository] exposing only the reads triage uses.
final class FakeMailCache implements MailCacheRepository {
  FakeMailCache({
    required this.messages,
    this.bodies = const <String, String>{},
  });

  final List<MailMessageEnvelope> messages;
  final Map<String, String> bodies; // messageId.value -> normalized body

  @override
  Future<DomainResult<List<MailMessageEnvelope>>> loadAccountMessages(
    AccountId accountId,
  ) async => DomainSuccess<List<MailMessageEnvelope>>(messages);

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    final body = bodies[messageId.value];
    if (body == null) {
      return DomainFailureResult<NormalizedMessageContent>(
        const DomainFailure(
          category: FailureCategory.storage,
          message: 'not cached',
          code: 'content_not_cached',
        ),
      );
    }
    return DomainSuccess<NormalizedMessageContent>(
      NormalizedMessageContent(
        messageId: messageId,
        normalizedPlainText: body,
        sanitizedDisplayText: body,
        attachments: const <AttachmentMetadata>[],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}

/// Stub [AiAnalyzer] returning a preset triage result.
final class StubAnalyzer implements AiAnalyzer {
  const StubAnalyzer(this.triageResult);

  final DomainResult<TriageResult> triageResult;

  @override
  Future<DomainResult<TriageResult>> triage(TriageRequest request) async =>
      triageResult;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}

/// [AnalysesRepository] that captures the saved triage result.
final class CapturingAnalyses implements AnalysesRepository {
  TriageResult? saved;
  DomainResult<void> saveOutcome = const DomainSuccess<void>(null);

  @override
  Future<DomainResult<void>> saveTriageResult(TriageResult result) async {
    saved = result;
    return saveOutcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}

TriageItem triageItem({
  required String thread,
  required List<MessageId> evidence,
  ConfidenceLevel confidence = ConfidenceLevel.medium,
  DateTime? deadline,
  String title = 'Item',
}) => TriageItem(
  threadId: ThreadId(thread),
  title: title,
  whyItMatters: 'why',
  deadlineOrConsequence: DeadlineOrConsequence(
    text: 'consequence',
    kind: deadline == null
        ? TemporalClaimKind.none
        : TemporalClaimKind.explicit,
    dateTime: deadline,
  ),
  recommendedAction: 'do something',
  evidence: evidence.map((id) => EvidenceRef(messageId: id)).toList(),
  uncertainties: const <Uncertainty>[],
  confidence: confidence,
);

TriageResult triageResult(List<TriageItem> items) => TriageResult(
  schemaVersion: SchemaVersion.current(),
  items: items,
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: DateTime.utc(2026, 6, 28),
    runtime: 'ollama',
    model: 'gpt-oss:20b',
  ),
);
