import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_models.dart';

abstract interface class MailProvider {
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  );

  Future<DomainResult<List<MailFolder>>> discoverFolders(AccountId accountId);

  Future<DomainResult<MailSyncBatch>> fetchInitialWindow({
    required AccountId accountId,
    required InitialSyncWindow window,
  });

  Future<DomainResult<MailSyncBatch>> fetchIncrementalChanges({
    required AccountId accountId,
    required List<FolderSyncCheckpoint> checkpoints,
  });

  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  );

  Future<DomainResult<SmtpValidation>> validateSmtpConnection(
    MailEndpointConfig config,
  );
}
