import 'dart:async';
import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/mail/infrastructure/enough_mail_mapper.dart';
import 'package:private_email_agent/mail/infrastructure/mail_account_config_store.dart';
import 'package:private_email_agent/mail/infrastructure/mail_credential_resolver.dart';
import 'package:private_email_agent/mail/infrastructure/mail_locator_codec.dart';
import 'package:private_email_agent/mail/infrastructure/mail_tls_policy.dart';

/// `enough_mail`-backed [MailProvider].
///
/// Phase 1 boundary rules (ADR 0001):
/// - No `enough_mail` type escapes this file; the [EnoughMailMapper] converts
///   everything into domain models.
/// - TLS validation is delegated to [MailTlsPolicy], which is strict by
///   default. Invalid certificates are only accepted under an explicit
///   test-only policy.
/// - Credentials are resolved immediately before authentication and never
///   logged or placed into [DomainFailure] messages/context.
///
/// SMTP NO-SEND INVARIANT: [validateSmtpConnection] only ever runs
/// connect → EHLO → STARTTLS → AUTH → QUIT. It never calls any `sendMessage*`
/// API, so no `MAIL FROM`, `RCPT TO`, or `DATA` command is issued. Note this
/// adapter is not the *authoritative* proof of that invariant — ADR 0004
/// Layer 2 (the counting Go fixture) still owes the `mailFromCalls == 0`
/// assertion; the live Docker server is explicitly non-authoritative for it.
final class EnoughMailMailProvider implements MailProvider {
  EnoughMailMailProvider({
    required MailCredentialResolver credentials,
    required MailAccountConfigStore accountStore,
    MailTlsPolicy tlsPolicy = const MailTlsPolicy.platformValidated(),
    MailLocatorCodec codec = const MailLocatorCodec(),
    EnoughMailMapper? mapper,
    String clientDomain = 'private-email-agent.localhost',
    Duration timeout = const Duration(seconds: 20),
  }) : _credentials = credentials,
       _accountStore = accountStore,
       _tlsPolicy = tlsPolicy,
       _codec = codec,
       _mapper = mapper ?? EnoughMailMapper(codec: codec),
       _clientDomain = clientDomain,
       _timeout = timeout;

  final MailCredentialResolver _credentials;
  final MailAccountConfigStore _accountStore;
  final MailTlsPolicy _tlsPolicy;
  final MailLocatorCodec _codec;
  final EnoughMailMapper _mapper;
  final String _clientDomain;
  final Duration _timeout;

  /// Derives the stable opaque account id for [config].
  ///
  /// Delegates to [deriveMailAccountId] so the provider and the account layer
  /// agree on identity. Kept as a static for existing call sites.
  static AccountId deriveAccountId(MailAccountConfig config) =>
      deriveMailAccountId(config);

  @override
  Future<DomainResult<AccountValidation>> validateAccountConfiguration(
    MailAccountConfig config,
  ) async {
    final accountId = deriveAccountId(config);

    final imapResult = await _withImap<_ImapValidation>(config.imap, (
      client,
    ) async {
      final folders = await _listFolders(client, accountId);
      return _ImapValidation(
        capabilities: _mapper.capabilityNames(client.serverInfo.capabilities),
        folders: folders,
      );
    }, fallback: FailureCategory.imapUnavailable);

    if (imapResult is DomainFailureResult<_ImapValidation>) {
      return DomainFailureResult<AccountValidation>(imapResult.failure);
    }
    final imap = (imapResult as DomainSuccess<_ImapValidation>).value;

    final smtpResult = await validateSmtpConnection(config.smtp);
    if (smtpResult is DomainFailureResult<SmtpValidation>) {
      return DomainFailureResult<AccountValidation>(smtpResult.failure);
    }
    final smtp = (smtpResult as DomainSuccess<SmtpValidation>).value;

    return DomainSuccess<AccountValidation>(
      AccountValidation(
        accountId: accountId,
        folders: imap.folders,
        imapCapabilities: imap.capabilities,
        smtpCapabilities: smtp.capabilities,
      ),
    );
  }

