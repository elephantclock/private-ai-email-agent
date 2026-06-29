import 'dart:convert';

import 'package:private_email_agent/account/secure_credential_store.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/persistence/database/app_database.dart';

/// Removes every account-owned local resource covered by the retention policy.
///
/// Secure-store deletion happens before the database transaction. If Keychain
/// deletion fails, account metadata is deliberately retained so the credential
/// references remain available for a retry. Mail content and derived data are
/// still erased independently and the report names exactly what remains.
final class CompleteAccountRemovalService {
  const CompleteAccountRemovalService({
    required AppDatabase database,
    required SecureCredentialStore credentials,
  }) : _database = database,
       _credentials = credentials;

  final AppDatabase _database;
  final SecureCredentialStore _credentials;

  Future<DomainResult<AccountRemovalReport>> remove(AccountId accountId) async {
    final config =
        await (_database.select(_database.accountConfigs)
              ..where((table) => table.accountId.equals(accountId.value)))
            .getSingleOrNull();
    if (config == null) {
      return const DomainFailureResult<AccountRemovalReport>(
        DomainFailure(
          category: FailureCategory.configuration,
          message: 'unknown account',
          code: 'unknown_account',
        ),
      );
    }

    final removed = <AccountDataKind>{};
    final remaining = <AccountDataKind>{};
    final failures = <AccountDataKind, DomainFailure>{};
    final refs = <CredentialRef>{
      CredentialRef(config.imapCredentialRef),
      CredentialRef(config.smtpCredentialRef),
    };

    var secretsRemoved = true;
    for (final ref in refs) {
      try {
        await _credentials.deleteSecret(ref);
        if (await _credentials.hasSecret(ref)) {
          secretsRemoved = false;
        }
      } on Object {
        secretsRemoved = false;
      }
    }
    if (secretsRemoved) {
      removed.add(AccountDataKind.secureStoreSecrets);
    } else {
      remaining.add(AccountDataKind.secureStoreSecrets);
      failures[AccountDataKind.secureStoreSecrets] = const DomainFailure(
        category: FailureCategory.permission,
        message: 'one or more secure-store credentials could not be removed',
        code: 'credential_removal_incomplete',
        retryable: true,
      );
    }

    try {
      await _removeDatabaseState(accountId, removeMetadata: secretsRemoved);
      removed.addAll(const <AccountDataKind>{
        AccountDataKind.mailCache,
        AccountDataKind.analyses,
        AccountDataKind.drafts,
        AccountDataKind.feedback,
      });
      if (secretsRemoved) {
        removed.add(AccountDataKind.accountMetadata);
      } else {
        remaining.add(AccountDataKind.accountMetadata);
        failures[AccountDataKind.accountMetadata] = const DomainFailure(
          category: FailureCategory.storage,
          message: 'account metadata retained so credential removal can retry',
          code: 'metadata_retained_for_retry',
          retryable: true,
        );
      }
    } on Object {
      const databaseKinds = <AccountDataKind>{
        AccountDataKind.mailCache,
        AccountDataKind.analyses,
        AccountDataKind.drafts,
        AccountDataKind.feedback,
        AccountDataKind.accountMetadata,
      };
      remaining.addAll(databaseKinds);
      for (final kind in databaseKinds) {
        failures[kind] = const DomainFailure(
          category: FailureCategory.storage,
          message: 'local account data could not be removed',
          code: 'account_data_removal_failed',
          retryable: true,
        );
      }
    }

    return DomainSuccess<AccountRemovalReport>(
      AccountRemovalReport(
        accountId: accountId,
        removed: Set<AccountDataKind>.unmodifiable(removed),
        remaining: Set<AccountDataKind>.unmodifiable(remaining),
        failures: Map<AccountDataKind, DomainFailure>.unmodifiable(failures),
      ),
    );
  }

  Future<void> _removeDatabaseState(
    AccountId accountId, {
    required bool removeMetadata,
  }) async {
    await _database.transaction(() async {
      final messageRows = await (_database.select(
        _database.messages,
      )..where((table) => table.accountId.equals(accountId.value))).get();
      final threadRows = await (_database.select(
        _database.threads,
      )..where((table) => table.accountId.equals(accountId.value))).get();
      final triageRows = await (_database.select(
        _database.triageResults,
      )..where((table) => table.accountId.equals(accountId.value))).get();
      final messageIds = messageRows.map((row) => row.id).toSet();
      final threadIds = <String>{
        ...threadRows.map((row) => row.id),
        ...messageRows.map((row) => row.threadId).whereType<String>(),
      };
      final draftRows = await (_database.select(
        _database.localDrafts,
      )..where((table) => table.threadId.isIn(threadIds))).get();
      final draftIds = draftRows.map((row) => row.id).toSet();
      final triageTimes = triageRows
          .map((row) => row.createdAt.toUtc().toIso8601String())
          .toSet();

      final feedbackRows = await _database
          .select(_database.feedbackEntries)
          .get();
      final feedbackIds = <int>[];
      for (final row in feedbackRows) {
        try {
          final payload = jsonDecode(row.payloadJson) as Map<String, Object?>;
          final targetType = payload['target_type'];
          final targetId = payload['target_id'];
          final analysisCreatedAt = payload['analysis_created_at'];
          final matchesThread =
              targetId is String && threadIds.contains(targetId);
          final matchesDraft =
              targetId is String && draftIds.contains(targetId);
          final matchesTriage =
              targetType == 'triageResult' &&
              analysisCreatedAt is String &&
              triageTimes.contains(analysisCreatedAt);
          if (matchesThread || matchesDraft || matchesTriage) {
            feedbackIds.add(row.rowId);
          }
        } on Object {
          // A malformed unrelated feedback row must not block account removal.
          // Rows can only be attributed when their target can be decoded.
        }
      }

      if (feedbackIds.isNotEmpty) {
        await (_database.delete(
          _database.feedbackEntries,
        )..where((table) => table.rowId.isIn(feedbackIds))).go();
      }
      if (messageIds.isNotEmpty) {
        await (_database.delete(
          _database.messageContents,
        )..where((table) => table.messageId.isIn(messageIds))).go();
      }
      if (threadIds.isNotEmpty) {
        await (_database.delete(
          _database.threadAnalyses,
        )..where((table) => table.threadId.isIn(threadIds))).go();
        await (_database.delete(
          _database.localDrafts,
        )..where((table) => table.threadId.isIn(threadIds))).go();
      }
      await (_database.delete(
        _database.triageResults,
      )..where((table) => table.accountId.equals(accountId.value))).go();
      await (_database.delete(
        _database.messages,
      )..where((table) => table.accountId.equals(accountId.value))).go();
      await (_database.delete(
        _database.threads,
      )..where((table) => table.accountId.equals(accountId.value))).go();
      await (_database.delete(
        _database.syncCheckpoints,
      )..where((table) => table.accountId.equals(accountId.value))).go();
      await (_database.delete(
        _database.folders,
      )..where((table) => table.accountId.equals(accountId.value))).go();
      if (removeMetadata) {
        await (_database.delete(
          _database.accountConfigs,
        )..where((table) => table.accountId.equals(accountId.value))).go();
        await (_database.delete(
          _database.accounts,
        )..where((table) => table.id.equals(accountId.value))).go();
      }
    });
  }
}
