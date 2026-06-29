@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';

/// ADR 0004 Layer 2 — the **authoritative** no-send assertion.
///
/// OPT-IN ONLY. Skipped unless `PEA_SMTP_NOSEND_IT=1`. To run:
///
/// ```bash
/// make smtp-nosend-up
/// cd app && PEA_SMTP_NOSEND_IT=1 flutter test \
///   test/mail/infrastructure/smtp_no_send_fixture_test.dart
/// ```
///
/// The fixture counts every SMTP command. We assert that a real
/// `validateSmtpConnection` session leaves `mailFromCalls`/`rcptToCalls`/
/// `dataCalls` at zero (the invariant), and — as a control proving the counters
/// have teeth — that a client which deliberately submits drives them above
/// zero.
void main() {
  final enabled = Platform.environment['PEA_SMTP_NOSEND_IT'] == '1';

  const username = 'user@local.test';
  const password = 'local-test-password';
  const credentialRef = 'fixture-smtp';
  const smtpPort = 12465;
  final countersUri = Uri.parse('http://127.0.0.1:18080/counters');
  final resetUri = Uri.parse('http://127.0.0.1:18080/reset');

  const tlsPolicy = MailTlsPolicy.allowInvalidCertificates();

  MailEndpointConfig smtpConfig() => const MailEndpointConfig(
    host: '127.0.0.1',
    port: smtpPort,
    tlsMode: MailTlsMode.implicitTls,
    username: username,
    credentialRef: CredentialRef(credentialRef),
  );

  EnoughMailMailProvider provider() => EnoughMailMailProvider(
    credentials: InMemoryMailCredentialResolver(const <String, String>{
      credentialRef: password,
    }),
    accountStore: InMemoryMailAccountConfigStore(),
    tlsPolicy: tlsPolicy,
  );

  Future<Map<String, int>> counters() async {
    final response = await http.get(countersUri);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> resetCounters() async {
    final response = await http.post(resetUri);
    expect(response.statusCode, 204);
  }

  group(
    'Layer 2 SMTP no-send fixture',
    () {
      setUp(resetCounters);

      test(
        'validateSmtpConnection issues no MAIL FROM, RCPT TO, or DATA',
        () async {
          final result = await provider().validateSmtpConnection(smtpConfig());

          // Validate success first so an auth/transport problem is legible and is
          // not mistaken for a no-send regression.
          final validation = (result as DomainSuccess<SmtpValidation>).value;
          expect(validation.capabilities, isNotEmpty);

          final c = await counters();
          expect(c['authSuccess'], greaterThanOrEqualTo(1));
          expect(c['mailFromCalls'], 0);
          expect(c['rcptToCalls'], 0);
          expect(c['dataCalls'], 0);
        },
      );

      test(
        'control: a client that actually submits drives the counters up',
        () async {
          // Proves the assertion above has teeth: the counters are not trivially
          // stuck at zero. We bypass the provider (which has no send path) and
          // drive enough_mail's SMTP client directly. The fixture rejects at
          // DATA, so the submission fails — but every command is still counted.
          final client = SmtpClient(
            'test.localhost',
            isLogEnabled: false,
            onBadCertificate: tlsPolicy.onBadCertificate,
          );
          await client.connectToServer('127.0.0.1', smtpPort, isSecure: true);
          await client.ehlo();
          await client.authenticate(username, password, AuthMechanism.plain);

          final message = MessageBuilder.buildSimpleTextMessage(
            const MailAddress(null, username),
            const <MailAddress>[MailAddress(null, username)],
            'control body',
            subject: 'control',
          );

          await expectLater(client.sendMessage(message), throwsA(anything));
          await client.quit().catchError((_) => SmtpResponse(const <String>[]));

          final c = await counters();
          expect(c['mailFromCalls'], greaterThanOrEqualTo(1));
          expect(c['rcptToCalls'], greaterThanOrEqualTo(1));
          expect(c['dataCalls'], greaterThanOrEqualTo(1));
        },
      );
    },
    skip: enabled
        ? false
        : 'integration test: run `make smtp-nosend-up` and set PEA_SMTP_NOSEND_IT=1',
  );
}
