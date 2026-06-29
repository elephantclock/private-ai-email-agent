import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

const testThreadId = ThreadId('thread_1');
const testAccountId = AccountId('account_1');
const testFolderId = FolderId('inbox');

MailMessageEnvelope threadEnvelope(int index) => MailMessageEnvelope(
  id: MessageId('message_$index'),
  accountId: testAccountId,
  folderId: testFolderId,
  threadId: testThreadId,
  subject: 'Subject $index',
  from: const EmailAddress(address: 'sender@example.com'),
  to: const <EmailAddress>[EmailAddress(address: 'me@example.com')],
  sentAt: DateTime.utc(2026, 6, index),
  receivedAt: DateTime.utc(2026, 6, index),
  flags: const <MailFlag>{},
);

ThreadAnalysisResult threadAnalysis({
  List<MessageId> included = const <MessageId>[],
  DateTime? createdAt,
  List<EvidenceRef> recommendedEvidence = const <EvidenceRef>[
    EvidenceRef(messageId: MessageId('message_1')),
  ],
}) => ThreadAnalysisResult(
  schemaVersion: SchemaVersion.current(),
  threadId: testThreadId,
  currentState: 'Waiting for approval.',
  decisions: const <EvidencedText>[],
  openQuestions: const <EvidencedText>[],
  commitments: const <EvidencedText>[],
  deadlines: const <EvidencedDeadline>[],
  risksOrContradictions: const <EvidencedText>[],
  recommendedNextAction: EvidencedText(
    text: 'Reply with approval.',
    evidence: recommendedEvidence,
  ),
  uncertainties: const <Uncertainty>[],
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: createdAt ?? DateTime.utc(2026, 6, 20),
    runtime: 'ollama',
    model: 'gpt-oss:20b',
    includedMessageIds: included,
  ),
);

final class ThreadFakeCache implements MailCacheRepository {
  ThreadFakeCache({
    required this.messages,
    this.bodies = const <String, String>{},
  });

  final List<MailMessageEnvelope> messages;
  final Map<String, String> bodies;

  @override
  Future<DomainResult<CachedThread>> loadThread(ThreadId threadId) async =>
      DomainSuccess<CachedThread>(
        CachedThread(threadId: threadId, messages: messages),
      );

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    final body = bodies[messageId.value];
    if (body == null) {
      return const DomainFailureResult<NormalizedMessageContent>(
        DomainFailure(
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

final class ThreadStubAnalyzer implements AiAnalyzer {
  ThreadStubAnalyzer(this.result);

  DomainResult<ThreadAnalysisResult> result;
  int calls = 0;
  ThreadAnalysisRequest? request;

  @override
  Future<DomainResult<ThreadAnalysisResult>> analyzeThread(
    ThreadAnalysisRequest request,
  ) async {
    calls += 1;
    this.request = request;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}

final class ThreadMemoryAnalyses implements AnalysesRepository {
  ThreadMemoryAnalyses({this.cached});

  ThreadAnalysisResult? cached;
  DomainFailure? loadFailure;
  DomainFailure? saveFailure;

  @override
  Future<DomainResult<ThreadAnalysisResult>> loadThreadAnalysis(
    ThreadId threadId,
  ) async {
    if (loadFailure != null) {
      return DomainFailureResult<ThreadAnalysisResult>(loadFailure!);
    }
    final value = cached;
    if (value == null) {
      return const DomainFailureResult<ThreadAnalysisResult>(
        DomainFailure(
          category: FailureCategory.storage,
          message: 'not cached',
          code: 'thread_analysis_not_cached',
        ),
      );
    }
    return DomainSuccess<ThreadAnalysisResult>(value);
  }

  @override
  Future<DomainResult<void>> saveThreadAnalysis(
    ThreadAnalysisResult result,
  ) async {
    if (saveFailure != null) {
      return DomainFailureResult<void>(saveFailure!);
    }
    cached = result;
    return const DomainSuccess<void>(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}
