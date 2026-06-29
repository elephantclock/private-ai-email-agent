import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

abstract interface class ConnectAccountUseCase {
  Future<DomainResult<AccountRecord>> call(MailAccountConfig config);
}

abstract interface class SynchronizeMailboxUseCase {
  Future<DomainResult<MailSyncBatch>> call(AccountId accountId);
}

abstract interface class RefreshTriageUseCase {
  Future<DomainResult<TriageResult>> call(AccountId accountId);
}

abstract interface class AnalyzeThreadUseCase {
  Future<DomainResult<ThreadAnalysisState>> call(ThreadId threadId);
}

abstract interface class PrepareDraftUseCase {
  Future<DomainResult<LocalDraft>> call({
    required ThreadId threadId,
    required EmailAddress fromIdentity,
    String? userInstruction,
  });
}

abstract interface class TransformDraftUseCase {
  Future<DomainResult<LocalDraft>> call({
    required LocalDraft draft,
    required DraftTransformation transformation,
  });
}

abstract interface class RemoveAccountUseCase {
  Future<DomainResult<AccountRemovalReport>> call(AccountId accountId);
}
