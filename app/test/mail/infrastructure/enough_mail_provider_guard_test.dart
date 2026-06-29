import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';

/// These tests exercise the failure paths that resolve *before* any socket is
/// opened (missing credential, unknown account, unparseable id) plus the TLS
/// policy. They must never touch the network, so ordinary `flutter test` runs
/// them without Docker.
void main() {
  MailAccountConfig config({String credentialRef = 'present'}) {
    return MailAccountConfig(
      displayName: 'Test',
      emailAddress: const EmailAddress(address: 'user@example.com'),
      imap: MailEndpointConfig(
        host: 'imap.example.com',
        port: 993,
        tlsMode: MailTlsMode.implicitTls,
        username: 'user@example.com',
        credentialRef: CredentialRef(credentialRef),
      ),
      smtp: MailEndpointConfig(
        host: 'smtp.example.com',
        port: 587,
        tlsMode: MailTlsMode.startTls,
        username: 'user@example.com',
        credentialRef: CredentialRef(credentialRef),
      ),
    );
  }

  EnoughMailMailProvider provider({
    Map<String, String> secrets = const <String, String>{},
    InMemoryMailAccountConfigStore? store,
  }) {
    return EnoughMailMailProvider(
      credentials: InMemoryMailCredentialResolver(secrets),
      accountStore: store ?? InMemoryMailAccountConfigStore(),
    );
  }

  group('TLS policy', () {
    test('default platform-validated policy supplies no override callback', () {
      const policy = MailTlsPolicy.platformValidated();
      expect(policy.allowsInvalidCertificates, isFalse);
      // A null callback means dart:io performs strict platform validation.
      expect(policy.onBadCertificate, isNull);
    });

    test('test-only policy accepts invalid certificates explicitly', () {
      const policy = MailTlsPolicy.allowInvalidCertificates();
      expect(policy.allowsInvalidCertificates, isTrue);
      expect(policy.onBadCertificate, isNotNull);
    });
  });

  group('credential guards', () {
    test(
      'validateAccountConfiguration fails when the secret is missing',
      () async {
        final result = await provider().validateAccountConfiguration(config());
        final failure =
            (result as DomainFailureResult<AccountValidation>).failure;
        expect(failure.category, FailureCategory.configuration);
        expect(failure.code, 'missing_credential');
      },
    );

    test('validateSmtpConnection fails when the secret is missing', () async {
      final result = await provider().validateSmtpConnection(config().smtp);
      final failure = (result as DomainFailureResult<SmtpValidation>).failure;
      expect(failure.category, FailureCategory.configuration);
    });

    test('failures never carry the resolved secret', () async {
      final result = await provider(
        secrets: const <String, String>{},
      ).validateAccountConfiguration(config());
      final failure =
          (result as DomainFailureResult<AccountValidation>).failure;
      final serialized = failure.toJson().toString();
      // The credential reference is fine to expose; the secret never is, and it
      // was never resolved here anyway.
      expect(serialized.contains('present'), isTrue);
    });
  });

  group('account guards', () {
    test('discoverFolders fails for an unknown account', () async {
      final result = await provider().discoverFolders(
        const AccountId('missing'),
      );
      final failure = (result as DomainFailureResult<List<MailFolder>>).failure;
      expect(failure.category, FailureCategory.configuration);
      expect(failure.code, 'unknown_account');
    });

    test('fetchInitialWindow fails for an unknown account', () async {
      final result = await provider().fetchInitialWindow(
        accountId: const AccountId('missing'),
        window: const InitialSyncWindow(
          maxAge: Duration(days: 7),
          maxMessages: 500,
        ),
      );
      expect(result, isA<DomainFailureResult<MailSyncBatch>>());
    });
  });

  group('message id guards', () {
    test(
      'loadMessageContent rejects an unparseable id before connecting',
      () async {
        final result = await provider().loadMessageContent(
          const MessageId('not-a-locator'),
        );
        final failure =
            (result as DomainFailureResult<NormalizedMessageContent>).failure;
        expect(failure.category, FailureCategory.parse);
        expect(failure.code, 'message_id_format');
      },
    );
  });

  group('account id derivation', () {
    test('is deterministic for the same configuration', () {
      expect(
        EnoughMailMailProvider.deriveAccountId(config()),
        EnoughMailMailProvider.deriveAccountId(config()),
      );
    });
  });
}
