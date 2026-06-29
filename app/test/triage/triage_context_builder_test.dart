import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/triage/triage.dart';

import 'triage_test_support.dart';

void main() {
  DateTime now() => DateTime.utc(2026, 6, 28, 12);

  TriageContextBuilder builder(FakeMailCache cache, {int maxChars = 4000}) =>
      TriageContextBuilder(
        cache: cache,
        clock: now,
        maxCharsPerMessage: maxChars,
      );

  Future<List<AiThreadContext>> run(TriageContextBuilder b) async =>
      (await b.build(triageAccountId) as DomainSuccess<List<AiThreadContext>>)
          .value;

  test('includes only recent inbox-shaped threads', () async {
    final cache = FakeMailCache(
      messages: <MailMessageEnvelope>[
        env(
          path: 'INBOX',
          uid: 1,
          thread: 't_inbox',
          sentAt: DateTime.utc(2026, 6, 27),
        ),
        env(
          path: 'Sent',
          uid: 2,
          thread: 't_sent',
          sentAt: DateTime.utc(2026, 6, 27),
        ),
        env(
          path: 'INBOX',
          uid: 3,
          thread: 't_old',
          sentAt: DateTime.utc(2026, 6, 1),
        ),
      ],
      bodies: <String, String>{msgId('INBOX', 1).value: 'recent inbox body'},
    );

    final contexts = await run(builder(cache));

    expect(contexts.map((c) => c.threadId.value), <String>['t_inbox']);
    expect(
      contexts.single.messages.single.normalizedPlainText,
      'recent inbox body',
    );
  });

  test(
    'excludes Sent/Trash messages from an eligible thread context',
    () async {
      final cache = FakeMailCache(
        messages: <MailMessageEnvelope>[
          env(
            path: 'INBOX',
            uid: 1,
            thread: 't',
            sentAt: DateTime.utc(2026, 6, 27, 9),
          ),
          env(
            path: 'Trash',
            uid: 2,
            thread: 't',
            sentAt: DateTime.utc(2026, 6, 27, 10),
          ),
          env(
            path: 'Sent',
            uid: 3,
            thread: 't',
            sentAt: DateTime.utc(2026, 6, 27, 11),
          ),
        ],
      );

      final contexts = await run(builder(cache));
      final ids = contexts.single.messages.map((m) => m.id.value).toList();
      expect(ids, <String>[msgId('INBOX', 1).value]);
    },
  );

  test(
    'orders threads by most recent activity and messages by sentAt',
    () async {
      final cache = FakeMailCache(
        messages: <MailMessageEnvelope>[
          env(
            path: 'INBOX',
            uid: 1,
            thread: 't_a',
            sentAt: DateTime.utc(2026, 6, 24),
          ),
          env(
            path: 'INBOX',
            uid: 2,
            thread: 't_b',
            sentAt: DateTime.utc(2026, 6, 27),
          ),
          env(
            path: 'INBOX',
            uid: 3,
            thread: 't_a',
            sentAt: DateTime.utc(2026, 6, 26),
          ),
        ],
      );

      final contexts = await run(builder(cache));
      // t_a's latest (26th) is older than t_b (27th) -> t_b first.
      expect(contexts.map((c) => c.threadId.value), <String>['t_b', 't_a']);
      // t_a messages ordered by sentAt ascending.
      expect(contexts.last.messages.map((m) => m.id.value), <String>[
        msgId('INBOX', 1).value,
        msgId('INBOX', 3).value,
      ]);
    },
  );

  test('truncates body text to the per-message limit', () async {
    final cache = FakeMailCache(
      messages: <MailMessageEnvelope>[
        env(
          path: 'INBOX',
          uid: 1,
          thread: 't',
          sentAt: DateTime.utc(2026, 6, 27),
        ),
      ],
      bodies: <String, String>{msgId('INBOX', 1).value: 'x' * 100},
    );

    final contexts = await run(builder(cache, maxChars: 10));
    expect(contexts.single.messages.single.normalizedPlainText, 'x' * 10);
  });

  test('uncached body falls back to empty text (no failure)', () async {
    final cache = FakeMailCache(
      messages: <MailMessageEnvelope>[
        env(
          path: 'INBOX',
          uid: 1,
          thread: 't',
          sentAt: DateTime.utc(2026, 6, 27),
        ),
      ],
    );
    final contexts = await run(builder(cache));
    expect(contexts.single.messages.single.normalizedPlainText, '');
  });

  test('human/conversation threads outrank newer automated notifications, '
      'and duplicate notifications are collapsed', () async {
    final cache = FakeMailCache(
      messages: <MailMessageEnvelope>[
        // Three identical, newer automated notifications.
        env(
          path: 'INBOX',
          uid: 1,
          thread: 'reg_a',
          sentAt: DateTime.utc(2026, 6, 28, 9),
          subject: 'New content provider registration',
          from: 'noreply@example.com',
        ),
        env(
          path: 'INBOX',
          uid: 2,
          thread: 'reg_b',
          sentAt: DateTime.utc(2026, 6, 28, 10),
          subject: 'New content provider registration',
          from: 'noreply@example.com',
        ),
        env(
          path: 'INBOX',
          uid: 3,
          thread: 'reg_c',
          sentAt: DateTime.utc(2026, 6, 28, 11),
          subject: 'New content provider registration',
          from: 'noreply@example.com',
        ),
        // One older human thread.
        env(
          path: 'INBOX',
          uid: 4,
          thread: 'human',
          sentAt: DateTime.utc(2026, 6, 27),
          subject: 'Partnership opportunity',
          from: 'alice@partner.com',
        ),
      ],
    );
    final contexts = await run(
      TriageContextBuilder(cache: cache, clock: now, maxThreads: 2),
    );
    final ids = contexts.map((c) => c.threadId.value).toList();

    // Human thread is selected despite being older; the three identical
    // notifications collapse to at most one slot.
    expect(ids.first, 'human');
    expect(ids.where((id) => id.startsWith('reg_')).length, 1);
    expect(ids.length, 2);
  });
}