  @override
  Future<DomainResult<List<MailFolder>>> discoverFolders(
    AccountId accountId,
  ) async {
    final config = await _requireAccount(accountId);
    if (config == null) {
      return DomainFailureResult<List<MailFolder>>(_unknownAccount(accountId));
    }
    return _withImap<List<MailFolder>>(
      config.imap,
      (client) => _listFolders(client, accountId),
      fallback: FailureCategory.imapUnavailable,
    );
  }

  @override
  Future<DomainResult<MailSyncBatch>> fetchInitialWindow({
    required AccountId accountId,
    required InitialSyncWindow window,
  }) async {
    final config = await _requireAccount(accountId);
    if (config == null) {
      return DomainFailureResult<MailSyncBatch>(_unknownAccount(accountId));
    }

    return _withImap<MailSyncBatch>(config.imap, (client) async {
      final folders = await _listFolders(client, accountId);
      final targets = folders
          .where(
            (folder) =>
                folder.selectable &&
                (folder.role == MailFolderRole.inbox ||
                    folder.role == MailFolderRole.sent),
          )
          .toList(growable: false);

      final messages = <MailMessageEnvelope>[];
      final checkpoints = <FolderSyncCheckpoint>[];
      final partialFailures = <DomainFailure>[];
      final earliest = DateTime.now().toUtc().subtract(window.maxAge);

      for (final folder in targets) {
        try {
          final batch = await _fetchFolderWindow(
            client: client,
            accountId: accountId,
            folder: folder,
            window: window,
            earliest: earliest,
          );
          messages.addAll(batch.messages);
          if (batch.checkpoint != null) {
            checkpoints.add(batch.checkpoint!);
          }
        } catch (error) {
          partialFailures.add(
            _classify(
              error,
              host: config.imap.host,
              fallback: FailureCategory.sync,
            ),
          );
        }
      }

      return MailSyncBatch(
        messages: messages,
        checkpoints: checkpoints,
        partialFailures: partialFailures,
      );
    }, fallback: FailureCategory.imapUnavailable);
  }

  @override
  Future<DomainResult<MailSyncBatch>> fetchIncrementalChanges({
    required AccountId accountId,
    required List<FolderSyncCheckpoint> checkpoints,
  }) async {
    final config = await _requireAccount(accountId);
    if (config == null) {
      return DomainFailureResult<MailSyncBatch>(_unknownAccount(accountId));
    }

    return _withImap<MailSyncBatch>(config.imap, (client) async {
      final messages = <MailMessageEnvelope>[];
      final nextCheckpoints = <FolderSyncCheckpoint>[];
      final partialFailures = <DomainFailure>[];

      for (final checkpoint in checkpoints) {
        try {
          final result = await _fetchIncrementalForFolder(
            client: client,
            accountId: accountId,
            checkpoint: checkpoint,
          );
          messages.addAll(result.messages);
          nextCheckpoints.add(result.checkpoint);
          if (result.resyncRequired != null) {
            partialFailures.add(result.resyncRequired!);
          }
        } catch (error) {
          // Preserve the prior checkpoint so a transient folder failure does
          // not advance the cursor past unseen messages.
          nextCheckpoints.add(checkpoint);
          partialFailures.add(
            _classify(
              error,
              host: config.imap.host,
              fallback: FailureCategory.sync,
            ),
          );
        }
      }

      return MailSyncBatch(
        messages: messages,
        checkpoints: nextCheckpoints,
        partialFailures: partialFailures,
      );
    }, fallback: FailureCategory.imapUnavailable);
  }

