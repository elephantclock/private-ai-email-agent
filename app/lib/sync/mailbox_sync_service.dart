import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/application/use_cases.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/sync/thread_reconstructor.dart';

final class MailboxSyncService implements SynchronizeMailboxUseCase {
  const MailboxSyncService({
    required MailProvider provider,
    required MailCacheRepository cache,
    ThreadReconstructor threadReconstructor = const ThreadReconstructor(),
    this.initialWindow = const InitialSyncWindow(
      maxAge: Duration(days: 7),
      maxMessages: 500,
    ),
  }) : _provider = provider,
       _cache = cache,
       _threadReconstructor = threadReconstructor;

  final MailProvider _provider;
  final MailCacheRepository _cache;
  final ThreadReconstructor _threadReconstructor;
  final InitialSyncWindow initialWindow;

  @override
  Future<DomainResult<MailSyncBatch>> call(AccountId accountId) async {
    final checkpointsResult = await _cache.loadSyncCheckpoints(accountId);
    if (checkpointsResult is DomainFailureResult<List<FolderSyncCheckpoint>>) {
      return DomainFailureResult<MailSyncBatch>(checkpointsResult.failure);
    }
    final checkpoints =
        (checkpointsResult as DomainSuccess<List<FolderSyncCheckpoint>>).value;
    if (checkpoints.isEmpty) {
      return _initialSync(accountId);
    }

    final incremental = await _provider.fetchIncrementalChanges(
      accountId: accountId,
      checkpoints: checkpoints,
    );
    if (incremental is DomainFailureResult<MailSyncBatch>) {
      return incremental;
    }
    final batch = (incremental as DomainSuccess<MailSyncBatch>).value;
    if (batch.partialFailures.any(
      (failure) => failure.code == 'uidvalidity_changed',
    )) {
      return _recoverFromUidValidityChange(accountId);
    }
    final saved = await _cache.saveSyncBatch(batch);
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<MailSyncBatch>(saved.failure);
    }
    return _reconstruct(accountId, batch);
  }

  Future<DomainResult<MailSyncBatch>> _initialSync(AccountId accountId) async {
    final fetched = await _provider.fetchInitialWindow(
      accountId: accountId,
      window: initialWindow,
    );
    if (fetched is DomainFailureResult<MailSyncBatch>) return fetched;
    final batch = (fetched as DomainSuccess<MailSyncBatch>).value;
    final saved = await _cache.saveSyncBatch(batch);
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<MailSyncBatch>(saved.failure);
    }
    return _reconstruct(accountId, batch);
  }

  Future<DomainResult<MailSyncBatch>> _recoverFromUidValidityChange(
    AccountId accountId,
  ) async {
    final fetched = await _provider.fetchInitialWindow(
      accountId: accountId,
      window: initialWindow,
    );
    if (fetched is DomainFailureResult<MailSyncBatch>) return fetched;
    final batch = (fetched as DomainSuccess<MailSyncBatch>).value;
    final replaced = await _cache.replaceAccountSync(accountId, batch);
    if (replaced is DomainFailureResult<void>) {
      return DomainFailureResult<MailSyncBatch>(replaced.failure);
    }
    return _reconstruct(accountId, batch);
  }

  Future<DomainResult<MailSyncBatch>> _reconstruct(
    AccountId accountId,
    MailSyncBatch batch,
  ) async {
    final loaded = await _cache.loadAccountMessages(accountId);
    if (loaded is DomainFailureResult<List<MailMessageEnvelope>>) {
      return DomainFailureResult<MailSyncBatch>(loaded.failure);
    }
    final reconstructed = _threadReconstructor.reconstructDetailed(
      (loaded as DomainSuccess<List<MailMessageEnvelope>>).value,
    );
    final saved = await _cache.replaceThreadAssignments(
      accountId,
      reconstructed.messages,
      uncertainThreadIds: reconstructed.uncertainThreadIds,
    );
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<MailSyncBatch>(saved.failure);
    }
    return DomainSuccess<MailSyncBatch>(batch);
  }
}
