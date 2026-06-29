@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/ai/infrastructure/ai_infrastructure.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';
import 'package:private_email_agent/triage/triage.dart';

void main() {
  final enabled = Platform.environment['PEA_REAL_TRIAGE_IT'] == '1';

  test(
    'real mailbox produces a persisted evidence-backed Needs You list locally',
    () async {
      final environment = Platform.environment;
      final config = _mailConfig(environment);
      final accountId = EnoughMailMailProvider.deriveAccountId(config);
      final accountStore = InMemoryMailAccountConfigStore();
      await accountStore.put(accountId, config);
      final provider = EnoughMailMailProvider(
        credentials: InMemoryMailCredentialResolver(<String, String>{
          'real-triage-imap': _required(
            environment,
            'PEA_REAL_MAILBOX_IMAP_PASSWORD',
          ),
          'real-triage-smtp': _required(
            environment,
            'PEA_REAL_MAILBOX_SMTP_PASSWORD',
          ),
        }),
        accountStore: accountStore,
      );
      final tempDirectory = await Directory.systemTemp.createTemp(
        'pea_real_triage_',
      );
      final client = http.Client();
      final database = AppDatabase.forTesting(
        NativeDatabase(File('${tempDirectory.path}/triage.sqlite')),
      );
      try {
        final cache = DriftMailCacheRepository(database);
        final analyses = DriftAnalysesRepository(database);
        await runZoned(
          () async => _success(
            await MailboxSyncService(provider: provider, cache: cache)(
              accountId,
            ),
            operation: 'mailbox sync',
          ),
          zoneSpecification: _silentPrints,
        );

        final messages = _success(
          await cache.loadAccountMessages(accountId),
          operation: 'load synced messages',
        );
        final recentInbox =
            messages
                .where(
                  (message) =>
                      message.threadId != null && _isInbox(message.folderId),
                )
                .toList()
              ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
        expect(recentInbox, isNotEmpty);

        final contentService = MessageContentService(
          provider: provider,
          cache: cache,
        );
        var cachedBodyCount = 0;
        for (final message in recentInbox.take(12)) {
          final loaded = await runZoned(
            () => contentService(message.id),
            zoneSpecification: _silentPrints,
          );
          if (loaded is DomainSuccess<NormalizedMessageContent>) {
            cachedBodyCount++;
          }
        }
        expect(cachedBodyCount, greaterThan(0));

        final useCase = RefreshTriageUseCaseImpl(
          contextBuilder: TriageContextBuilder(
            cache: cache,
            maxThreads: 5,
            maxMessagesPerThread: 10,
            maxCharsPerMessage: 4000,
          ),
          analyzer: OllamaAiAnalyzer(
            client: client,
            model: 'gpt-oss:20b',
            timeout: const Duration(minutes: 3),
          ),
          analyses: analyses,
        );
        final result = _success(
          await useCase(accountId),
          operation: 'local triage',
        );

        expect(result.items, isNotEmpty);
        expect(result.items.length, lessThanOrEqualTo(7));
        expect(result.items.every((item) => item.evidence.isNotEmpty), isTrue);
        expect(result.provenance.kind, AiProvenanceKind.localAi);
        expect(result.provenance.model, 'gpt-oss:20b');
        expect(result.provenance.includedMessageIds, isNotEmpty);

        final persisted = _success(
          await analyses.loadLatestTriage(accountId),
          operation: 'reload triage',
        );
        expect(persisted.items.length, result.items.length);
        expect(
          persisted.items.every((item) => item.evidence.isNotEmpty),
          isTrue,
        );
      } finally {
        client.close();
        await database.close();
        await tempDirectory.delete(recursive: true);
      }
    },
    skip: enabled
        ? false
        : 'live local-AI smoke: configure real-mailbox.env, start Ollama, '
              'and run `make real-triage-smoke`',
    timeout: const Timeout(Duration(minutes: 10)),
  );
}

const _codec = MailLocatorCodec();

final _silentPrints = ZoneSpecification(print: (self, parent, zone, line) {});

bool _isInbox(FolderId folderId) {
  try {
    return _codec.decodeFolderId(folderId).encodedPath.toUpperCase() == 'INBOX';
  } on MailLocatorFormatException {
    return false;
  }
}

MailAccountConfig _mailConfig(Map<String, String> environment) =>
    MailAccountConfig(
      displayName: 'Real triage smoke test',
      emailAddress: EmailAddress(
        address: _required(environment, 'PEA_REAL_MAILBOX_EMAIL'),
      ),
      imap: MailEndpointConfig(
        host: _required(environment, 'PEA_REAL_MAILBOX_IMAP_HOST'),
        port: _port(environment, 'PEA_REAL_MAILBOX_IMAP_PORT'),
        tlsMode: _tlsMode(environment, 'PEA_REAL_MAILBOX_IMAP_TLS'),
        username: _required(environment, 'PEA_REAL_MAILBOX_IMAP_USERNAME'),
        credentialRef: const CredentialRef('real-triage-imap'),
      ),
      smtp: MailEndpointConfig(
        host: _required(environment, 'PEA_REAL_MAILBOX_SMTP_HOST'),
        port: _port(environment, 'PEA_REAL_MAILBOX_SMTP_PORT'),
        tlsMode: _tlsMode(environment, 'PEA_REAL_MAILBOX_SMTP_TLS'),
        username: _required(environment, 'PEA_REAL_MAILBOX_SMTP_USERNAME'),
        credentialRef: const CredentialRef('real-triage-smtp'),
      ),
    );

String _required(Map<String, String> environment, String name) {
  final value = environment[name]?.trim();
  if (value == null || value.isEmpty) {
    throw StateError('missing required live-triage setting: $name');
  }
  return value;
}

int _port(Map<String, String> environment, String name) {
  final value = int.tryParse(_required(environment, name));
  if (value == null || value < 1 || value > 65535) {
    throw StateError('invalid live-triage port: $name');
  }
  return value;
}

MailTlsMode _tlsMode(Map<String, String> environment, String name) =>
    switch (_required(environment, name)) {
      'implicit' => MailTlsMode.implicitTls,
      'starttls' => MailTlsMode.startTls,
      _ => throw StateError(
        'invalid live-triage TLS mode for $name; use implicit or starttls',
      ),
    };

T _success<T>(DomainResult<T> result, {required String operation}) {
  if (result is DomainSuccess<T>) return result.value;
  final failure = (result as DomainFailureResult<T>).failure;
  fail(
    '$operation failed: category=${failure.category.name}, '
    'code=${failure.code ?? 'none'}, retryable=${failure.retryable}',
  );
}
