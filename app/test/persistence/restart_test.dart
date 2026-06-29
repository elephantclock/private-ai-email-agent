@TestOn('vm')
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';

import 'persistence_test_support.dart';

/// The only thing that actually proves the P6-T02 criterion "restart preserves
/// cached messages": a real file-backed database, closed and reopened. An
/// in-memory database would pass without proving durability.
void main() {
  test('cached messages and checkpoints survive a database restart', () async {
    final dir = await Directory.systemTemp.createTemp('pea_persist_test');
    final file = File('${dir.path}/cache.sqlite');
    try {
      // Session 1: write and close (flush to disk).
      final db1 = AppDatabase.forTesting(NativeDatabase(file));
      final cache1 = DriftMailCacheRepository(db1);
      await cache1.saveSyncBatch(
        MailSyncBatch(
          messages: <MailMessageEnvelope>[envelope(1), envelope(2)],
          checkpoints: <FolderSyncCheckpoint>[checkpoint(2)],
        ),
      );
      await cache1.cacheMessageContent(
        NormalizedMessageContent(
          messageId: messageId(1),
          normalizedPlainText: 'Offline body',
          sanitizedDisplayText: 'Offline body',
          attachments: const <AttachmentMetadata>[],
        ),
      );
      await db1.close();

      // Session 2: reopen the same file in a fresh instance and read.
      final db2 = AppDatabase.forTesting(NativeDatabase(file));
      final cache2 = DriftMailCacheRepository(db2);
      final thread =
          (await cache2.loadThread(const ThreadId('thread_1'))
                  as DomainSuccess<CachedThread>)
              .value;
      expect(thread.messages, hasLength(2));
      expect(thread.messages.first.subject, 'Subject 1');
      final content =
          (await cache2.loadMessageContent(messageId(1))
                  as DomainSuccess<NormalizedMessageContent>)
              .value;
      expect(content.sanitizedDisplayText, 'Offline body');

      final cursor = await (db2.select(
        db2.syncCheckpoints,
      )..where((t) => t.folderId.equals(inboxFolderId().value))).getSingle();
      expect(cursor.opaqueCursor, 'uidvalidity=7;uid=2');
      await db2.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
