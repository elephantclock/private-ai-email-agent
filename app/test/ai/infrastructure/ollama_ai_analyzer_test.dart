import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/ai/infrastructure/ai_infrastructure.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

void main() {
  test(
    'triage posts structured Ollama chat request and parses result',
    () async {
      Uri? requestedUri;
      Map<String, Object?>? requestedBody;
      final analyzer = OllamaAiAnalyzer(
        client: MockClient((request) async {
          requestedUri = request.url;
          requestedBody = jsonDecode(request.body) as Map<String, Object?>;
          return http.Response(
            jsonEncode(<String, Object?>{
              'message': <String, Object?>{
                'content': jsonEncode(_triageJson()),
              },
            }),
            200,
          );
        }),
        clock: () => DateTime.utc(2026, 6, 26, 9),
      );

      final result = await analyzer.triage(
        TriageRequest(
          schemaVersion: SchemaVersion.current(),
          threads: <AiThreadContext>[_threadContext()],
        ),
      );

      expect(requestedUri, Uri.parse('http://127.0.0.1:11434/api/chat'));
      expect(requestedBody?['model'], 'gpt-oss:20b');
      expect(requestedBody?['stream'], isFalse);
      // Reasoning is capped so gpt-oss does not spend the output budget on
      // chain-of-thought and truncate the schema JSON.
      expect(requestedBody?['think'], 'low');
      expect(
        (requestedBody?['options']! as Map<String, Object?>)['num_predict'],
        4096,
      );
      expect(requestedBody?['format'], isA<Map<String, Object?>>());
      expect(requestedBody?['messages'], isA<List<Object?>>());
      final format = requestedBody?['format']! as Map<String, Object?>;
      final properties = format['properties']! as Map<String, Object?>;
      final outputItems = properties['items']! as Map<String, Object?>;
      final itemSchema = outputItems['items']! as Map<String, Object?>;
      final itemProperties = itemSchema['properties']! as Map<String, Object?>;
      expect(
        (itemProperties['thread_id']! as Map<String, Object?>)['enum'],
        <String>['thread_123'],
      );
      final evidence =
          itemProperties['evidence_message_ids']! as Map<String, Object?>;
      expect((evidence['items']! as Map<String, Object?>)['enum'], <String>[
        'm1',
      ]);
      final messages = (requestedBody?['messages']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(
        messages.last['content'],
        contains('Copy thread_id exactly from a supplied Thread ID line.'),
      );

      final value = (result as DomainSuccess<TriageResult>).value;
      expect(value.items.single.threadId, const ThreadId('thread_123'));
      expect(
        value.items.single.evidence.single.messageId,
        const MessageId('m1'),
      );
      expect(value.provenance.runtime, 'ollama');
      expect(value.provenance.model, 'gpt-oss:20b');
    },
  );

  test('non-loopback base URI is rejected before HTTP is called', () async {
    var called = false;
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        called = true;
        return http.Response('{}', 200);
      }),
      baseUri: Uri.parse('http://192.0.2.4:11434'),
    );

    final result = await analyzer.analyzeThread(
      ThreadAnalysisRequest(
        schemaVersion: SchemaVersion.current(),
        thread: _threadContext(),
      ),
    );

    expect(called, isFalse);
    final failure =
        (result as DomainFailureResult<ThreadAnalysisResult>).failure;
    expect(failure.category, FailureCategory.configuration);
  });

  test('timeout has a stable content-free diagnostic code', () async {
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response('{}', 200);
      }),
      timeout: const Duration(milliseconds: 1),
    );

    final result = await analyzer.triage(
      TriageRequest(
        schemaVersion: SchemaVersion.current(),
        threads: <AiThreadContext>[_threadContext()],
      ),
    );

    final failure = (result as DomainFailureResult<TriageResult>).failure;
    expect(failure.category, FailureCategory.localAiUnavailable);
    expect(failure.code, 'ollama_timeout');
    expect(failure.retryable, isTrue);
  });

  test('unknown evidence IDs fail as aiEvidence', () async {
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        return http.Response(
          jsonEncode(<String, Object?>{
            'message': <String, Object?>{
              'content': jsonEncode(<String, Object?>{
                ..._threadAnalysisJson(),
                'recommended_next_action': <String, Object?>{
                  'text': 'Reply with the requested approval.',
                  'evidence_message_ids': <Object?>['unknown_message'],
                },
              }),
            },
          }),
          200,
        );
      }),
    );

    final result = await analyzer.analyzeThread(
      ThreadAnalysisRequest(
        schemaVersion: SchemaVersion.current(),
        thread: _threadContext(),
      ),
    );

    final failure =
        (result as DomainFailureResult<ThreadAnalysisResult>).failure;
    expect(failure.category, FailureCategory.aiEvidence);
    expect(failure.context['messageId'], 'unknown_message');
  });

  test('draft must preserve selected from identity', () async {
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        return http.Response(
          jsonEncode(<String, Object?>{
            'message': <String, Object?>{
              'content': jsonEncode(<String, Object?>{
                ..._draftJson(),
                'from_identity': 'other@example.com',
              }),
            },
          }),
          200,
        );
      }),
    );

    final result = await analyzer.prepareDraft(
      DraftRequest(
        schemaVersion: SchemaVersion.current(),
        thread: _threadContext(),
        fromIdentity: const EmailAddress(address: 'me@example.com'),
      ),
    );

    final failure = (result as DomainFailureResult<DraftResult>).failure;
    expect(failure.category, FailureCategory.aiSchema);
  });

  test(
    'draft transformation sends the protected current draft locally',
    () async {
      String? prompt;
      final analyzer = OllamaAiAnalyzer(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, Object?>;
          final messages = (body['messages']! as List<Object?>)
              .cast<Map<String, Object?>>();
          prompt = messages.last['content']! as String;
          return http.Response(
            jsonEncode(<String, Object?>{
              'message': <String, Object?>{
                'content': jsonEncode(<String, Object?>{
                  ..._draftJson(),
                  'body_text': 'Thanks. The revised date works.',
                }),
              },
            }),
            200,
          );
        }),
      );

      final result = await analyzer.transformDraft(
        DraftTransformRequest(
          schemaVersion: SchemaVersion.current(),
          thread: _threadContext(),
          transformation: DraftTransformation.clearer,
          fromIdentity: const EmailAddress(address: 'me@example.com'),
          to: const <EmailAddress>[EmailAddress(address: 'sender@example.com')],
          cc: const <EmailAddress>[],
          subject: 'Re: Revised delivery date',
          bodyText: 'Thanks. I approve the revised date.',
          questionsAddressed: const <EvidencedText>[],
          commitments: const <EvidencedText>[],
          factsRequiringConfirmation: const <EvidencedText>[],
          evidence: const <EvidenceRef>[
            EvidenceRef(messageId: MessageId('m1')),
          ],
        ),
      );

      expect(result, isA<DomainSuccess<DraftResult>>());
      expect(prompt, contains('Transformation: clearer'));
      expect(
        prompt,
        contains('Keep thread_id, from_identity, to, cc, and subject exact.'),
      );
    },
  );

  test('malformed Ollama content fails as aiSchema', () async {
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        return http.Response(
          jsonEncode(<String, Object?>{
            'message': <String, Object?>{'content': 'not json'},
          }),
          200,
        );
      }),
    );

    final result = await analyzer.triage(
      TriageRequest(
        schemaVersion: SchemaVersion.current(),
        threads: <AiThreadContext>[_threadContext()],
      ),
    );

    final failure = (result as DomainFailureResult<TriageResult>).failure;
    expect(failure.category, FailureCategory.aiSchema);
  });

  test('length-truncated response fails retryably, not as aiSchema', () async {
    final analyzer = OllamaAiAnalyzer(
      client: MockClient((request) async {
        // Reasoning consumed the budget; the schema JSON is cut off mid-object.
        return http.Response(
          jsonEncode(<String, Object?>{
            'done_reason': 'length',
            'message': <String, Object?>{
              'content': '{"schema_version":"1.0","items":[{"thread_id":"thr',
            },
          }),
          200,
        );
      }),
    );

    final result = await analyzer.triage(
      TriageRequest(
        schemaVersion: SchemaVersion.current(),
        threads: <AiThreadContext>[_threadContext()],
      ),
    );

    final failure = (result as DomainFailureResult<TriageResult>).failure;
    expect(failure.category, FailureCategory.localAiUnavailable);
    expect(failure.code, 'ollama_output_truncated');
    expect(failure.retryable, isTrue);
  });

  test(
    'triage does not hard-fail on a stray evidence id (use case drops it)',
    () async {
      // A single out-of-set evidence id must not discard the whole ranked list;
      // RefreshTriageUseCaseImpl drops offending items downstream.
      final triageJson = _triageJson();
      (triageJson['items']! as List<Object?>).add(<String, Object?>{
        'thread_id': 'thread_123',
        'title': 'Item with a stray evidence id',
        'why_it_matters': 'Model cited an id outside the supplied set.',
        'deadline_or_consequence': <String, Object?>{
          'text': 'No explicit deadline.',
          'kind': 'none',
        },
        'recommended_action': 'Reply.',
        'evidence_message_ids': <Object?>['ghost_msg'],
        'uncertainties': <Object?>[],
        'confidence': 'high',
      });
      final analyzer = OllamaAiAnalyzer(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode(<String, Object?>{
              'message': <String, Object?>{'content': jsonEncode(triageJson)},
            }),
            200,
          );
        }),
        clock: () => DateTime.utc(2026, 6, 26, 9),
      );

      final result = await analyzer.triage(
        TriageRequest(
          schemaVersion: SchemaVersion.current(),
          threads: <AiThreadContext>[_threadContext()],
        ),
      );

      // Success (not a hard failure); filtering is delegated to the use case.
      expect(result, isA<DomainSuccess<TriageResult>>());
    },
  );
}

