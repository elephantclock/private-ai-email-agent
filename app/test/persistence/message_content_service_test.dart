import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';

import 'persistence_test_support.dart';

void main() {
  late AppDatabase database;
  late DriftMailCacheRepository cache;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    cache = DriftMailCacheRepository(database);
  });
  tearDown(() => database.close());

  test('online load is cached for a later offline read', () async {
    final provider = _ContentProvider(_content('Fetched body'));
    final service = MessageContentService(provider: provider, cache: cache);

    final online = await service(messageId(1));
    final offline = await service(messageId(1), allowNetwork: false);

    expect(online, isA<DomainSuccess<NormalizedMessageContent>>());
    expect(
      (offline as DomainSuccess<NormalizedMessageContent>)
          .value
          .sanitizedDisplayText,
      'Fetched body',
    );
    expect(provider.contentCalls, 1);
  });

  test('offline cache miss does not call the provider', () async {
    final provider = _ContentProvider(_content('Should not load'));
    final service = MessageContentService(provider: provider, cache: cache);

    final result = await service(messageId(1), allowNetwork: false);

    expect(result, isA<DomainFailureResult<NormalizedMessageContent>>());
    expect(provider.contentCalls, 0);
  });
}

NormalizedMessageContent _content(String text) => NormalizedMessageContent(
  messageId: messageId(1),
  normalizedPlainText: text,
  sanitizedDisplayText: text,
  attachments: const <AttachmentMetadata>[],
);

final class _ContentProvider implements MailProvider {
  _ContentProvider(this.content);

  final NormalizedMessageContent content;
  int contentCalls = 0;

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    contentCalls++;
    return DomainSuccess<NormalizedMessageContent>(content);
  }

  @override
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  ) => throw UnimplementedError();

  @override
  Future<DomainResult<List<MailFolder>>> discoverFolders(AccountId accountId) =>
      throw UnimplementedError();

  @override
  Future<DomainResult<MailSyncBatch>> fetchInitialWindow({
    required AccountId accountId,
    required InitialSyncWindow window,
  }) => throw UnimplementedError();

  @override
  Future<DomainResult<MailSyncBatch>> fetchIncrementalChanges({
    required AccountId accountId,
    required List<FolderSyncCheckpoint> checkpoints,
  }) => throw UnimplementedError();

  @override
  Future<DomainResult<SmtpValidation>> validateSmtpConnection(
    MailEndpointConfig config,
  ) => throw UnimplementedError();
}