  @override
  Future<DomainResult<NormalizedMessageContent>> loadMessageContent(
    MessageId messageId,
  ) async {
    final MailMessageLocator locator;
    try {
      locator = _codec.decodeMessageId(messageId);
    } on MailLocatorFormatException catch (error) {
      return DomainFailureResult<NormalizedMessageContent>(
        DomainFailure(
          category: FailureCategory.parse,
          message: 'unrecognized message id',
          code: 'message_id_format',
          context: <String, String>{'detail': error.message},
        ),
      );
    }

    final config = await _requireAccount(locator.accountId);
    if (config == null) {
      return DomainFailureResult<NormalizedMessageContent>(
        _unknownAccount(locator.accountId),
      );
    }

    return _withImap<NormalizedMessageContent>(config.imap, (client) async {
      final mailbox = await client.selectMailboxByPath(
        locator.encodedFolderPath,
      );
      if (mailbox.uidValidity != null &&
          mailbox.uidValidity != locator.uidValidity) {
        throw _MailFailure(
          DomainFailure(
            category: FailureCategory.sync,
            message: 'uidvalidity changed; message reference is stale',
            code: 'uidvalidity_changed',
            retryable: false,
          ),
        );
      }
      final fetch = await client.uidFetchMessages(
        MessageSequence.fromId(locator.uid, isUid: true),
        'BODY.PEEK[]',
      );
      final message = fetch.messages.isEmpty ? null : fetch.messages.first;
      if (message == null) {
        throw _MailFailure(
          DomainFailure(
            category: FailureCategory.sync,
            message: 'message no longer present',
            code: 'message_missing',
          ),
        );
      }
      return _mapper.contentFromMime(messageId, message);
    }, fallback: FailureCategory.imapUnavailable);
  }

  @override
  Future<DomainResult<SmtpValidation>> validateSmtpConnection(
    MailEndpointConfig config,
  ) async {
    final secret = await _credentials.resolveSecret(config.credentialRef);
    if (secret == null) {
      return DomainFailureResult<SmtpValidation>(_missingCredential(config));
    }

    final client = SmtpClient(
      _clientDomain,
      isLogEnabled: false,
      onBadCertificate: _tlsPolicy.onBadCertificate,
    );
    try {
      await _connectSmtp(client, config);
      try {
        await client.authenticate(config.username, secret, AuthMechanism.plain);
      } catch (error) {
        throw _MailFailure(_authFailure(config));
      }
      // NO-SEND: the session ends here with QUIT. No envelope/data commands.
      final capabilities = List<String>.from(client.serverInfo.capabilities);
      return DomainSuccess<SmtpValidation>(
        SmtpValidation(capabilities: capabilities),
      );
    } on _MailFailure catch (failure) {
      return DomainFailureResult<SmtpValidation>(failure.failure);
    } catch (error) {
      return DomainFailureResult<SmtpValidation>(
        _classify(
          error,
          host: config.host,
          fallback: FailureCategory.smtpUnavailable,
        ),
      );
    } finally {
      await _quietlyQuit(client);
    }
  }

  // --- IMAP session plumbing --------------------------------------------

  Future<DomainResult<T>> _withImap<T>(
    MailEndpointConfig config,
    Future<T> Function(ImapClient client) action, {
    required FailureCategory fallback,
  }) async {
    final secret = await _credentials.resolveSecret(config.credentialRef);
    if (secret == null) {
      return DomainFailureResult<T>(_missingCredential(config));
    }

    final client = ImapClient(
      isLogEnabled: false,
      onBadCertificate: _tlsPolicy.onBadCertificate,
    );
    try {
      await _connectImap(client, config);
      try {
        await client.login(config.username, secret);
      } catch (error) {
        throw _MailFailure(_authFailure(config));
      }
      final value = await action(client);
      return DomainSuccess<T>(value);
    } on _MailFailure catch (failure) {
      return DomainFailureResult<T>(failure.failure);
    } catch (error) {
      return DomainFailureResult<T>(
        _classify(error, host: config.host, fallback: fallback),
      );
    } finally {
      await _quietlyLogout(client);
    }
  }

  Future<void> _connectImap(
    ImapClient client,
    MailEndpointConfig config,
  ) async {
    try {
      await client.connectToServer(
        config.host,
        config.port,
        isSecure: config.tlsMode == MailTlsMode.implicitTls,
        timeout: _timeout,
      );
      if (config.tlsMode == MailTlsMode.startTls) {
        await client.startTls();
      }
    } on HandshakeException {
      throw _MailFailure(_tlsFailure(config));
    } catch (error) {
      throw _MailFailure(
        _unavailable(config, FailureCategory.imapUnavailable, error),
      );
    }
  }

