import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/draft/draft.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/thread/thread.dart';

import '../thread/thread_test_support.dart';

void main() {
  const me = EmailAddress(address: 'me@example.com');

  DraftContextBuilder builder(ThreadFakeCache cache) => DraftContextBuilder(
    threadContextBuilder: ThreadContextBuilder(cache: cache),
  );

  test('selects the newest sender other than the local identity', () async {
    final cache = ThreadFakeCache(
      messages: <MailMessageEnvelope>[
        _envelope(1, 'first@example.com'),
        _envelope(2, 'latest@example.com'),
        _envelope(3, me.address),
      ],
      bodies: const <String, String>{
        'message_1': 'first',
        'message_2': 'latest',
        'message_3': 'my reply',
      },
    );

    final result = await builder(
      cache,
    ).build(threadId: testThreadId, fromIdentity: me);
    final selection = (result as DomainSuccess<DraftContextSelection>).value;

    expect(selection.replyRecipient.address, 'latest@example.com');
    expect(selection.context.messages, hasLength(3));
  });

  test('fails when the thread has no safe non-user recipient', () async {
    final result = await builder(
      ThreadFakeCache(
        messages: <MailMessageEnvelope>[_envelope(1, me.address)],
        bodies: const <String, String>{'message_1': 'note to self'},
      ),
    ).build(threadId: testThreadId, fromIdentity: me);

    expect(
      (result as DomainFailureResult<DraftContextSelection>).failure.code,
      'draft_recipient_unavailable',
    );
  });
}

MailMessageEnvelope _envelope(int index, String sender) => MailMessageEnvelope(
  id: MessageId('message_$index'),
  accountId: testAccountId,
  folderId: testFolderId,
  threadId: testThreadId,
  subject: 'Subject $index',
  from: EmailAddress(address: sender),
  to: const <EmailAddress>[EmailAddress(address: 'me@example.com')],
  sentAt: DateTime.utc(2026, 6, index),
  receivedAt: DateTime.utc(2026, 6, index),
  flags: const <MailFlag>{},
);
