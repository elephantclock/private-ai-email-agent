import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';

/// Converts between Drift rows/companions and project domain models.
///
/// This is the persistence boundary: no Drift-generated type escapes into the
/// domain/application layers (same discipline as the mail-infrastructure
/// mappers). `uid`/`uidValidity` are decoded from the opaque [MessageId] via
/// [MailLocatorCodec] so they can be stored as first-class columns.
final class CacheMappers {
  const CacheMappers({MailLocatorCodec codec = const MailLocatorCodec()})
    : _codec = codec;

  final MailLocatorCodec _codec;

  // ---- Messages ---------------------------------------------------------

  MessagesCompanion messageToRow(MailMessageEnvelope e) {
    final locator = _codec.decodeMessageId(e.id);
    final folder = _codec.decodeFolderId(e.folderId);
    if (locator.accountId != e.accountId || folder.accountId != e.accountId) {
      throw StateError('message locator account does not match envelope');
    }
    if (locator.encodedFolderPath != folder.encodedPath) {
      throw StateError('message locator folder does not match envelope');
    }
    return MessagesCompanion.insert(
      id: e.id.value,
      accountId: e.accountId.value,
      folderId: e.folderId.value,
      uid: locator.uid,
      uidValidity: locator.uidValidity,
      threadId: Value(e.threadId?.value),
      internetMessageId: Value(e.internetMessageId),
      inReplyTo: Value(e.inReplyTo),
      subject: e.subject,
      fromAddress: e.from.address,
      fromDisplayName: Value(e.from.displayName),
      toRecipientsJson: _encodeAddresses(e.to),
      ccJson: _encodeAddresses(e.cc),
      replyToJson: _encodeAddresses(e.replyTo),
      referencesJson: jsonEncode(e.references),
      flagsJson: jsonEncode(e.flags.map((f) => f.name).toList()),
      sentAt: e.sentAt,
      receivedAt: e.receivedAt,
      hasAttachments: e.hasAttachments,
    );
  }

  MailMessageEnvelope messageFromRow(Message r) => MailMessageEnvelope(
    id: MessageId(r.id),
    accountId: AccountId(r.accountId),
    folderId: FolderId(r.folderId),
    threadId: r.threadId == null ? null : ThreadId(r.threadId!),
    internetMessageId: r.internetMessageId,
    inReplyTo: r.inReplyTo,
    references: _decodeStrings(r.referencesJson),
    subject: r.subject,
    from: EmailAddress(address: r.fromAddress, displayName: r.fromDisplayName),
    to: _decodeAddresses(r.toRecipientsJson),
    cc: _decodeAddresses(r.ccJson),
    replyTo: _decodeAddresses(r.replyToJson),
    sentAt: r.sentAt,
    receivedAt: r.receivedAt,
    flags: _decodeFlags(r.flagsJson),
    hasAttachments: r.hasAttachments,
  );

  // ---- Message content --------------------------------------------------

  MessageContentsCompanion contentToRow(NormalizedMessageContent c) =>
      MessageContentsCompanion.insert(
        messageId: c.messageId.value,
        normalizedPlainText: c.normalizedPlainText,
        sanitizedDisplayText: c.sanitizedDisplayText,
        attachmentsJson: _encodeAttachments(c.attachments),
      );

  NormalizedMessageContent contentFromRow(MessageContent r) =>
      NormalizedMessageContent(
        messageId: MessageId(r.messageId),
        normalizedPlainText: r.normalizedPlainText,
        sanitizedDisplayText: r.sanitizedDisplayText,
        attachments: _decodeAttachments(r.attachmentsJson),
      );

  // ---- Sync checkpoints -------------------------------------------------

  SyncCheckpointsCompanion checkpointToRow(FolderSyncCheckpoint c) {
    // The account id is encoded inside the FolderId, so checkpoints don't need
    // to carry it separately.
    final accountId = _codec.decodeFolderId(c.folderId).accountId;
    return SyncCheckpointsCompanion.insert(
      folderId: c.folderId.value,
      accountId: accountId.value,
      opaqueCursor: c.opaqueCursor,
    );
  }

