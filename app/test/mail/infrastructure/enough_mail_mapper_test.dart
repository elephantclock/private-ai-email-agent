import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/enough_mail_mapper.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

void main() {
  const mapper = EnoughMailMapper();
  const codec = MailLocatorCodec();
  const accountId = AccountId('acct_1');

  Mailbox mailbox({
    required String name,
    required List<MailboxFlag> flags,
    String? path,
  }) {
    return Mailbox(
      encodedName: name,
      encodedPath: path ?? name,
      flags: List<MailboxFlag>.of(flags),
      pathSeparator: '/',
    );
  }

  group('folderFromMailbox', () {
    test('detects the inbox by flag', () {
      final folder = mapper.folderFromMailbox(
        accountId,
        mailbox(name: 'INBOX', flags: const <MailboxFlag>[]),
      );
      expect(folder.role, MailFolderRole.inbox);
      expect(folder.selectable, isTrue);
    });

    test('detects the sent folder by SPECIAL-USE flag', () {
      final folder = mapper.folderFromMailbox(
        accountId,
        mailbox(name: 'Outbox', flags: const <MailboxFlag>[MailboxFlag.sent]),
      );
      expect(folder.role, MailFolderRole.sent);
    });

    test('falls back to a name heuristic for sent folders', () {
      final folder = mapper.folderFromMailbox(
        accountId,
        mailbox(name: 'Sent Items', flags: const <MailboxFlag>[]),
      );
      expect(folder.role, MailFolderRole.sent);
    });

    test('marks \\NoSelect mailboxes unselectable', () {
      final folder = mapper.folderFromMailbox(
        accountId,
        mailbox(
          name: 'Archives',
          flags: const <MailboxFlag>[MailboxFlag.noSelect],
        ),
      );
      expect(folder.selectable, isFalse);
      expect(folder.role, MailFolderRole.other);
    });

    test('encodes a decodable folder id', () {
      final folder = mapper.folderFromMailbox(
        accountId,
        mailbox(name: 'Work', flags: const <MailboxFlag>[]),
      );
      final decoded = codec.decodeFolderId(folder.id);
      expect(decoded.accountId, accountId);
      expect(decoded.encodedPath, 'Work');
    });
  });

  group('envelopeFromMime', () {
    MimeMessage parsed() {
      final raw = <String>[
        'From: Alice Example <alice@example.com>',
        'To: Bob <bob@example.com>, carol@example.com',
        'Cc: dave@example.com',
        'Reply-To: alice-list@example.com',
        'Subject: =?utf-8?q?Decision_needed?=',
        'Date: Fri, 26 Jun 2026 08:00:00 +0000',
        'Message-ID: <msg-1@example.com>',
        'In-Reply-To: <prev@example.com>',
        'References: <a@example.com> <b@example.com>',
        'Content-Type: text/plain; charset=utf-8',
        '',
        'Body text here.',
      ].join('\r\n');
      final message = MimeMessage.parseFromText(raw)
        ..uid = 42
        ..flags = <String>[r'\Seen', r'\Answered'];
      return message;
    }

    test('maps headers, recipients, flags, and references', () {
      final envelope = mapper.envelopeFromMime(
        accountId: accountId,
        folderId: const FolderId('folder_inbox'),
        encodedFolderPath: 'INBOX',
        uidValidity: 7,
        message: parsed(),
      )!;

      expect(envelope.subject, 'Decision needed');
      expect(envelope.from.address, 'alice@example.com');
      expect(envelope.from.displayName, 'Alice Example');
      expect(envelope.to.map((a) => a.address), <String>[
        'bob@example.com',
        'carol@example.com',
      ]);
      expect(envelope.cc.single.address, 'dave@example.com');
      expect(envelope.replyTo.single.address, 'alice-list@example.com');
      expect(envelope.internetMessageId, '<msg-1@example.com>');
      expect(envelope.inReplyTo, '<prev@example.com>');
      expect(envelope.references, <String>[
        '<a@example.com>',
        '<b@example.com>',
      ]);
      expect(
        envelope.flags,
        containsAll(<MailFlag>{MailFlag.seen, MailFlag.answered}),
      );
      expect(envelope.sentAt, DateTime.utc(2026, 6, 26, 8));
    });

    test('embeds decodable UID coordinates in the message id', () {
      final envelope = mapper.envelopeFromMime(
        accountId: accountId,
        folderId: const FolderId('folder_inbox'),
        encodedFolderPath: 'INBOX',
        uidValidity: 7,
        message: parsed(),
      )!;

      final locator = codec.decodeMessageId(envelope.id);
      expect(locator.uid, 42);
      expect(locator.uidValidity, 7);
      expect(locator.encodedFolderPath, 'INBOX');
    });

    test('returns null when the message has no UID', () {
      final message = MimeMessage.parseFromText('Subject: x\r\n\r\nbody');
      final envelope = mapper.envelopeFromMime(
        accountId: accountId,
        folderId: const FolderId('folder_inbox'),
        encodedFolderPath: 'INBOX',
        uidValidity: 7,
        message: message,
      );
      expect(envelope, isNull);
    });

    test('uses the RFC 6761 sentinel when From is missing', () {
      final message = MimeMessage.parseFromText('Subject: x\r\n\r\nbody')
        ..uid = 5;
      final envelope = mapper.envelopeFromMime(
        accountId: accountId,
        folderId: const FolderId('folder_inbox'),
        encodedFolderPath: 'INBOX',
        uidValidity: 7,
        message: message,
      )!;
      expect(envelope.from.address, 'unknown@invalid');
    });
  });

  group('contentFromMime', () {
    test('extracts plain-text body', () {
      final message = MimeMessage.parseFromText(
        <String>[
          'Subject: Hi',
          'Content-Type: text/plain; charset=utf-8',
          '',
          'Hello body.',
        ].join('\r\n'),
      );
      final content = mapper.contentFromMime(const MessageId('m1'), message);
      expect(content.normalizedPlainText.trim(), 'Hello body.');
    });
  });
}
