@TestOn('vm')
library;

import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';

/// ADR 0004 Layer 3 — realistic local interoperability against the pinned
/// Docker Mailserver.
///
/// OPT-IN ONLY. Skipped unless `PEA_MAIL_IT=1` is set, so ordinary
/// `flutter test` stays fast and Docker-free. To run:
///
/// ```bash
/// make mailserver-up && make mailserver-setup
/// cd app && PEA_MAIL_IT=1 flutter test \
///   test/mail/infrastructure/enough_mail_provider_integration_test.dart
/// ```
///
/// This layer is explicitly NOT authoritative for the SMTP no-send invariant
/// (ADR 0004 reserves that for the Layer 2 counting fixture). Seeding here uses
/// IMAP `APPEND`, never SMTP submission.
void main() {
  final enabled = Platform.environment['PEA_MAIL_IT'] == '1';

  const username = 'user@local.test';
  const password = 'local-test-password';
  const credentialRef = 'local-imap';

  // The local self-signed certificate requires the test-only TLS policy.
  const tlsPolicy = MailTlsPolicy.allowInvalidCertificates();

  MailEndpointConfig imapImplicit() => const MailEndpointConfig(
    host: '127.0.0.1',
    port: 10993,
    tlsMode: MailTlsMode.implicitTls,
    username: username,
    credentialRef: CredentialRef(credentialRef),
  );

  MailEndpointConfig imapStartTls() => const MailEndpointConfig(
    host: '127.0.0.1',
    port: 10143,
    tlsMode: MailTlsMode.startTls,
    username: username,
    credentialRef: CredentialRef(credentialRef),
  );

  // Implicit-TLS submissions (SMTPS) on 465. enough_mail 2.1.7 only honours the
  // bad-certificate callback on the *implicit* TLS connect path, so the local
  // self-signed cert can only be accepted over SMTPS, not STARTTLS submission.
  // See the STARTTLS limitation test below.
  MailEndpointConfig smtpImplicit() => const MailEndpointConfig(
    host: '127.0.0.1',
    port: 10465,
    tlsMode: MailTlsMode.implicitTls,
    username: username,
    credentialRef: CredentialRef(credentialRef),
  );

  MailAccountConfig accountConfig() => MailAccountConfig(
    displayName: 'Local Test',
    emailAddress: const EmailAddress(address: username),
    imap: imapImplicit(),
    smtp: smtpImplicit(),
  );

  EnoughMailMailProvider buildProvider(MailAccountConfig config) {
    final store = InMemoryMailAccountConfigStore()
      ..put(EnoughMailMailProvider.deriveAccountId(config), config);
    return EnoughMailMailProvider(
      credentials: InMemoryMailCredentialResolver(const <String, String>{
        credentialRef: password,
      }),
      accountStore: store,
      tlsPolicy: tlsPolicy,
    );
  }

  /// Seeds one synthetic message into INBOX via IMAP APPEND (not SMTP).
  Future<void> seedInbox() async {
    final raw = await File(
      '../test_resources/mail/raw/plain-text__basic.eml',
    ).readAsString();
    final client = ImapClient(
      isLogEnabled: false,
      onBadCertificate: tlsPolicy.onBadCertificate,
    );
    await client.connectToServer('127.0.0.1', 10993, isSecure: true);
    await client.login(username, password);
    await client.appendMessageText(raw, targetMailboxPath: 'INBOX');
    await client.logout();
  }

  group(
    'EnoughMailMailProvider against the local Docker mailserver',
    () {
      setUpAll(seedInbox);

      test(
        'validates an account over implicit TLS and discovers the inbox',
        () async {
          final config = accountConfig();
          final result = await buildProvider(
            config,
          ).validateAccountConfiguration(config);

          final validation = (result as DomainSuccess<AccountValidation>).value;
          expect(validation.imapCapabilities, isNotEmpty);
          expect(
            validation.folders.where((f) => f.role == MailFolderRole.inbox),
            isNotEmpty,
          );
          expect(validation.smtpCapabilities, isNotEmpty);
        },
      );

      test(
        'STARTTLS IMAP upgrade rejects the self-signed cert (enough_mail 2.1.7 '
        'limitation: bad-cert callback is ignored on the upgrade path)',
        () async {
          // Documents the interoperability finding: enough_mail honours
          // onBadCertificate only on implicit-TLS connect, not the STARTTLS
          // upgrade. Strict rejection is correct for production; it only blocks
          // the local self-signed STARTTLS path.
          final config = MailAccountConfig(
            displayName: 'Local Test',
            emailAddress: const EmailAddress(address: username),
            imap: imapStartTls(),
            smtp: smtpImplicit(),
          );
          final result = await buildProvider(
            config,
          ).validateAccountConfiguration(config);
          final failure =
              (result as DomainFailureResult<AccountValidation>).failure;
          expect(failure.category, FailureCategory.tls);
        },
      );

      test(
        'discovers folders and identifies inbox + sent by SPECIAL-USE',
        () async {
          final config = accountConfig();
          final result = await buildProvider(
            config,
          ).discoverFolders(EnoughMailMailProvider.deriveAccountId(config));
          final folders = (result as DomainSuccess<List<MailFolder>>).value;
          expect(folders.map((f) => f.path), contains('INBOX'));
          // DMS/Dovecot advertises the \Sent SPECIAL-USE flag via
          // listMailboxes(recursive: true), so role detection resolves it
          // without falling back to the name heuristic.
          expect(folders.any((f) => f.role == MailFolderRole.inbox), isTrue);
          expect(folders.any((f) => f.role == MailFolderRole.sent), isTrue);
        },
      );

      test('validates SMTP capabilities without sending', () async {
        final config = accountConfig();
        final result = await buildProvider(
          config,
        ).validateSmtpConnection(config.smtp);
        final validation = (result as DomainSuccess<SmtpValidation>).value;
        expect(validation.capabilities, isNotEmpty);
      });

      test('fetches the seeded message and loads its content', () async {
        final config = accountConfig();
        final provider = buildProvider(config);
        final accountId = EnoughMailMailProvider.deriveAccountId(config);

        final batchResult = await provider.fetchInitialWindow(
          accountId: accountId,
          // Wide window: the synthetic fixture carries a fixed historical Date.
          window: const InitialSyncWindow(
            maxAge: Duration(days: 36500),
            maxMessages: 500,
          ),
        );
        final batch = (batchResult as DomainSuccess<MailSyncBatch>).value;
        expect(batch.messages, isNotEmpty);
        expect(batch.checkpoints, isNotEmpty);

        // Assert the live FETCH-parser path (BODY.PEEK[HEADER]) maps the same
        // fields the unit test exercises via parseFromText. This is the Layer-3
        // counter-check against a mapping regression.
        final seeded = batch.messages.firstWhere(
          (m) => m.subject == 'Project Lantern status',
        );
        expect(seeded.from.address, 'alice@sender.example');
        expect(
          seeded.to.map((a) => a.address),
          contains('bob@recipient.example'),
        );
        expect(seeded.internetMessageId, '<plain-basic-001@fixtures.example>');

        final contentResult = await provider.loadMessageContent(seeded.id);
        final content =
            (contentResult as DomainSuccess<NormalizedMessageContent>).value;
        expect(content.normalizedPlainText, contains('Project Lantern'));
      });
    },
    skip: enabled
        ? false
        : 'integration test: set PEA_MAIL_IT=1 with the local mailserver running',
  );
}
