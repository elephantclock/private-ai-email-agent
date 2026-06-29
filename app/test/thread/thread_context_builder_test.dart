import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import 'thread_test_support.dart';

void main() {
  Future<ThreadContextSelection> build(
    ThreadFakeCache cache, {
    int maxMessages = 30,
    int maxChars = 4000,
  }) async =>
      (await ThreadContextBuilder(
                cache: cache,
                maxMessages: maxMessages,
                maxCharsPerMessage: maxChars,
              ).build(testThreadId)
              as DomainSuccess<ThreadContextSelection>)
          .value;

  test('ordinary thread is complete and deterministically ordered', () async {
    final selection = await build(
      ThreadFakeCache(
        messages: <MailMessageEnvelope>[
          threadEnvelope(3),
          threadEnvelope(1),
          threadEnvelope(2),
        ],
        bodies: <String, String>{
          for (var i = 1; i <= 3; i++) 'message_$i': 'body $i',
        },
      ),
    );

    expect(
      selection.context.messages.map((message) => message.id.value),
      <String>['message_1', 'message_2', 'message_3'],
    );
    expect(selection.latestMessageId, const MessageId('message_3'));
    expect(selection.wasTruncated, isFalse);
    expect(selection.missingBodyMessageIds, isEmpty);
  });

  test('oversized thread retains origin and newest messages', () async {
    final selection = await build(
      ThreadFakeCache(
        messages: <MailMessageEnvelope>[
          for (var i = 1; i <= 6; i++) threadEnvelope(i),
        ],
      ),
      maxMessages: 3,
    );

    expect(
      selection.context.messages.map((message) => message.id.value),
      <String>['message_1', 'message_5', 'message_6'],
    );
    expect(selection.latestMessageId, const MessageId('message_6'));
    expect(selection.wasTruncated, isTrue);
  });

  test('missing body and per-message truncation are explicit', () async {
    final selection = await build(
      ThreadFakeCache(
        messages: <dynamic>[threadEnvelope(1), threadEnvelope(2)].cast(),
        bodies: const <String, String>{'message_1': 'abcdefgh'},
      ),
      maxChars: 4,
    );

    expect(selection.context.messages.first.normalizedPlainText, 'abcd');
    expect(selection.context.messages.last.normalizedPlainText, '');
    expect(selection.missingBodyMessageIds, const <MessageId>[
      MessageId('message_2'),
    ]);
  });

  test('empty cached thread fails clearly', () async {
    final result = await ThreadContextBuilder(
      cache: ThreadFakeCache(messages: const []),
    ).build(testThreadId);

    expect(
      (result as DomainFailureResult<ThreadContextSelection>).failure.code,
      'thread_empty',
    );
  });
}
