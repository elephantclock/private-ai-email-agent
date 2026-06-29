import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

void main() {
  test('MailProvider contract compiles against a fake provider', () async {
    final provider = _FakeMailProvider();
    final accountConfig = _accountConfig();

    final validation = await provider.validateAccountConfiguration(
      accountConfig,
    );
    expect(validation, isA<DomainSuccess<AccountValidation>>());
    expect(
      (validation as DomainSuccess<AccountValidation>).value.folders.single.id,
      const FolderId('folder_inbox'),
    );

    final folders = await provider.discoverFolders(
      const AccountId('account_1'),
    );
    expect((folders as DomainSuccess<List<MailFolder>>).value, hasLength(1));

    final initial = await provider.fetchInitialWindow(
      accountId: const AccountId('account_1'),
      window: const InitialSyncWindow(
        maxAge: Duration(days: 7),
        maxMessages: 500,
      ),
    );
    expect(
      (initial as DomainSuccess<MailSyncBatch>).value.messages,
      hasLength(1),
    );

    final incremental = await provider.fetchIncrementalChanges(
      accountId: const AccountId('account_1'),
      checkpoints: const <FolderSyncCheckpoint>[
        FolderSyncCheckpoint(
          folderId: FolderId('folder_inbox'),
          opaqueCursor: 'uidvalidity=7;uid=42',
        ),
      ],
    );
    expect(
      (incremental as DomainSuccess<MailSyncBatch>).value.checkpoints.single,
      isA<FolderSyncCheckpoint>(),
    );

    final content = await provider.loadMessageContent(
      const MessageId('message_1'),
    );
    expect(
      (content as DomainSuccess<NormalizedMessageContent>)
          .value
          .normalizedPlainText,
      contains('decision'),
    );

    final smtp = await provider.validateSmtpConnection(accountConfig.smtp);
    expect(
      (smtp as DomainSuccess<SmtpValidation>).value.capabilities,
      contains('STARTTLS'),
    );
  });
}

MailAccountConfig _accountConfig() {
  return const MailAccountConfig(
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
}

final class _FakeMailProvider implements MailProvider {
  static const _accountId = AccountId('account_1');
  static const _folderId = FolderId('folder_inbox');
  static const _messageId = MessageId('message_1');

  @override
  Future<DomainResult<List<MailFolder>>> discoverFolders(
    AccountId accountId,
  ) async {
    return const DomainSuccess<List<MailFolder>>(<MailFolder>[_folder]);
  }

  @override
  Future<DomainResult<MailSyncBatch>> fetchIncrementalChanges({
    required AccountId accountId,
    required List<FolderSyncCheckpoint> checkpoints,
  }) async {
    return DomainSuccess<MailSyncBatch>(
      MailSyncBatch(
        messages: const <MailMessageEnvelope>[],
        checkpoints: checkpoints,
      ),
    );
  }

  @override
  Future<DomainResult<MailSyncBatch>> fetchInitialWindow({
    required AccountId accountId,
    required InitialSyncWindow window,
  }) async {
    return DomainSuccess<MailSyncBatch>(
      MailSyncBatch(
        messages: <MailMessageEnvelope>[_message],
        checkpoints: const <FolderSyncCheckpoint>[
          FolderSyncCheckpoint(
            folderId: _folderId,
            opaqueCursor: 'uidvalidity=7;uid=42',
          ),
        ],
      ),
    );
  }

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    return const DomainSuccess<NormalizedMessageContent>(
      NormalizedMessageContent(
        messageId: _messageId,
        normalizedPlainText: 'This thread needs a decision.',
        sanitizedDisplayText: 'This thread needs a decision.',
        attachments: <AttachmentMetadata>[],
      ),
    );
  }

  @override
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  ) async {
    return const DomainSuccess<AccountValidation>(
      AccountValidation(
        accountId: _accountId,
        folders: <MailFolder>[_folder],
        imapCapabilities: <String>['IMAP4rev1'],
        smtpCapabilities: <String>['STARTTLS'],
      ),
    );
  }

  @override
  Future<DomainResult<SmtpValidation>> validateSmtpConnection(
    MailEndpointConfig config,
  ) async {
    return const DomainSuccess<SmtpValidation>(
      SmtpValidation(capabilities: <String>['STARTTLS']),
    );
  }

  static const _folder = MailFolder(
    id: _folderId,
    accountId: _accountId,
    displayName: 'Inbox',
    path: 'INBOX',
    role: MailFolderRole.inbox,
    selectable: true,
  );

  static final _message = MailMessageEnvelope(
    id: _messageId,
    accountId: _accountId,
    folderId: _folderId,
    threadId: const ThreadId('thread_1'),
    internetMessageId: '<message_1@example.com>',
    subject: 'Decision needed',
    from: const EmailAddress(address: 'sender@example.com'),
    to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
    sentAt: DateTime.utc(2026, 6, 26, 8),
    receivedAt: DateTime.utc(2026, 6, 26, 8, 1),
    flags: const <MailFlag>{},
  );
}