  Future<void> _connectSmtp(
    SmtpClient client,
    MailEndpointConfig config,
  ) async {
    try {
      await client.connectToServer(
        config.host,
        config.port,
        isSecure: config.tlsMode == MailTlsMode.implicitTls,
        timeout: _timeout,
      );
      await client.ehlo();
      if (config.tlsMode == MailTlsMode.startTls) {
        await client.startTls();
        await client.ehlo();
      }
    } on HandshakeException {
      throw _MailFailure(_tlsFailure(config));
    } catch (error) {
      throw _MailFailure(
        _unavailable(config, FailureCategory.smtpUnavailable, error),
      );
    }
  }

  Future<List<MailFolder>> _listFolders(
    ImapClient client,
    AccountId accountId,
  ) async {
    final mailboxes = await client.listMailboxes(recursive: true);
    return mailboxes
        .map((mailbox) => _mapper.folderFromMailbox(accountId, mailbox))
        .toList(growable: false);
  }

  Future<_FolderWindow> _fetchFolderWindow({
    required ImapClient client,
    required AccountId accountId,
    required MailFolder folder,
    required InitialSyncWindow window,
    required DateTime earliest,
  }) async {
    final locator = _codec.decodeFolderId(folder.id);
    final mailbox = await client.selectMailboxByPath(locator.encodedPath);
    final exists = mailbox.messagesExists;
    if (exists == 0) {
      return const _FolderWindow(messages: <MailMessageEnvelope>[]);
    }
    final start = exists - window.maxMessages + 1;
    final fetch = await client.fetchMessages(
      MessageSequence.fromRange(start < 1 ? 1 : start, exists),
      '(UID FLAGS INTERNALDATE BODYSTRUCTURE BODY.PEEK[HEADER])',
    );

    final envelopes = <MailMessageEnvelope>[];
    var maxUid = 0;
    for (final message in fetch.messages) {
      final uid = message.uid;
      if (uid != null && uid > maxUid) {
        maxUid = uid;
      }
      final envelope = _mapper.envelopeFromMime(
        accountId: accountId,
        folderId: folder.id,
        encodedFolderPath: locator.encodedPath,
        uidValidity: mailbox.uidValidity ?? 0,
        message: message,
      );
      if (envelope == null) {
        continue;
      }
      if (envelope.sentAt.isBefore(earliest)) {
        continue;
      }
      envelopes.add(envelope);
    }

    final checkpoint = maxUid == 0
        ? null
        : FolderSyncCheckpoint(
            folderId: folder.id,
            opaqueCursor: _codec.encodeCursor(
              FolderSyncCursor(
                uidValidity: mailbox.uidValidity ?? 0,
                lastUid: maxUid,
              ),
            ),
          );

    return _FolderWindow(messages: envelopes, checkpoint: checkpoint);
  }

  Future<_IncrementalResult> _fetchIncrementalForFolder({
    required ImapClient client,
    required AccountId accountId,
    required FolderSyncCheckpoint checkpoint,
  }) async {
    final folderLocator = _codec.decodeFolderId(checkpoint.folderId);
    final cursor = _codec.decodeCursor(checkpoint.opaqueCursor);
    final mailbox = await client.selectMailboxByPath(folderLocator.encodedPath);
    final currentUidValidity = mailbox.uidValidity ?? cursor.uidValidity;

    if (currentUidValidity != cursor.uidValidity) {
      // UIDVALIDITY changed: prior UIDs are meaningless. Signal that a full
      // resync is required rather than silently fetching against stale UIDs.
      return _IncrementalResult(
        messages: const <MailMessageEnvelope>[],
        checkpoint: checkpoint,
        resyncRequired: DomainFailure(
          category: FailureCategory.sync,
          message: 'uidvalidity changed; full resync required',
          code: 'uidvalidity_changed',
          context: <String, String>{'folder': folderLocator.encodedPath},
        ),
      );
    }

    final fetch = await client.uidFetchMessages(
      MessageSequence.fromRangeToLast(cursor.lastUid + 1, isUidSequence: true),
      '(UID FLAGS INTERNALDATE BODYSTRUCTURE BODY.PEEK[HEADER])',
    );

    final envelopes = <MailMessageEnvelope>[];
    var maxUid = cursor.lastUid;
    for (final message in fetch.messages) {
      final uid = message.uid;
      if (uid == null || uid <= cursor.lastUid) {
        continue;
      }
      if (uid > maxUid) {
        maxUid = uid;
      }
      final envelope = _mapper.envelopeFromMime(
        accountId: accountId,
        folderId: checkpoint.folderId,
        encodedFolderPath: folderLocator.encodedPath,
        uidValidity: currentUidValidity,
        message: message,
      );
      if (envelope != null) {
        envelopes.add(envelope);
      }
    }

    return _IncrementalResult(
      messages: envelopes,
      checkpoint: FolderSyncCheckpoint(
        folderId: checkpoint.folderId,
        opaqueCursor: _codec.encodeCursor(
          FolderSyncCursor(uidValidity: currentUidValidity, lastUid: maxUid),
        ),
      ),
    );
  }

