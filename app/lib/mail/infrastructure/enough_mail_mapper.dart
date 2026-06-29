import 'package:enough_mail/enough_mail.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_models.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';

/// Converts `enough_mail` protocol types into project-owned domain models.
///
/// This is the boundary that keeps `enough_mail` (Mailbox, MimeMessage,
/// Capability, MailAddress) from leaking past `app/lib/mail/infrastructure`.
final class EnoughMailMapper {
  const EnoughMailMapper({MailLocatorCodec codec = const MailLocatorCodec()})
    : _codec = codec;

  final MailLocatorCodec _codec;

  /// Sentinel used when a message omits a usable From address. `.invalid` is
  /// reserved by RFC 6761 and can never resolve to a real mailbox.
  static const EmailAddress _unknownSender = EmailAddress(
    address: 'unknown@invalid',
  );

  List<String> capabilityNames(List<Capability>? capabilities) =>
      (capabilities ?? const <Capability>[])
          .map((capability) => capability.name)
          .toList(growable: false);

  MailFolder folderFromMailbox(AccountId accountId, Mailbox mailbox) {
    final locator = MailFolderLocator(
      accountId: accountId,
      encodedPath: mailbox.encodedPath,
      pathSeparator: mailbox.pathSeparator,
    );
    return MailFolder(
      id: _codec.encodeFolderId(locator),
      accountId: accountId,
      displayName: mailbox.name.isNotEmpty ? mailbox.name : mailbox.path,
      path: mailbox.path,
      role: _roleFor(mailbox),
      selectable: !mailbox.isNotSelectable,
    );
  }

  MailFolderRole _roleFor(Mailbox mailbox) {
    if (mailbox.isInbox) {
      return MailFolderRole.inbox;
    }
    if (mailbox.isSent) {
      return MailFolderRole.sent;
    }
    // Fallback for servers that do not advertise the \Sent SPECIAL-USE flag.
    const sentNames = <String>{'sent', 'sent items', 'sent messages'};
    if (sentNames.contains(mailbox.name.toLowerCase())) {
      return MailFolderRole.sent;
    }
    return MailFolderRole.other;
  }

  /// Maps a fetched [message] into a domain envelope, or `null` when the
  /// message lacks a UID (it cannot be addressed later without one).
  MailMessageEnvelope? envelopeFromMime({
    required AccountId accountId,
    required FolderId folderId,
    required String encodedFolderPath,
    required int uidValidity,
    required MimeMessage message,
  }) {
    final uid = message.uid;
    if (uid == null) {
      return null;
    }
    final messageId = _codec.encodeMessageId(
      MailMessageLocator(
        accountId: accountId,
        encodedFolderPath: encodedFolderPath,
        uidValidity: uidValidity,
        uid: uid,
      ),
    );
    final sentAt = message.decodeDate()?.toUtc();
    return MailMessageEnvelope(
      id: messageId,
      accountId: accountId,
      folderId: folderId,
      subject: message.decodeSubject() ?? '',
      from: _firstAddressOrUnknown(message.from ?? _wrapSender(message.sender)),
      to: _addresses(message.to),
      cc: _addresses(message.cc),
      replyTo: _addresses(message.replyTo),
      sentAt: sentAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      // INTERNALDATE is not separately surfaced yet; fall back to the Date
      // header. Recorded as a P3-T05 finding.
      receivedAt: sentAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      flags: _flags(message.flags),
      internetMessageId: message.getHeaderValue('message-id'),
      inReplyTo: message.getHeaderValue('in-reply-to'),
      references: _references(message.getHeaderValue('references')),
      hasAttachments: message.hasAttachments(),
    );
  }

  NormalizedMessageContent contentFromMime(
    MessageId messageId,
    MimeMessage message,
  ) {
    final plain = message.decodeTextPlainPart();
    final html = message.decodeTextHtmlPart();
    final normalized = plain ?? _htmlToText(html) ?? '';
    return NormalizedMessageContent(
      messageId: messageId,
      normalizedPlainText: normalized,
      // Display sanitization beyond plain-text extraction is deferred to the
      // rendering layer; for now the normalized text is the safe display text.
      sanitizedDisplayText: normalized,
      attachments: _attachments(message),
    );
  }

  List<EmailAddress> _addresses(List<MailAddress>? addresses) =>
      (addresses ?? const <MailAddress>[])
          .map(_address)
          .toList(growable: false);

  EmailAddress _address(MailAddress address) {
    final personal = address.personalName;
    return EmailAddress(
      address: address.email,
      displayName: (personal != null && personal.isNotEmpty) ? personal : null,
    );
  }

  EmailAddress _firstAddressOrUnknown(List<MailAddress>? addresses) {
    if (addresses == null ||
        addresses.isEmpty ||
        addresses.first.email.isEmpty) {
      return _unknownSender;
    }
    return _address(addresses.first);
  }

  List<MailAddress>? _wrapSender(MailAddress? sender) =>
      sender == null ? null : <MailAddress>[sender];

  Set<MailFlag> _flags(List<String>? rawFlags) {
    final result = <MailFlag>{};
    for (final flag in rawFlags ?? const <String>[]) {
      switch (flag.toLowerCase()) {
        case r'\seen':
          result.add(MailFlag.seen);
        case r'\answered':
          result.add(MailFlag.answered);
        case r'\flagged':
          result.add(MailFlag.flagged);
        case r'\deleted':
          result.add(MailFlag.deleted);
        case r'\draft':
          result.add(MailFlag.draft);
      }
    }
    return result;
  }

  List<String> _references(String? rawReferences) {
    if (rawReferences == null || rawReferences.trim().isEmpty) {
      return const <String>[];
    }
    return RegExp(r'<[^>]+>')
        .allMatches(rawReferences)
        .map((match) => match.group(0)!)
        .toList(growable: false);
  }

  List<AttachmentMetadata> _attachments(MimeMessage message) {
    final infos = message.findContentInfo(
      disposition: ContentDisposition.attachment,
    );
    return infos
        .map(
          (info) => AttachmentMetadata(
            fileName: (info.fileName?.isNotEmpty ?? false)
                ? info.fileName!
                : 'attachment',
            contentType: info.mediaType?.text ?? 'application/octet-stream',
            sizeBytes: info.size ?? 0,
          ),
        )
        .toList(growable: false);
  }

  String? _htmlToText(String? html) {
    if (html == null) {
      return null;
    }
    return html
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
