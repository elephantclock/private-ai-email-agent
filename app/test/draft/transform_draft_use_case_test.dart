import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/draft/draft.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import '../persistence/draft_test_support.dart';
import '../thread/thread_test_support.dart';

void main() {
  TransformDraftUseCaseImpl useCase(_TransformAnalyzer analyzer) =>
      TransformDraftUseCaseImpl(
        contextBuilder: DraftContextBuilder(
          threadContextBuilder: ThreadContextBuilder(
            cache: ThreadFakeCache(
              messages: <MailMessageEnvelope>[threadEnvelope(1)],
              bodies: const <String, String>{'message_1': 'Confirm the date.'},
            ),
          ),
        ),
        analyzer: analyzer,
        clock: () => DateTime.utc(2026, 6, 28, 14),
      );

  for (final transformation in DraftTransformation.values) {
    test(
      '${transformation.name} changes body and preserves protected fields',
      () async {
        final original = localDraft();
        final analyzer = _TransformAnalyzer(
          DomainSuccess<DraftResult>(
            _result(original, body: 'Transformed ${transformation.name} body.'),
          ),
        );

        final result = await useCase(
          analyzer,
        ).call(draft: original, transformation: transformation);
        final transformed = (result as DomainSuccess<LocalDraft>).value;

        expect(analyzer.request?.transformation, transformation);
        expect(
          transformed.bodyText,
          'Transformed ${transformation.name} body.',
        );
        expect(transformed.to, original.to);
        expect(transformed.subject, original.subject);
        expect(transformed.commitments, same(original.commitments));
        expect(
          transformed.factsRequiringConfirmation,
          same(original.factsRequiringConfirmation),
        );
        expect(transformed.baseline, same(original.baseline));
        expect(transformed.version, original.version);
      },
    );
  }

  test('rejects a transformation that changes commitments', () async {
    final original = localDraft();
    final changed = _result(
      original,
      body: 'Changed body.',
      commitments: const <EvidencedText>[],
    );

    final result = await useCase(
      _TransformAnalyzer(DomainSuccess<DraftResult>(changed)),
    ).call(draft: original, transformation: DraftTransformation.shorter);

    expect(
      (result as DomainFailureResult<LocalDraft>).failure.code,
      'draft_transformation_not_bounded',
    );
  });
}

DraftResult _result(
  LocalDraft draft, {
  required String body,
  List<EvidencedText>? commitments,
}) => DraftResult(
  schemaVersion: SchemaVersion.current(),
  threadId: draft.threadId,
  fromIdentity: draft.fromIdentity,
  to: draft.to,
  cc: draft.cc,
  subject: draft.subject,
  bodyText: body,
  questionsAddressed: draft.questionsAddressed,
  commitments: commitments ?? draft.commitments,
  factsRequiringConfirmation: draft.factsRequiringConfirmation,
  evidence: draft.evidence,
  provenance: AiProvenance(
    kind: AiProvenanceKind.localAi,
    createdAt: DateTime.utc(2026, 6, 28, 13),
    runtime: 'ollama',
    model: 'gpt-oss:20b',
  ),
);

final class _TransformAnalyzer implements AiAnalyzer {
  _TransformAnalyzer(this.result);

  final DomainResult<DraftResult> result;
  DraftTransformRequest? request;

  @override
  Future<DomainResult<DraftResult>> transformDraft(
    DraftTransformRequest request,
  ) async {
    this.request = request;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not stubbed');
}
