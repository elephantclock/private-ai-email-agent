import 'dart:async';

import 'package:flutter/material.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/app/live_workspace_controller.dart';
import 'package:private_email_agent/app/production_composition.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';
import 'package:private_email_agent/surfaces/draft/draft.dart';
import 'package:private_email_agent/surfaces/mail/mail.dart';
import 'package:private_email_agent/surfaces/thread/thread.dart';
import 'package:private_email_agent/surfaces/triage/triage.dart';

enum _RootState { loading, setup, ready, failure }

enum _LiveView { triage, thread, draft }

/// DEV-ONLY convenience: pre-fills the account setup form so the developer
/// mailbox can be connected without retyping credentials on every test run.
///
/// Disabled when built with `--dart-define=PEA_DEV_PREFILL=off`. **Must be
/// turned off (and the values below scrubbed) before any real release** — it
/// embeds a developer-owned test password in the binary.
const bool _kDevPrefill = bool.fromEnvironment(
  'PEA_DEV_PREFILL',
  defaultValue: false,
);

class _DevAccountDefaults {
  static const String displayName = '';
  static const String email = '';
  static const String host = '';
  static const String imapPort = '993';
  static const String smtpPort = '465';
  static const String username = '';
  static const String password = '';
}

String _devText(String value) => _kDevPrefill ? value : '';

class ProductionWorkspaceRoot extends StatefulWidget {
  const ProductionWorkspaceRoot({super.key, this.controller});

  final LiveWorkspaceController? controller;

  @override
  State<ProductionWorkspaceRoot> createState() =>
      _ProductionWorkspaceRootState();
}

class _ProductionWorkspaceRootState extends State<ProductionWorkspaceRoot> {
  ProductionComposition? _composition;
  late final LiveWorkspaceController _controller;
  _RootState _state = _RootState.loading;
  LiveWorkspaceState? _workspace;
  DomainFailure? _failure;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _composition = widget.controller == null ? ProductionComposition() : null;
    _controller = widget.controller ?? _composition!.controller;
    _bootstrap();
  }

  @override
  void dispose() {
    _composition?.close();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _state = _RootState.loading;
      _failure = null;
    });
    final account = await _controller.loadAccount();
    if (!mounted) return;
    if (account is DomainFailureResult<AccountRecord?>) {
      _showFailure(account.failure);
      return;
    }
    final record = (account as DomainSuccess<AccountRecord?>).value;
    if (record == null) {
      setState(() => _state = _RootState.setup);
      return;
    }
    // Open instantly with the last cached triage, then sync + refresh in the
    // background. Only the first-ever run (no cache) blocks on a full refresh.
    final cached = await _controller.loadCachedWorkspace(record);
    if (!mounted) return;
    if (cached is DomainSuccess<LiveWorkspaceState?> && cached.value != null) {
      setState(() {
        _workspace = cached.value;
        _state = _RootState.ready;
        _refreshing = true;
      });
      unawaited(_refreshInBackground(record));
      return;
    }
    await _refresh(record);
  }

  Future<void> _refreshInBackground(AccountRecord account) async {
    final result = await _controller.refresh(account);
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      // Keep the cached workspace on failure rather than blanking to an error.
      if (result is DomainSuccess<LiveWorkspaceState>) {
        _workspace = result.value;
      }
    });
  }

  Future<void> _connect(LiveAccountInput input) async {
    setState(() => _state = _RootState.loading);
    final result = await _controller.connect(input);
    if (!mounted) return;
    if (result is DomainFailureResult<AccountRecord>) {
      _showFailure(result.failure);
      return;
    }
    await _refresh((result as DomainSuccess<AccountRecord>).value);
  }

  Future<void> _refresh(AccountRecord account) async {
    setState(() {
      _state = _RootState.loading;
      _failure = null;
    });
    final result = await _controller.refresh(account);
    if (!mounted) return;
    if (result is DomainFailureResult<LiveWorkspaceState>) {
      _showFailure(result.failure);
      return;
    }
    setState(() {
      _workspace = (result as DomainSuccess<LiveWorkspaceState>).value;
      _state = _RootState.ready;
    });
  }

  void _showFailure(DomainFailure failure) => setState(() {
    _failure = failure;
    _state = _RootState.failure;
  });

  @override
  Widget build(BuildContext context) => switch (_state) {
    _RootState.loading => const _LoadingScreen(),
    _RootState.setup => _AccountSetupScreen(onConnect: _connect),
    _RootState.ready => _LiveWorkspaceScreen(
      controller: _controller,
      workspace: _workspace!,
      refreshing: _refreshing,
      onRefresh: () => _refresh(_workspace!.account),
    ),
    _RootState.failure => _FailureScreen(
      failure: _failure!,
      diagnostics: _controller.diagnostics,
      onRetry: _bootstrap,
    ),
  };
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('Opening your private workspace…'),
          SizedBox(height: 8),
          Text('Mail and AI processing stay on this Mac.'),
        ],
      ),
    ),
  );
}