  FolderSyncCheckpoint checkpointFromRow(SyncCheckpoint r) =>
      FolderSyncCheckpoint(
        folderId: FolderId(r.folderId),
        opaqueCursor: r.opaqueCursor,
      );

  // ---- Account record ---------------------------------------------------

  AccountsCompanion accountToRow(AccountRecord a) => AccountsCompanion.insert(
    id: a.id.value,
    displayName: a.displayName,
    emailAddress: a.emailAddress.address,
    emailDisplayName: Value(a.emailAddress.displayName),
    createdAt: a.createdAt,
  );

  AccountRecord accountFromRow(Account r) => AccountRecord(
    id: AccountId(r.id),
    displayName: r.displayName,
    emailAddress: EmailAddress(
      address: r.emailAddress,
      displayName: r.emailDisplayName,
    ),
    createdAt: r.createdAt,
  );

  // ---- Account config ---------------------------------------------------

  AccountConfigsCompanion configToRow(AccountId id, MailAccountConfig c) =>
      AccountConfigsCompanion.insert(
        accountId: id.value,
        displayName: c.displayName,
        emailAddress: c.emailAddress.address,
        emailDisplayName: Value(c.emailAddress.displayName),
        imapHost: c.imap.host,
        imapPort: c.imap.port,
        imapTlsMode: c.imap.tlsMode.name,
        imapUsername: c.imap.username,
        imapCredentialRef: c.imap.credentialRef.value,
        smtpHost: c.smtp.host,
        smtpPort: c.smtp.port,
        smtpTlsMode: c.smtp.tlsMode.name,
        smtpUsername: c.smtp.username,
        smtpCredentialRef: c.smtp.credentialRef.value,
      );

  MailAccountConfig configFromRow(AccountConfig r) => MailAccountConfig(
    displayName: r.displayName,
    emailAddress: EmailAddress(
      address: r.emailAddress,
      displayName: r.emailDisplayName,
    ),
    imap: MailEndpointConfig(
      host: r.imapHost,
      port: r.imapPort,
      tlsMode: MailTlsMode.values.byName(r.imapTlsMode),
      username: r.imapUsername,
      credentialRef: CredentialRef(r.imapCredentialRef),
    ),
    smtp: MailEndpointConfig(
      host: r.smtpHost,
      port: r.smtpPort,
      tlsMode: MailTlsMode.values.byName(r.smtpTlsMode),
      username: r.smtpUsername,
      credentialRef: CredentialRef(r.smtpCredentialRef),
    ),
  );

  // ---- JSON helpers -----------------------------------------------------

  String _encodeAddresses(List<EmailAddress> addresses) => jsonEncode(
    addresses
        .map(
          (a) => <String, Object?>{
            'address': a.address,
            if (a.displayName != null) 'displayName': a.displayName,
          },
        )
        .toList(),
  );

  List<EmailAddress> _decodeAddresses(String json) =>
      (jsonDecode(json) as List<Object?>)
          .map((e) => e! as Map<String, Object?>)
          .map(
            (m) => EmailAddress(
              address: m['address']! as String,
              displayName: m['displayName'] as String?,
            ),
          )
          .toList(growable: false);

  List<String> _decodeStrings(String json) =>
      (jsonDecode(json) as List<Object?>).cast<String>();

  Set<MailFlag> _decodeFlags(String json) => (jsonDecode(json) as List<Object?>)
      .cast<String>()
      .map(MailFlag.values.byName)
      .toSet();

  String _encodeAttachments(List<AttachmentMetadata> attachments) => jsonEncode(
    attachments
        .map(
          (a) => <String, Object?>{
            'fileName': a.fileName,
            'contentType': a.contentType,
            'sizeBytes': a.sizeBytes,
          },
        )
        .toList(),
  );

  List<AttachmentMetadata> _decodeAttachments(String json) =>
      (jsonDecode(json) as List<Object?>)
          .map((e) => e! as Map<String, Object?>)
          .map(
            (m) => AttachmentMetadata(
              fileName: m['fileName']! as String,
              contentType: m['contentType']! as String,
              sizeBytes: m['sizeBytes']! as int,
            ),
          )
          .toList(growable: false);
}
