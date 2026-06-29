import 'package:private_email_agent/core/domain/domain.dart';

enum MailTlsMode { implicitTls, startTls }

enum MailFolderRole { inbox, sent, other }

enum MailRecipientKind { to, cc, bcc }

enum MailFlag { seen, answered, flagged, deleted, draft }

final class CredentialRef {
  const CredentialRef(this.value) : assert(value.length > 0);

  final String value;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CredentialRef && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;
}

final class EmailAddress {
  const EmailAddress({required this.address, this.displayName})
    : assert(address.length > 0);

  final String address;
  final String? displayName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EmailAddress &&
            other.address == address &&
            other.displayName == displayName;
  }

  @override
  int get hashCode => Object.hash(address, displayName);
}

final class MailEndpointConfig {
  const MailEndpointConfig({
    required this.host,
    required this.port,
    required this.tlsMode,
    required this.username,
    required this.credentialRef,
  }) : assert(host.length > 0),
       assert(port > 0),
       assert(port <= 65535),
       assert(username.length > 0);

  final String host;
  final int port;
  final MailTlsMode tlsMode;
  final String username;
  final CredentialRef credentialRef;
}

final class MailAccountConfig {
  const MailAccountConfig({
    required this.displayName,
    required this.emailAddress,
    required this.imap,
    required this.smtp,
  }) : assert(displayName.length > 0);

  final String displayName;
  final EmailAddress emailAddress;
  final MailEndpointConfig imap;
  final MailEndpointConfig smtp;
}

final class AccountValidation {
  const AccountValidation({
    required this.accountId,
    required this.folders,
    required this.imapCapabilities,
    required this.smtpCapabilities,
  });

  final AccountId accountId;
  final List<MailFolder> folders;
  final List<String> imapCapabilities;
  final List<String> smtpCapabilities;
}

final class SmtpValidation {
  const SmtpValidation({required this.capabilities});

  final List<String> capabilities;
}

final class MailFolder {
  const MailFolder({
    required this.id,
    required this.accountId,
    required this.displayName,
    required this.path,
    required this.role,
    required this.selectable,
  }) : assert(displayName.length > 0),
       assert(path.length > 0);

  final FolderId id;
  final AccountId accountId;
  final String displayName;
  final String path;
  final MailFolderRole role;
  final bool selectable;
}

final class InitialSyncWindow {
  const InitialSyncWindow({required this.maxAge, required this.maxMessages})
    : assert(maxMessages > 0);

  final Duration maxAge;
  final int maxMessages;
}

final class FolderSyncCheckpoint {
  const FolderSyncCheckpoint({
    required this.folderId,
    required this.opaqueCursor,
  }) : assert(opaqueCursor.length > 0);

  final FolderId folderId;
  final String opaqueCursor;
}

final class MailSyncBatch {
  const MailSyncBatch({
    required this.messages,
    required this.checkpoints,
    this.deletedMessageIds = const <MessageId>[],
    this.partialFailures = const <DomainFailure>[],
  });

  final List<MailMessageEnvelope> messages;
  final List<FolderSyncCheckpoint> checkpoints;
  final List<MessageId> deletedMessageIds;
  final List<DomainFailure> partialFailures;
}

final class MailMessageEnvelope {
  const MailMessageEnvelope({
    required this.id,
    required this.accountId,
    required this.folderId,
    required this.subject,
    required this.from,
    required this.to,
    required this.sentAt,
    required this.receivedAt,
    required this.flags,
    this.threadId,
    this.internetMessageId,
    this.references = const <String>[],
    this.inReplyTo,
    this.cc = const <EmailAddress>[],
    this.replyTo = const <EmailAddress>[],
    this.hasAttachments = false,
  });

  final MessageId id;
  final AccountId accountId;
  final FolderId folderId;
  final ThreadId? threadId;
  final String? internetMessageId;
  final List<String> references;
  final String? inReplyTo;
  final String subject;
  final EmailAddress from;
  final List<EmailAddress> to;
  final List<EmailAddress> cc;
  final List<EmailAddress> replyTo;
  final DateTime sentAt;
  final DateTime receivedAt;
  final Set<MailFlag> flags;
  final bool hasAttachments;
}

final class MailRecipient {
  const MailRecipient({required this.kind, required this.address});

  final MailRecipientKind kind;
  final EmailAddress address;
}

final class AttachmentMetadata {
  const AttachmentMetadata({
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
  }) : assert(fileName.length > 0),
       assert(contentType.length > 0),
       assert(sizeBytes >= 0);

  final String fileName;
  final String contentType;
  final int sizeBytes;
}

final class NormalizedMessageContent {
  const NormalizedMessageContent({
    required this.messageId,
    required this.normalizedPlainText,
    required this.sanitizedDisplayText,
    required this.attachments,
  });

  final MessageId messageId;
  final String normalizedPlainText;
  final String sanitizedDisplayText;
  final List<AttachmentMetadata> attachments;
}
