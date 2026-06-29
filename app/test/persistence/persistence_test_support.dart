import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

const testCodec = MailLocatorCodec();
const testAccountId = AccountId('acct_1');

FolderId inboxFolderId() => testCodec.encodeFolderId(
  const MailFolderLocator(
    accountId: testAccountId,
    encodedPath: 'INBOX',
    pathSeparator: '/',
  ),
);

MessageId messageId(int uid, {int uidValidity = 7}) =>
    testCodec.encodeMessageId(
      MailMessageLocator(
        accountId: testAccountId,
        encodedFolderPath: 'INBOX',
        uidValidity: uidValidity,
        uid: uid,
      ),
    );

MailMessageEnvelope envelope(
  int uid, {
  int uidValidity = 7,
  String threadId = 'thread_1',
}) => MailMessageEnvelope(
  id: messageId(uid, uidValidity: uidValidity),
  accountId: testAccountId,
  folderId: inboxFolderId(),
  threadId: ThreadId(threadId),
  internetMessageId: '<msg-$uid@example.com>',
  references: const <String>['<root@example.com>'],
  subject: 'Subject $uid',
  from: const EmailAddress(
    address: 'sender@example.com',
    displayName: 'Sender',
  ),
  to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
  cc: const <EmailAddress>[EmailAddress(address: 'cc@example.com')],
  sentAt: DateTime.utc(2026, 6, 27).add(Duration(minutes: uid)),
  receivedAt: DateTime.utc(2026, 6, 27).add(Duration(minutes: uid)),
  flags: const <MailFlag>{MailFlag.seen, MailFlag.answered},
  hasAttachments: true,
);

FolderSyncCheckpoint checkpoint(int lastUid, {int uidValidity = 7}) =>
    FolderSyncCheckpoint(
      folderId: inboxFolderId(),
      opaqueCursor: testCodec.encodeCursor(
        FolderSyncCursor(uidValidity: uidValidity, lastUid: lastUid),
      ),
    );

MailAccountConfig accountConfig() => const MailAccountConfig(
  displayName: 'Test User',
  emailAddress: EmailAddress(address: 'user@example.com'),
  imap: MailEndpointConfig(
    host: 'imap.example.com',
    port: 993,
    tlsMode: MailTlsMode.implicitTls,
    username: 'user@example.com',
    credentialRef: CredentialRef('secure_store_imap'),
  ),
  smtp: MailEndpointConfig(
    host: 'smtp.example.com',
    port: 587,
    tlsMode: MailTlsMode.startTls,
    username: 'user@example.com',
    credentialRef: CredentialRef('secure_store_smtp'),
  ),
);
