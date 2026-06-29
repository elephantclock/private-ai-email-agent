import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

void main() {
  const codec = MailLocatorCodec();

  group('folder id', () {
    test('round-trips account, path, and separator', () {
      const locator = MailFolderLocator(
        accountId: AccountId('acct_1'),
        encodedPath: 'INBOX.Sent',
        pathSeparator: '.',
      );

      final decoded = codec.decodeFolderId(codec.encodeFolderId(locator));

      expect(decoded.accountId, const AccountId('acct_1'));
      expect(decoded.encodedPath, 'INBOX.Sent');
      expect(decoded.pathSeparator, '.');
    });

    test('survives delimiter-shaped path segments', () {
      const locator = MailFolderLocator(
        accountId: AccountId('a:b:c'),
        encodedPath: 'Lists/dev:ops',
        pathSeparator: '/',
      );

      final decoded = codec.decodeFolderId(codec.encodeFolderId(locator));

      expect(decoded.accountId, const AccountId('a:b:c'));
      expect(decoded.encodedPath, 'Lists/dev:ops');
    });

    test('rejects a non-folder id', () {
      expect(
        () => codec.decodeFolderId(const FolderId('not-a-folder')),
        throwsA(isA<MailLocatorFormatException>()),
      );
    });
  });

  group('message id', () {
    test('round-trips coordinates', () {
      const locator = MailMessageLocator(
        accountId: AccountId('acct_1'),
        encodedFolderPath: 'INBOX',
        uidValidity: 7,
        uid: 42,
      );

      final decoded = codec.decodeMessageId(codec.encodeMessageId(locator));

      expect(decoded.accountId, const AccountId('acct_1'));
      expect(decoded.encodedFolderPath, 'INBOX');
      expect(decoded.uidValidity, 7);
      expect(decoded.uid, 42);
    });

    test('rejects non-integer coordinates', () {
      expect(
        () => codec.decodeMessageId(const MessageId('m1:aa:bb:x:y')),
        throwsA(isA<MailLocatorFormatException>()),
      );
    });

    test('rejects a folder id parsed as a message id', () {
      final folderId = codec.encodeFolderId(
        const MailFolderLocator(
          accountId: AccountId('a'),
          encodedPath: 'INBOX',
          pathSeparator: '/',
        ),
      );
      expect(
        () => codec.decodeMessageId(MessageId(folderId.value)),
        throwsA(isA<MailLocatorFormatException>()),
      );
    });
  });

  group('sync cursor', () {
    test('round-trips and matches the documented wire format', () {
      const cursor = FolderSyncCursor(uidValidity: 7, lastUid: 42);

      final encoded = codec.encodeCursor(cursor);
      expect(encoded, 'uidvalidity=7;uid=42');

      final decoded = codec.decodeCursor(encoded);
      expect(decoded.uidValidity, 7);
      expect(decoded.lastUid, 42);
    });

    test('rejects a malformed cursor', () {
      expect(
        () => codec.decodeCursor('uid=42'),
        throwsA(isA<MailLocatorFormatException>()),
      );
    });
  });
}