  Future<MailAccountConfig?> _requireAccount(AccountId accountId) =>
      _accountStore.findById(accountId);

  Future<void> _quietlyLogout(ImapClient client) async {
    try {
      await client.logout();
    } catch (_) {
      // Best-effort: a failed logout must not mask the real result.
    }
  }

  Future<void> _quietlyQuit(SmtpClient client) async {
    try {
      await client.quit();
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  // --- Failure mapping (never carries secrets) --------------------------

  DomainFailure _classify(
    Object error, {
    required String host,
    required FailureCategory fallback,
  }) {
    if (error is _MailFailure) {
      return error.failure;
    }
    if (error is HandshakeException) {
      return DomainFailure(
        category: FailureCategory.tls,
        message: 'TLS handshake failed',
        code: 'tls_handshake',
        context: <String, String>{'host': host},
      );
    }
    if (error is SocketException || error is TimeoutException) {
      return DomainFailure(
        category: fallback,
        message: 'connection failed',
        code: 'connection',
        retryable: true,
        context: <String, String>{'host': host},
      );
    }
    return DomainFailure(
      category: fallback,
      message: 'mail operation failed',
      code: error.runtimeType.toString(),
      context: <String, String>{'host': host},
    );
  }

  DomainFailure _tlsFailure(MailEndpointConfig config) => DomainFailure(
    category: FailureCategory.tls,
    message: 'TLS certificate could not be validated',
    code: 'tls_validation',
    context: <String, String>{'host': config.host},
  );

  DomainFailure _unavailable(
    MailEndpointConfig config,
    FailureCategory category,
    Object error,
  ) => DomainFailure(
    category: category,
    message: 'could not connect to server',
    code: error is TimeoutException ? 'timeout' : 'connection',
    retryable: true,
    context: <String, String>{'host': config.host},
  );

  DomainFailure _authFailure(MailEndpointConfig config) {
    return DomainFailure(
      category: FailureCategory.authentication,
      message: 'authentication failed',
      code: 'auth',
      context: <String, String>{
        'host': config.host,
        'username': config.username,
      },
    );
  }

  DomainFailure _missingCredential(MailEndpointConfig config) => DomainFailure(
    category: FailureCategory.configuration,
    message: 'no credential found for reference',
    code: 'missing_credential',
    context: <String, String>{'credentialRef': config.credentialRef.value},
  );

  DomainFailure _unknownAccount(AccountId accountId) => DomainFailure(
    category: FailureCategory.configuration,
    message: 'unknown account',
    code: 'unknown_account',
    context: <String, String>{'accountId': accountId.value},
  );
}

/// Internal carrier so a categorized failure can unwind a session via `throw`.
final class _MailFailure implements Exception {
  const _MailFailure(this.failure);

  final DomainFailure failure;
}

final class _ImapValidation {
  const _ImapValidation({required this.capabilities, required this.folders});

  final List<String> capabilities;
  final List<MailFolder> folders;
}

final class _FolderWindow {
  const _FolderWindow({required this.messages, this.checkpoint});

  final List<MailMessageEnvelope> messages;
  final FolderSyncCheckpoint? checkpoint;
}

final class _IncrementalResult {
  const _IncrementalResult({
    required this.messages,
    required this.checkpoint,
    this.resyncRequired,
  });

  final List<MailMessageEnvelope> messages;
  final FolderSyncCheckpoint checkpoint;
  final DomainFailure? resyncRequired;
}
