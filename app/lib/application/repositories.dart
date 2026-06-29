import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

abstract interface class AccountsRepository {
  Future<DomainResult<AccountRecord>> saveAccount(AccountRecord account);

  Future<DomainResult<List<AccountRecord>>> loadAccounts();

  Future<DomainResult<void>> removeAccount(AccountId accountId);
}

abstract interface class MailCacheRepository {
  Future<DomainResult<void>> saveSyncBatch(MailSyncBatch batch);

  Future<DomainResult<List<FolderSyncCheckpoint>>> loadSyncCheckpoints(
    AccountId accountId,
  );

  Future<DomainResult<List<MailMessageEnvelope>>> loadAccountMessages(
    AccountId accountId,
  );

  Future<DomainResult<void>> replaceAccountSync(
    AccountId accountId,
    MailSyncBatch batch,
  );

  Future<DomainResult<void>> replaceThreadAssignments(
    AccountId accountId,
    List<MailMessageEnvelope> messages, {
    Set<ThreadId> uncertainThreadIds = const <ThreadId>{},
  });

  Future<DomainResult<CachedThread>> loadThread(ThreadId threadId);

  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  );

  Future<DomainResult<void>> cacheMessageContent(
    NormalizedMessageContent content,
  );

  Future<DomainResult<void>> removeAccountCache(AccountId accountId);
}

abstract interface class AnalysesRepository {
  Future<DomainResult<void>> saveTriageResult(TriageResult result);

  Future<DomainResult<TriageResult>> loadLatestTriage(AccountId accountId);

  Future<DomainResult<void>> saveThreadAnalysis(ThreadAnalysisResult result);

  Future<DomainResult<ThreadAnalysisResult>> loadThreadAnalysis(
    ThreadId threadId,
  );
}

abstract interface class DraftsRepository {
  Future<DomainResult<LocalDraft>> saveDraft(LocalDraft draft);

  Future<DomainResult<List<LocalDraft>>> loadDraftsForThread(ThreadId threadId);

  Future<DomainResult<void>> deleteDraft(DraftId draftId);
}

abstract interface class FeedbackRepository {
  Future<DomainResult<void>> saveFeedback(FeedbackRecord feedback);
}