AiThreadContext _threadContext() {
  return AiThreadContext(
    threadId: const ThreadId('thread_123'),
    messages: <AiThreadMessage>[
      AiThreadMessage(
        id: const MessageId('m1'),
        subject: 'Revised delivery date',
        from: const EmailAddress(address: 'sender@example.com'),
        sentAt: DateTime.utc(2026, 6, 26, 8),
        normalizedPlainText: 'Can you approve the revised date?',
      ),
    ],
  );
}

Map<String, Object?> _triageJson() {
  return <String, Object?>{
    'schema_version': '1.0',
    'items': <Object?>[
      <String, Object?>{
        'thread_id': 'thread_123',
        'title': 'Approve revised delivery date',
        'why_it_matters': 'The sender needs a decision.',
        'deadline_or_consequence': <String, Object?>{
          'text': 'No explicit deadline.',
          'kind': 'none',
        },
        'recommended_action': 'Reply with approval or a question.',
        'evidence_message_ids': <Object?>['m1'],
        'uncertainties': <Object?>[],
        'confidence': 'high',
      },
    ],
  };
}

Map<String, Object?> _threadAnalysisJson() {
  return <String, Object?>{
    'schema_version': '1.0',
    'thread_id': 'thread_123',
    'current_state': 'The sender is waiting for approval.',
    'decisions': <Object?>[],
    'open_questions': <Object?>[],
    'commitments': <Object?>[],
    'deadlines': <Object?>[],
    'risks_or_contradictions': <Object?>[],
    'recommended_next_action': <String, Object?>{
      'text': 'Reply with the requested approval.',
      'evidence_message_ids': <Object?>['m1'],
    },
    'uncertainties': <Object?>[],
  };
}

Map<String, Object?> _draftJson() {
  return <String, Object?>{
    'schema_version': '1.0',
    'thread_id': 'thread_123',
    'from_identity': 'me@example.com',
    'to': <Object?>['sender@example.com'],
    'cc': <Object?>[],
    'subject': 'Re: Revised delivery date',
    'body_text': 'Thanks. I approve the revised date.',
    'questions_addressed': <Object?>[],
    'commitments': <Object?>[],
    'facts_requiring_confirmation': <Object?>[],
    'evidence_message_ids': <Object?>['m1'],
  };
}