class _FailureScreen extends StatelessWidget {
  const _FailureScreen({
    required this.failure,
    required this.diagnostics,
    required this.onRetry,
  });

  final DomainFailure failure;
  final List<LiveDiagnosticEvent> diagnostics;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42),
              const SizedBox(height: 16),
              Text(
                'The workspace could not open.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(failure.message, textAlign: TextAlign.center),
              if (failure.code != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Code: ${failure.code}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Category: ${failure.category.name} · '
                '${failure.retryable ? 'Retryable' : 'Not retryable'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (diagnostics.isNotEmpty) ...[
                const SizedBox(height: 12),
                ExpansionTile(
                  title: const Text('Technical details'),
                  subtitle: const Text('Content-free local operation trace'),
                  children: diagnostics.reversed
                      .take(8)
                      .map(
                        (event) => ListTile(
                          dense: true,
                          title: Text(event.technicalSummary),
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AccountSetupScreen extends StatefulWidget {
  const _AccountSetupScreen({required this.onConnect});

  final ValueChanged<LiveAccountInput> onConnect;

  @override
  State<_AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<_AccountSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _displayName = TextEditingController(
    text: _devText(_DevAccountDefaults.displayName),
  );
  final _email = TextEditingController(
    text: _devText(_DevAccountDefaults.email),
  );
  final _imapHost = TextEditingController(
    text: _devText(_DevAccountDefaults.host),
  );
  final _imapPort = TextEditingController(text: _DevAccountDefaults.imapPort);
  final _imapUsername = TextEditingController(
    text: _devText(_DevAccountDefaults.username),
  );
  final _imapSecret = TextEditingController(
    text: _devText(_DevAccountDefaults.password),
  );
  final _smtpHost = TextEditingController(
    text: _devText(_DevAccountDefaults.host),
  );
  final _smtpPort = TextEditingController(
    text: _kDevPrefill ? _DevAccountDefaults.smtpPort : '587',
  );
  final _smtpUsername = TextEditingController(
    text: _devText(_DevAccountDefaults.username),
  );
  final _smtpSecret = TextEditingController(
    text: _devText(_DevAccountDefaults.password),
  );
  MailTlsMode _imapTls = MailTlsMode.implicitTls;
  // Dev mailbox uses implicit TLS on 465; default to STARTTLS otherwise.
  MailTlsMode _smtpTls = _kDevPrefill
      ? MailTlsMode.implicitTls
      : MailTlsMode.startTls;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _displayName,
      _email,
      _imapHost,
      _imapPort,
      _imapUsername,
      _imapSecret,
      _smtpHost,
      _smtpPort,
      _smtpUsername,
      _smtpSecret,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onConnect(
      LiveAccountInput(
        displayName: _displayName.text,
        emailAddress: _email.text,
        imapHost: _imapHost.text,
        imapPort: int.parse(_imapPort.text),
        imapTlsMode: _imapTls,
        imapUsername: _imapUsername.text,
        imapSecret: _imapSecret.text,
        smtpHost: _smtpHost.text,
        smtpPort: int.parse(_smtpPort.text),
        smtpTlsMode: _smtpTls,
        smtpUsername: _smtpUsername.text,
        smtpSecret: _smtpSecret.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Connect your mailbox',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Credentials are stored in macOS Keychain. Connections use '
                  'validated TLS, and SMTP is authenticated without sending.',
                ),
                const SizedBox(height: 28),
                _field(_displayName, 'Account name'),
                _field(_email, 'Email address', email: true),
                const SizedBox(height: 20),
                Text(
                  'Incoming mail',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                _field(_imapHost, 'IMAP host'),
                Row(
                  children: [
                    Expanded(child: _field(_imapPort, 'IMAP port', port: true)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _tlsPicker(
                        value: _imapTls,
                        onChanged: (value) => setState(() => _imapTls = value),
                      ),
                    ),
                  ],
                ),
                _field(_imapUsername, 'IMAP username'),
                _field(
                  _imapSecret,
                  'IMAP password or app password',
                  secret: true,
                ),
                const SizedBox(height: 20),
                Text(
                  'Outgoing validation',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                _field(_smtpHost, 'SMTP host'),
                Row(
                  children: [
                    Expanded(child: _field(_smtpPort, 'SMTP port', port: true)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _tlsPicker(
                        value: _smtpTls,
                        onChanged: (value) => setState(() => _smtpTls = value),
                      ),
                    ),
                  ],
                ),
                _field(_smtpUsername, 'SMTP username'),
                _field(
                  _smtpSecret,
                  'SMTP password or app password',
                  secret: true,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('Validate and connect'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Nothing will be sent. Private Email Agent has no message '
                  'submission path.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool port = false,
    bool secret = false,
    bool email = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      obscureText: secret,
      keyboardType: port
          ? TextInputType.number
          : email
          ? TextInputType.emailAddress
          : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return '$label is required.';
        if (port) {
          final parsed = int.tryParse(text);
          if (parsed == null || parsed < 1 || parsed > 65535) {
            return 'Enter a valid port.';
          }
        }
        if (email && (!text.contains('@') || text.startsWith('@'))) {
          return 'Enter a valid email address.';
        }
        return null;
      },
    ),
  );

  Widget _tlsPicker({
    required MailTlsMode value,
    required ValueChanged<MailTlsMode> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: DropdownButtonFormField<MailTlsMode>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'TLS mode'),
      items: const [
        DropdownMenuItem(
          value: MailTlsMode.implicitTls,
          child: Text('Implicit TLS'),
        ),
        DropdownMenuItem(value: MailTlsMode.startTls, child: Text('STARTTLS')),
      ],
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    ),
  );
}

class _LiveWorkspaceScreen extends StatefulWidget {
  const _LiveWorkspaceScreen({
    required this.controller,
    required this.workspace,
    required this.onRefresh,
    this.refreshing = false,
  });

  final LiveWorkspaceController controller;
  final LiveWorkspaceState workspace;
  final VoidCallback onRefresh;
  final bool refreshing;

  @override
  State<_LiveWorkspaceScreen> createState() => _LiveWorkspaceScreenState();
}

class _LiveWorkspaceScreenState extends State<_LiveWorkspaceScreen> {
  _LiveView _view = _LiveView.triage;
  TriageItem? _selected;
  ThreadAnalysisState? _analysis;
  LocalDraft? _draft;
  bool _working = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selected = widget.workspace.triage.items.firstOrNull;
  }

  Future<void> _openThread(TriageItem item) async {
    setState(() {
      _selected = item;
      _working = true;
      _error = null;
    });
    final result = await widget.controller.analyze(item.threadId);
    if (!mounted) return;
    if (result is DomainFailureResult<ThreadAnalysisState>) {
      setState(() {
        _working = false;
        _error = result.failure.message;
      });
      return;
    }
    setState(() {
      _analysis = (result as DomainSuccess<ThreadAnalysisState>).value;
      _view = _LiveView.thread;
      _working = false;
    });
  }

  Future<void> _prepareDraft() async {
    final selected = _selected;
    if (selected == null) return;
    setState(() {
      _working = true;
      _error = null;
    });
    final result = await widget.controller.prepare(
      threadId: selected.threadId,
      fromIdentity: widget.workspace.account.emailAddress,
    );
    if (!mounted) return;
    if (result is DomainFailureResult<LocalDraft>) {
      setState(() {
        _working = false;
        _error = result.failure.message;
      });
      return;
    }
    setState(() {
      _draft = (result as DomainSuccess<LocalDraft>).value;
      _view = _LiveView.draft;
      _working = false;
    });
  }

  Future<void> _showEvidence(EvidenceRef evidence) async {
    final result = await widget.controller.loadEvidence(evidence.messageId);
    if (!mounted) return;
    if (result is DomainFailureResult<LiveEvidenceMessage>) {
      setState(() => _error = result.failure.message);
      return;
    }
    final message = (result as DomainSuccess<LiveEvidenceMessage>).value;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supporting message'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 650),
          child: SingleChildScrollView(
            child: SafeCachedMessageView(
              envelope: message.envelope,
              content: message.content,
              highlightEvidence: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Private Email Agent'),
          Text(
            widget.workspace.account.emailAddress.address,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () => setState(() => _view = _LiveView.triage),
          icon: const Icon(Icons.error_outline),
          label: const Text('Needs You'),
        ),
        IconButton(
          tooltip: 'Sync and refresh',
          onPressed: widget.onRefresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Column(
      children: [
        if (widget.refreshing) const LinearProgressIndicator(minHeight: 2),
        Material(
          color: AppColors.primarySoft,
          child: ListTile(
            dense: true,
            leading: const Icon(Icons.lock_outline),
            title: Text(
              '${widget.workspace.syncedMessageCount} messages · '
              '${widget.workspace.cachedBodyCount} bodies cached · local AI',
            ),
            subtitle: Text(
              widget.workspace.partialSyncFailures.isEmpty
                  ? 'Synced without partial folder failures. Nothing can be sent.'
                  : '${widget.workspace.partialSyncFailures.length} partial sync '
                        'failure(s); cached results remain available.',
            ),
          ),
        ),
        if (_error != null)
          MaterialBanner(
            content: Text(_error!),
            actions: [
              TextButton(
                onPressed: () => setState(() => _error = null),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        Expanded(
          child: _working
              ? const Center(child: CircularProgressIndicator())
              : _body(),
        ),
      ],
    ),
  );

  Widget _body() => switch (_view) {
    _LiveView.triage => NeedsYouSurface(
      result: widget.workspace.triage,
      selectedThreadId: _selected?.threadId,
      onSelected: _openThread,
      onEvidence: _showEvidence,
      onPrepareDraft: _prepareDraft,
      onFeedback: (kind, item) => widget.controller.saveTriageFeedback(
        widget.workspace.triage,
        kind,
        item,
      ),
    ),
    _LiveView.thread => ThreadAnswerSurface(
      items: widget.workspace.triage.items,
      selected: _selected!,
      state: _analysis!,
      onSelected: _openThread,
      onEvidence: _showEvidence,
      onPrepareDraft: _prepareDraft,
      onFeedback: (kind, item) => widget.controller.saveTriageFeedback(
        widget.workspace.triage,
        kind,
        item,
      ),
      onCorrection: (kind) =>
          widget.controller.saveThreadFeedback(_analysis!.analysis, kind),
    ),
    _LiveView.draft => DraftEditorSurface(
      draft: _draft!,
      onSave: (draft) async {
        final result = await widget.controller.saveDraft(draft);
        if (mounted && result is DomainSuccess<LocalDraft>) {
          setState(() => _draft = result.value);
        }
        return result;
      },
      onDiscard: () async {
        final result = await widget.controller.deleteDraft(_draft!.id);
        if (mounted && result is DomainSuccess<void>) {
          setState(() {
            _draft = null;
            _view = _LiveView.thread;
          });
        }
        return result;
      },
      onTransform: (draft, transformation) async {
        final result = await widget.controller.transformDraft(
          draft,
          transformation,
        );
        if (mounted && result is DomainSuccess<LocalDraft>) {
          setState(() => _draft = result.value);
        }
        return result;
      },
      onEvidence: _showEvidence,
    ),
  };
}
