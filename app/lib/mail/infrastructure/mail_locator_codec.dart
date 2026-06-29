import 'dart:convert';

import 'package:private_email_agent/core/domain/domain.dart';

/// Thrown when an opaque id or cursor cannot be decoded back into a locator.
final class MailLocatorFormatException implements Exception {
  const MailLocatorFormatException(this.message);

  final String message;

  @override
  String toString() => 'MailLocatorFormatException: $message';
}

/// Identifies an IMAP mailbox within an account.
final class MailFolderLocator {
  const MailFolderLocator({
    required this.accountId,
    required this.encodedPath,
    required this.pathSeparator,
  });

  final AccountId accountId;

  /// The server's modified-UTF7 encoded mailbox path (as used on the wire).
  final String encodedPath;
  final String pathSeparator;
}

/// Identifies a single message by its stable IMAP coordinates.
final class MailMessageLocator {
  const MailMessageLocator({
    required this.accountId,
    required this.encodedFolderPath,
    required this.uidValidity,
    required this.uid,
  });

  final AccountId accountId;
  final String encodedFolderPath;
  final int uidValidity;
  final int uid;
}

/// Decoded form of a [FolderSyncCheckpoint] opaque cursor.
final class FolderSyncCursor {
  const FolderSyncCursor({required this.uidValidity, required this.lastUid});

  final int uidValidity;
  final int lastUid;
}

/// Translates between `enough_mail` IMAP coordinates and the project's opaque
/// domain ids/cursors.
///
/// This is the *only* place that knows the internal layout of [FolderId] and
/// [MessageId] values, and of the [FolderSyncCheckpoint] cursor string. Keeping
/// it isolated means the encoding can change (e.g. when P6 persistence revisits
/// UID/UIDVALIDITY stability) without touching call sites. Consumers continue
/// to treat the ids as fully opaque.
final class MailLocatorCodec {
  const MailLocatorCodec();

  static const String _folderPrefix = 'f1';
  static const String _messagePrefix = 'm1';

  String _encode(String raw) => base64Url.encode(utf8.encode(raw));

  String _decode(String value) {
    try {
      return utf8.decode(base64Url.decode(value));
    } on FormatException catch (error) {
      throw MailLocatorFormatException(
        'invalid base64 segment: ${error.message}',
      );
    }
  }

  // ---- Folder ids -------------------------------------------------------

  FolderId encodeFolderId(MailFolderLocator locator) {
    final parts = <String>[
      _folderPrefix,
      _encode(locator.accountId.value),
      _encode(locator.encodedPath),
      _encode(locator.pathSeparator),
    ];
    return FolderId(parts.join(':'));
  }

  MailFolderLocator decodeFolderId(FolderId id) {
    final parts = id.value.split(':');
    if (parts.length != 4 || parts.first != _folderPrefix) {
      throw MailLocatorFormatException('not a folder id: ${id.value}');
    }
    return MailFolderLocator(
      accountId: AccountId(_decode(parts[1])),
      encodedPath: _decode(parts[2]),
      pathSeparator: _decode(parts[3]),
    );
  }

  // ---- Message ids ------------------------------------------------------

  MessageId encodeMessageId(MailMessageLocator locator) {
    final parts = <String>[
      _messagePrefix,
      _encode(locator.accountId.value),
      _encode(locator.encodedFolderPath),
      locator.uidValidity.toString(),
      locator.uid.toString(),
    ];
    return MessageId(parts.join(':'));
  }

  MailMessageLocator decodeMessageId(MessageId id) {
    final parts = id.value.split(':');
    if (parts.length != 5 || parts.first != _messagePrefix) {
      throw MailLocatorFormatException('not a message id: ${id.value}');
    }
    final uidValidity = int.tryParse(parts[3]);
    final uid = int.tryParse(parts[4]);
    if (uidValidity == null || uid == null) {
      throw MailLocatorFormatException(
        'non-integer uid coordinates: ${id.value}',
      );
    }
    return MailMessageLocator(
      accountId: AccountId(_decode(parts[1])),
      encodedFolderPath: _decode(parts[2]),
      uidValidity: uidValidity,
      uid: uid,
    );
  }

  // ---- Sync cursors -----------------------------------------------------

  String encodeCursor(FolderSyncCursor cursor) =>
      'uidvalidity=${cursor.uidValidity};uid=${cursor.lastUid}';

  FolderSyncCursor decodeCursor(String cursor) {
    final match = RegExp(r'^uidvalidity=(\d+);uid=(\d+)$').firstMatch(cursor);
    if (match == null) {
      throw MailLocatorFormatException('invalid sync cursor: $cursor');
    }
    return FolderSyncCursor(
      uidValidity: int.parse(match.group(1)!),
      lastUid: int.parse(match.group(2)!),
    );
  }
}
