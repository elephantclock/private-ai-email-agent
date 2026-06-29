import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/privacy/privacy.dart';
import 'package:private_email_agent/surfaces/design/design.dart';
import 'package:private_email_agent/surfaces/draft/draft.dart';
import 'package:private_email_agent/surfaces/mail/mail.dart';
import 'package:private_email_agent/surfaces/thread/thread.dart';

enum AgentScreen { brief, decision, mission, draft, recall, mail, privacy }

extension on AgentScreen {
  String get label => switch (this) {
    AgentScreen.brief => 'Brief',
    AgentScreen.decision => 'Decision',
    AgentScreen.mission => 'Mission',
    AgentScreen.draft => 'Draft',
    AgentScreen.recall => 'Recall',
    AgentScreen.mail => 'Mail',
    AgentScreen.privacy => 'Privacy',
  };

  String get subtitle => switch (this) {
    AgentScreen.brief => 'Conversation home',
    AgentScreen.decision => 'Needs You',
    AgentScreen.mission => 'Active outcome',
    AgentScreen.draft => 'Reply for me',
    AgentScreen.recall => 'Search and memory',
    AgentScreen.mail => 'Manual escape hatch',
    AgentScreen.privacy => 'Authority and AI',
  };

  IconData get icon => switch (this) {
    AgentScreen.brief => Icons.article_outlined,
    AgentScreen.decision => Icons.error_outline,
    AgentScreen.mission => Icons.work_outline,
    AgentScreen.draft => Icons.edit_outlined,
    AgentScreen.recall => Icons.search,
    AgentScreen.mail => Icons.mail_outline,
    AgentScreen.privacy => Icons.shield_outlined,
  };
}

class PrivateEmailWorkspace extends StatefulWidget {
  const PrivateEmailWorkspace({
    required this.workspace,
    required this.initialStatus,
    super.key,
  });

  final FixtureWorkspace workspace;
  final SurfaceStatus initialStatus;

  @override
  State<PrivateEmailWorkspace> createState() => _PrivateEmailWorkspaceState();
}

class _PrivateEmailWorkspaceState extends State<PrivateEmailWorkspace> {
  late final TriageResult _triage;
  late final List<TriageItem> _items;
  late TriageItem _selected;
  late SurfaceStatus _status;
  final _intentController = TextEditingController();
  final _intentFocus = FocusNode(debugLabel: 'intent composer');
  LocalDraft? _draft;
  String? _notice;
  AgentScreen _screen = AgentScreen.brief;

  @override
  void initState() {
    super.initState();
    _triage = widget.workspace.loadTriage();
    _items = _triage.items;
    _selected = _items.first;
    _status = widget.initialStatus;
  }

  @override
  void dispose() {
    _intentController.dispose();
    _intentFocus.dispose();
    super.dispose();
  }

  void _openScreen(AgentScreen screen) {
    setState(() {
      _screen = screen;
      _notice = null;
      if (screen == AgentScreen.draft) {
        _ensureDraft();
      }
    });
  }

  void _selectDecision(TriageItem item) {
    setState(() {
      _selected = item;
      _screen = AgentScreen.decision;
    });
  }

  void _ensureDraft() {
    if (_draft != null) return;
    _draft = widget.workspace.prepareDraft(_selected.threadId);
  }

  void _prepareDraft() {
    setState(() {
      _ensureDraft();
      _screen = AgentScreen.draft;
      _notice = 'Reply prepared locally. Nothing was sent.';
    });
  }

  Future<DomainResult<LocalDraft>> _saveDraft(LocalDraft draft) async {
    final result = await widget.workspace.saveDraft(draft);
    if (mounted && result is DomainSuccess<LocalDraft>) {
      setState(() {
        _draft = result.value;
        _notice = 'Draft saved locally. Nothing was sent.';
      });
    }
    return result;
  }

  Future<DomainResult<void>> _discardDraft() async {
    final draft = _draft;
    if (draft == null) return const DomainSuccess<void>(null);
    final result = await widget.workspace.deleteDraft(draft.id);
    if (mounted && result is DomainSuccess<void>) {
      setState(() {
        _draft = null;
        _screen = AgentScreen.decision;
        _notice = 'Local draft discarded.';
      });
    }
    return result;
  }

  Future<DomainResult<LocalDraft>> _transformDraft(
    LocalDraft draft,
    DraftTransformation transformation,
  ) async {
    final result = await widget.workspace.transformDraft(draft, transformation);
    if (mounted && result is DomainSuccess<LocalDraft>) {
      setState(() => _draft = result.value);
    }
    return result;
  }

  void _replaceDraftBody(String body) {
    final draft = _draft!;
    _draft = LocalDraft(
      id: draft.id,
      threadId: draft.threadId,
      fromIdentity: draft.fromIdentity,
      to: draft.to,
      cc: draft.cc,
      subject: draft.subject,
      bodyText: body,
      questionsAddressed: draft.questionsAddressed,
      commitments: draft.commitments,
      factsRequiringConfirmation: draft.factsRequiringConfirmation,
      evidence: draft.evidence,
      version: draft.version,
      baseline: draft.baseline,
      updatedAt: DateTime.now().toUtc(),
      provenance: draft.provenance,
    );
  }

  void _submitIntent(String value) {
    final intent = value.trim();
    if (intent.isEmpty) return;
    final normalized = intent.toLowerCase();
    setState(() {
      _intentController.clear();
      if (normalized.contains('need my attention') ||
          normalized.contains('decision')) {
        _screen = AgentScreen.decision;
        _notice = 'Showing what needs your judgment.';
      } else if (normalized.contains('summarize') ||
          normalized.contains('what do i need to do')) {
        _screen = AgentScreen.decision;
        _notice = 'Showing the current thread answer.';
      } else if (normalized.contains('reply for me')) {
        _ensureDraft();
        _screen = AgentScreen.draft;
        _notice = 'Reply prepared locally. Nothing was sent.';
      } else if (normalized.contains('shorter')) {
        _ensureDraft();
        _replaceDraftBody(
          'I approve the revised delivery date. Thanks for the update.',
        );
        _screen = AgentScreen.draft;
        _notice = 'Draft shortened locally.';
      } else if (normalized.contains('warmer')) {
        _ensureDraft();
        _replaceDraftBody(
          'Thanks for keeping me updated. I am happy to approve the revised '
          'delivery date, and I appreciate your help.',
        );
        _screen = AgentScreen.draft;
        _notice = 'Draft made warmer locally.';
      } else if (normalized.contains('more direct')) {
        _ensureDraft();
        _replaceDraftBody(
          'I approve the revised delivery date. Please proceed.',
        );
        _screen = AgentScreen.draft;
        _notice = 'Draft made more direct locally.';
      } else if (normalized.contains('privacy') ||
          normalized.contains('local')) {
        _screen = AgentScreen.privacy;
        _notice = 'Showing local processing and authority settings.';
      } else if (normalized.contains('find') ||
          normalized.contains('search') ||
          normalized.contains('waiting')) {
        _screen = AgentScreen.recall;
        _notice = 'Showing locally recalled results.';
      } else {
        _notice =
            'That intent is not supported in Phase 1. Nothing was changed.';
      }
    });
  }

  void _retry() => setState(() => _status = SurfaceStatus.ready);

  void _showEvidence(EvidenceRef evidence) {
    final cached = widget.workspace.loadEvidenceMessage(evidence.messageId);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supporting message'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 600),
          child: SingleChildScrollView(
            child: cached == null
                ? const Text('The cached supporting message is unavailable.')
                : SafeCachedMessageView(
                    key: ValueKey<String>(
                      'evidence-message-${evidence.messageId.value}',
                    ),
                    envelope: cached.envelope,
                    content: cached.content,
                    highlightEvidence: true,
                  ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () {
              _openScreen(AgentScreen.recall);
              _intentFocus.requestFocus();
            },
          },
          child: Focus(
            autofocus: true,
            child: Column(
              children: [
                _AppBar(
                  selected: _screen,
                  needsYouCount: _items.length,
                  onNeedsYou: () => _openScreen(AgentScreen.decision),
                  onScreen: _openScreen,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final showRail = constraints.maxWidth >= 880;
                      return Row(
                        children: [
                          if (showRail)
                            SizedBox(
                              width: AppSizes.sideRailWidth,
                              child: _ScreenRail(
                                selected: _screen,
                                onSelected: _openScreen,
                              ),
                            ),
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: SurfaceStateView(
                                    status: _status,
                                    title: _stateTitle(_status),
                                    message: _stateMessage(_status),
                                    onRetry: _status == SurfaceStatus.error
                                        ? _retry
                                        : null,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 92,
                                      ),
                                      child: _screenBody(),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 20,
                                  right: 20,
                                  bottom: 16,
                                  child: _IntentComposer(
                                    screen: _screen,
                                    controller: _intentController,
                                    focusNode: _intentFocus,
                                    notice: _notice,
                                    onSubmitted: _submitIntent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _screenBody() => switch (_screen) {
    AgentScreen.brief => BriefSurface(
      needsYouCount: _items.length,
      onNeedsYou: () => _openScreen(AgentScreen.decision),
      onWaiting: () => _openScreen(AgentScreen.recall),
      onDraft: _prepareDraft,
    ),
    AgentScreen.decision => ThreadAnswerSurface(
      items: _items,
      selected: _selected,
      state: widget.workspace.analyzeThread(_selected.threadId),
      onSelected: _selectDecision,
      onEvidence: _showEvidence,
      onPrepareDraft: _prepareDraft,
      onFeedback: (kind, item) =>
          widget.workspace.saveTriageFeedback(_triage, kind, item),
      onCorrection: (kind) => widget.workspace.saveThreadAnalysisFeedback(
        widget.workspace.analyzeThread(_selected.threadId).analysis,
        kind,
      ),
    ),
    AgentScreen.draft => DraftEditorSurface(
      draft: _draft!,
      onSave: _saveDraft,
      onDiscard: _discardDraft,
      onTransform: _transformDraft,
      onEvidence: _showEvidence,
    ),
    AgentScreen.privacy => _PrivacyScreen(provenance: _triage.provenance),
    AgentScreen.recall => const _RecallScreen(),
    AgentScreen.mail => _MailScreen(onReply: _prepareDraft),
    AgentScreen.mission => const _MissionScreen(),
  };
}

class _AppBar extends StatelessWidget {
  const _AppBar({
    required this.selected,
    required this.needsYouCount,
    required this.onNeedsYou,
    required this.onScreen,
  });

  final AgentScreen selected;
  final int needsYouCount;
  final VoidCallback onNeedsYou;
  final ValueChanged<AgentScreen> onScreen;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 880;
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              border: Border.all(color: AppColors.agent),
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: const Icon(
              Icons.mail_outline,
              size: 19,
              color: AppColors.agentDark,
            ),
          ),
          const SizedBox(width: 11),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Private', style: Theme.of(context).textTheme.titleSmall),
              const Text(
                'Email Agent',
                style: TextStyle(
                  color: AppColors.agentDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (compact)
            MenuAnchor(
              menuChildren: [
                for (final screen in AgentScreen.values)
                  MenuItemButton(
                    onPressed: () => onScreen(screen),
                    leadingIcon: Icon(screen.icon),
                    child: Text(screen.label),
                  ),
              ],
              builder: (context, controller, child) => IconButton(
                tooltip: 'Major screens',
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                icon: const Icon(Icons.menu),
              ),
            )
          else ...[
            _TopPill(
              label: 'Needs You',
              trailing: '$needsYouCount',
              color: AppColors.attention,
              background: AppColors.attentionSoft,
              onPressed: onNeedsYou,
            ),
            const SizedBox(width: 8),
            const _TopPill(
              label: 'Local | Approve',
              color: AppColors.secondary,
              background: AppColors.secondarySoft,
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Appearance',
              onPressed: () {},
              icon: const Icon(Icons.dark_mode_outlined, size: 18),
            ),
          ],
          const SizedBox(width: 8),
          Semantics(
            label: 'Profile',
            child: const CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.private800,
              child: Text(
                'NA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopPill extends StatelessWidget {
  const _TopPill({
    required this.label,
    required this.color,
    required this.background,
    this.trailing,
    this.onPressed,
  });

  final String label;
  final String? trailing;
  final Color color;
  final Color background;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: StadiumBorder(
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailing == null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 10,
                  backgroundColor: color,
                  child: Text(
                    trailing!,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenRail extends StatelessWidget {
  const _ScreenRail({required this.selected, required this.onSelected});

  final AgentScreen selected;
  final ValueChanged<AgentScreen> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sideRail,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            child: Text(
              'MAJOR SCREENS',
              style: TextStyle(
                color: AppColors.mutedInk,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          for (final screen in AgentScreen.values)
            _RailItem(
              screen: screen,
              selected: screen == selected,
              onTap: () => onSelected(screen),
            ),
          const Spacer(),
          const Divider(),
          OutlinedButton.icon(
            onPressed: () => onSelected(AgentScreen.recall),
            icon: const Icon(Icons.search, size: 18),
            label: const Row(
              children: [
                Expanded(child: Text('Recall')),
                Text(
                  'Cmd K',
                  style: TextStyle(fontSize: 10, color: AppColors.mutedInk),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.screen,
    required this.selected,
    required this.onTap,
  });

  final AgentScreen screen;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.medium),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: selected ? AppColors.agent : Colors.transparent,
                  width: 3,
                ),
              ),
              borderRadius: BorderRadius.circular(AppRadii.medium),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x0F1E2519),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primarySoft
                        : AppColors.canvasStrong,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    screen.icon,
                    size: 17,
                    color: selected ? AppColors.agentDark : AppColors.mutedInk,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        screen.label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        screen.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BriefSurface extends StatelessWidget {
  const BriefSurface({
    required this.needsYouCount,
    required this.onNeedsYou,
    required this.onWaiting,
    required this.onDraft,
    super.key,
  });

  final int needsYouCount;
  final VoidCallback onNeedsYou;
  final VoidCallback onWaiting;
  final VoidCallback onDraft;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 74, 24, 80),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.conversationWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DayDivider(),
                const SizedBox(height: 56),
                const Text('GOOD AFTERNOON, ALEX', style: _overlineStyle),
                const SizedBox(height: 10),
                Text(
                  'Your email is under control.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${_briefCount(needsYouCount)} '
                  '${needsYouCount == 1 ? 'decision needs' : 'decisions need'} '
                  'you. Six outcomes are moving. One promise is due tomorrow.',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.45,
                    color: AppColors.bodyInk,
                  ),
                ),
                const SizedBox(height: 32),
                _BriefLine(
                  number: '$needsYouCount',
                  color: AppColors.attention,
                  title: 'decisions need you',
                  subtitle: 'One is time-sensitive',
                  onTap: onNeedsYou,
                ),
                _BriefLine(
                  number: '6',
                  color: AppColors.agentDark,
                  title: 'outcomes are moving',
                  subtitle: 'Three are waiting on others',
                  onTap: onWaiting,
                ),
                _BriefLine(
                  number: '1',
                  color: AppColors.secondary,
                  title: 'promise is due tomorrow',
                  subtitle: 'Draft and attachment are ready',
                  onTap: onDraft,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: onNeedsYou,
                      child: const Text('Review what needs me'),
                    ),
                    OutlinedButton(
                      onPressed: onWaiting,
                      child: const Text('What am I waiting for?'),
                    ),
                    OutlinedButton(
                      onPressed: onNeedsYou,
                      child: const Text("Handle today's email"),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                const Align(
                  alignment: Alignment.centerRight,
                  child: _ConversationBubble(
                    label: 'YOU',
                    text: 'What am I waiting for?',
                    user: true,
                  ),
                ),
                const SizedBox(height: 36),
                const _ConversationBubble(
                  label: 'PRIVATE EMAIL AGENT',
                  text: 'You are waiting for six items. Two are overdue.',
                ),
                const SizedBox(height: 18),
                const _WaitingSurface(),
                const SizedBox(height: 18),
                const _OutcomeReceipt(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: Divider()),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          'Today | Wednesday, 24 June',
          style: TextStyle(fontSize: 12, color: AppColors.mutedInk),
        ),
      ),
      Expanded(child: Divider()),
    ],
  );
}

class _BriefLine extends StatelessWidget {
  const _BriefLine({
    required this.number,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String number;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 70),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                number,
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.mutedInk,
            ),
          ],
        ),
      ),
    ),
  );
}

class _ConversationBubble extends StatelessWidget {
  const _ConversationBubble({
    required this.label,
    required this.text,
    this.user = false,
  });
  final String label;
  final String text;
  final bool user;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(maxWidth: user ? 300 : 620),
    padding: user ? const EdgeInsets.all(16) : EdgeInsets.zero,
    decoration: user
        ? BoxDecoration(
            color: const Color(0xFFE9DDC5),
            borderRadius: BorderRadius.circular(AppRadii.medium),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _overlineStyle),
        const SizedBox(height: 7),
        Text(text, style: const TextStyle(fontSize: 17, height: 1.4)),
      ],
    ),
  );
}

class _WaitingSurface extends StatelessWidget {
  const _WaitingSurface();
  @override
  Widget build(BuildContext context) => Container(
    decoration: _surfaceDecoration,
    child: Column(
      children: [
        const _SurfaceHeader(state: 'WAITING', context: 'Others owe you'),
        for (final item in const [
          (
            'FS',
            'Revised quotation',
            'Falcon Systems | promised Monday',
            '2 days',
          ),
          (
            'NF',
            'Payment confirmation',
            'Northstar | promised Friday',
            '4 days',
          ),
          (
            'SA',
            'Signed agreement',
            'Samir & Co | promised yesterday',
            '1 day',
          ),
        ])
          _WaitingRow(
            initials: item.$1,
            title: item.$2,
            subtitle: item.$3,
            delay: item.$4,
          ),
        const _SurfaceFooter(
          primary: 'Prepare follow-ups',
          secondary: 'Show all 6',
        ),
      ],
    ),
  );
}

class _WaitingRow extends StatelessWidget {
  const _WaitingRow({
    required this.initials,
    required this.title,
    required this.subtitle,
    required this.delay,
  });
  final String initials;
  final String title;
  final String subtitle;
  final String delay;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primarySoft,
          child: Text(
            initials,
            style: const TextStyle(fontSize: 11, color: AppColors.private800),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
        Text(
          delay,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.attention,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _OutcomeReceipt extends StatelessWidget {
  const _OutcomeReceipt();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.secondarySoft,
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: const Row(
      children: [
        Icon(Icons.check, color: AppColors.secondary),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '18 routine actions handled',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                'Receipts filed, notifications cleared, and 3 drafts prepared.',
                style: TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AnswerSurface extends StatelessWidget {
  const AnswerSurface({
    required this.items,
    required this.selected,
    required this.analysis,
    required this.onSelected,
    required this.onPrepareDraft,
    required this.onEvidence,
    super.key,
  });
  final List<TriageItem> items;
  final TriageItem selected;
  final ThreadAnalysisResult analysis;
  final ValueChanged<TriageItem> onSelected;
  final VoidCallback onPrepareDraft;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final showContext = constraints.maxWidth >= 700;
      return Row(
        children: [
          if (showContext)
            SizedBox(
              width: constraints.maxWidth >= 1050 ? 336 : 280,
              child: _DecisionContext(
                items: items,
                selected: selected,
                onSelected: onSelected,
              ),
            ),
          Expanded(
            child: ColoredBox(
              color: AppColors.canvas,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(58, 58, 58, 80),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 740),
                    decoration: _surfaceDecoration,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SurfaceHeader(
                          state: 'DECISION TODAY',
                          context: 'Falcon Systems | Order FS-2041',
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                selected.title,
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      fontSize: 42,
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                selected.whyItMatters,
                                style: const TextStyle(
                                  fontSize: 17,
                                  color: AppColors.bodyInk,
                                ),
                              ),
                              const SizedBox(height: 32),
                              const _DecisionOptions(),
                              const SizedBox(height: 16),
                              _Recommendation(
                                text: analysis.recommendedNextAction.text,
                              ),
                              const SizedBox(height: 16),
                              const _FactGrid(),
                              const SizedBox(height: 16),
                              _EvidenceDisclosure(
                                onTap: () =>
                                    onEvidence(selected.evidence.first),
                              ),
                            ],
                          ),
                        ),
                        _DecisionActions(onPrepareDraft: onPrepareDraft),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _DecisionContext extends StatelessWidget {
  const _DecisionContext({
    required this.items,
    required this.selected,
    required this.onSelected,
  });
  final List<TriageItem> items;
  final TriageItem selected;
  final ValueChanged<TriageItem> onSelected;
  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.canvasLight,
    padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('NEEDS YOU', style: _overlineStyle),
        const SizedBox(height: 8),
        Text(
          'Three decisions',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        for (var index = 0; index < items.length; index++)
          Material(
            color: items[index].threadId == selected.threadId
                ? AppColors.surface
                : Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(items[index]),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: index == 1
                          ? AppColors.danger
                          : index == 0
                          ? AppColors.attention
                          : AppColors.strongBorder,
                      width: 3,
                    ),
                    bottom: const BorderSide(color: AppColors.border),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      index == 1
                          ? 'Urgent | Northstar'
                          : 'Today | Falcon Systems',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedInk,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      items[index].title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadii.medium),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome, size: 18, color: AppColors.agentDark),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Needs You contains only decisions that require your authority or judgment.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DecisionOptions extends StatelessWidget {
  const _DecisionOptions();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final children = [
        const _DecisionOption(
          selected: true,
          label: 'Option A | Recommended',
          date: '2 July',
          detail: 'No additional cost',
        ),
        const _DecisionOption(
          selected: false,
          label: 'Option B',
          date: '28 June',
          detail: 'AED 1,200 expedited shipping',
        ),
      ];
      return constraints.maxWidth >= 520
          ? Row(
              children: [
                Expanded(child: children[0]),
                const SizedBox(width: 12),
                Expanded(child: children[1]),
              ],
            )
          : Column(
              children: [children[0], const SizedBox(height: 12), children[1]],
            );
    },
  );
}

class _DecisionOption extends StatelessWidget {
  const _DecisionOption({
    required this.selected,
    required this.label,
    required this.date,
    required this.detail,
  });
  final bool selected;
  final String label;
  final String date;
  final String detail;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 132),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      border: Border.all(
        color: selected ? AppColors.agent : AppColors.strongBorder,
        width: selected ? 2 : 1,
      ),
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          size: 20,
          color: selected ? AppColors.private800 : AppColors.strongBorder,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detail,
                style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Recommendation extends StatelessWidget {
  const _Recommendation({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.auto_awesome, size: 18, color: AppColors.agentDark),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recommendation',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Accept 2 July',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(text, style: const TextStyle(color: AppColors.bodyInk)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FactGrid extends StatelessWidget {
  const _FactGrid();
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: const Row(
      children: [
        Expanded(
          child: _Fact(
            label: 'FACT',
            text: 'The supplier offered 2 July at no additional cost.',
          ),
        ),
        VerticalDivider(width: 1),
        Expanded(
          child: _Fact(
            label: 'INFERENCE',
            text: 'Current stock should cover the delay.',
          ),
        ),
        VerticalDivider(width: 1),
        Expanded(
          child: _Fact(
            label: 'AUTHORITY',
            text: 'Changing the agreed date requires your approval.',
          ),
        ),
      ],
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.text});
  final String label;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _overlineStyle),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

class _EvidenceDisclosure extends StatelessWidget {
  const _EvidenceDisclosure({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: const Icon(Icons.article_outlined, size: 17),
    label: const Align(
      alignment: Alignment.centerLeft,
      child: Text('Evidence from 1 supporting message'),
    ),
  );
}

class _DecisionActions extends StatelessWidget {
  const _DecisionActions({required this.onPrepareDraft});
  final VoidCallback onPrepareDraft;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Authority level: Prepare only - never sends',
    child: Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton(
            onPressed: onPrepareDraft,
            child: const Text('Prepare acceptance'),
          ),
          OutlinedButton(
            onPressed: onPrepareDraft,
            child: const Text('Edit reply'),
          ),
          TextButton(onPressed: () {}, child: const Text("I'll handle this")),
        ],
      ),
    ),
  );
}

class _PrivacyScreen extends StatelessWidget {
  const _PrivacyScreen({required this.provenance});

  final AiProvenance provenance;

  @override
  Widget build(BuildContext context) {
    final disclosure = LocalProcessingDisclosure.fromProvenance(provenance);
    final runtime = <String>[
      if (disclosure.runtime != null) disclosure.runtime!,
      if (disclosure.model != null) disclosure.model!,
    ].join(' | ');
    return ColoredBox(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(44, 72, 44, 80),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.secondarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: AppColors.secondary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text('PRIVATE BY DEFAULT', style: _overlineStyle),
                      const SizedBox(height: 12),
                      Text(
                        'You decide where intelligence runs.',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontSize: 48,
                              height: 1.18,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Summaries, search, memory, and drafting stay on this device. No connected AI provider is configured.',
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.5,
                          color: AppColors.bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 44),
                Expanded(
                  child: Column(
                    children: [
                      const _PrivacyCard(
                        icon: Icons.shield_outlined,
                        title: 'Local AI',
                        subtitle:
                            'Private; no email content leaves this device',
                        state: 'Active',
                        body:
                            'Thread summaries   |   Search and memory\nCommitment detection   |   Routine drafting',
                      ),
                      const SizedBox(height: 14),
                      const _PrivacyCard(
                        icon: Icons.tune,
                        title: 'Agent authority',
                        subtitle: 'What Private Email Agent may do',
                        state: 'Prepare',
                        body:
                            'The agent can organize mail and prepare local actions. It cannot send or modify the mailbox.',
                      ),
                      const SizedBox(height: 14),
                      _PrivacyCard(
                        icon: Icons.history,
                        title: 'Recent processing',
                        subtitle: disclosure.scopeLabel,
                        state: 'Local',
                        body:
                            '${disclosure.source}${runtime.isEmpty ? '' : '   |   $runtime'}\nNo data shared externally',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String state;
  final String body;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: _surfaceDecoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.secondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            _StatePill(
              label: state,
              color: AppColors.secondary,
              background: AppColors.secondarySoft,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(body, style: const TextStyle(height: 1.6)),
      ],
    ),
  );
}

class _RecallScreen extends StatelessWidget {
  const _RecallScreen();
  @override
  Widget build(BuildContext context) => _CenteredMockup(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 780),
      decoration: _surfaceDecoration,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.search),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'proposal with the longer warranty',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                Text(
                  'esc',
                  style: TextStyle(fontSize: 11, color: AppColors.mutedInk),
                ),
              ],
            ),
          ),
          Divider(height: 1),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BEST MATCH', style: _overlineStyle),
                SizedBox(height: 10),
                _SearchResult(
                  title: 'Proposal v3.pdf',
                  subtitle:
                      'Offered a 3-year warranty. Proposal v4 later reduced it to 1 year.',
                  highlighted: true,
                ),
                SizedBox(height: 14),
                Text('RELATED', style: _overlineStyle),
                SizedBox(height: 10),
                _SearchResult(
                  title: 'Re: Warranty and service term',
                  subtitle: 'Local mail result | 12 May',
                ),
                _SearchResult(
                  title: 'Select equipment supplier',
                  subtitle: 'Completed outcome | 20 May',
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SearchResult extends StatelessWidget {
  const _SearchResult({
    required this.title,
    required this.subtitle,
    this.highlighted = false,
  });
  final String title;
  final String subtitle;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: highlighted ? AppColors.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.medium),
    ),
    child: Row(
      children: [
        Icon(
          highlighted ? Icons.description_outlined : Icons.mail_outline,
          color: highlighted ? AppColors.attention : AppColors.secondary,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MailScreen extends StatelessWidget {
  const _MailScreen({required this.onReply});
  final VoidCallback onReply;
  @override
  Widget build(BuildContext context) {
    final envelope = MailMessageEnvelope(
      id: const MessageId('fixture_cached_message'),
      accountId: const AccountId('fixture_account'),
      folderId: const FolderId('fixture_inbox'),
      subject: 'Damaged shipment FS-2041',
      from: const EmailAddress(
        address: 'kareem@falcon.example',
        displayName: 'Kareem Saeed',
      ),
      to: const [EmailAddress(address: 'user@example.com')],
      sentAt: DateTime.utc(2026, 6, 27, 11, 42),
      receivedAt: DateTime.utc(2026, 6, 27, 11, 42),
      flags: const {MailFlag.seen},
    );
    const content = NormalizedMessageContent(
      messageId: MessageId('fixture_cached_message'),
      normalizedPlainText: 'Replacement approved.',
      sanitizedDisplayText:
          'Hi Alex,\n\nWe have approved the replacement at no additional '
          'charge. Our logistics team will confirm the collection date shortly.'
          '\n\nRegards,\nKareem',
      attachments: [],
    );
    return _CenteredMockup(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 820),
        decoration: _surfaceDecoration,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('CURRENT STATE', style: _overlineStyle),
              const SizedBox(height: 8),
              Text(
                'Waiting for collection date',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'The replacement is approved. No action is needed unless collection is not confirmed tomorrow.',
              ),
              const Divider(height: 42),
              Text(
                'Damaged shipment FS-2041',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 18),
              SafeCachedMessageView(
                envelope: envelope,
                content: content,
                highlightEvidence: true,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onReply,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Reply for me'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionScreen extends StatelessWidget {
  const _MissionScreen();
  @override
  Widget build(BuildContext context) => _CenteredMockup(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 760),
      padding: const EdgeInsets.all(28),
      decoration: _surfaceDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StatePill(
            label: 'In progress',
            color: AppColors.secondary,
            background: AppColors.secondarySoft,
          ),
          const SizedBox(height: 20),
          Text(
            'Resolve damaged shipment',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Receive a replacement unit without additional charge and return the damaged unit.',
            style: TextStyle(fontSize: 17, color: AppColors.bodyInk),
          ),
          const SizedBox(height: 30),
          const _Recommendation(
            text:
                'Replacement approved. Waiting for a collection date; follow up tomorrow if it is not confirmed.',
          ),
        ],
      ),
    ),
  );
}

class _CenteredMockup extends StatelessWidget {
  const _CenteredMockup({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.canvas,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 96, 40, 80),
      child: Center(child: child),
    ),
  );
}

class _SurfaceHeader extends StatelessWidget {
  const _SurfaceHeader({required this.state, required this.context});
  final String state;
  final String context;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatePill(
                label: state,
                color: AppColors.attention,
                background: AppColors.attentionSoft,
              ),
              const SizedBox(height: 8),
              Text(
                this.context,
                style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
              ),
            ],
          ),
        ),
        Semantics(
          label: 'Processing provenance: Local',
          child: const _StatePill(
            label: 'Local',
            color: AppColors.secondary,
            background: AppColors.secondarySoft,
            icon: Icons.shield_outlined,
          ),
        ),
      ],
    ),
  );
}

class _StatePill extends StatelessWidget {
  const _StatePill({
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });
  final String label;
  final Color color;
  final Color background;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _SurfaceFooter extends StatelessWidget {
  const _SurfaceFooter({required this.primary, required this.secondary});
  final String primary;
  final String secondary;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        TextButton(onPressed: () {}, child: Text(secondary)),
        OutlinedButton(onPressed: () {}, child: Text(primary)),
      ],
    ),
  );
}

class _IntentComposer extends StatelessWidget {
  const _IntentComposer({
    required this.screen,
    required this.controller,
    required this.focusNode,
    required this.notice,
    required this.onSubmitted,
  });
  final AgentScreen screen;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? notice;
  final ValueChanged<String> onSubmitted;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Intent composer. Command K to focus.',
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x221E2519),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 18, color: AppColors.agent),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.send,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: notice ?? 'Ask, delegate, or find anything...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.canvasStrong,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              screen.label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.mutedInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Attach local context',
            onPressed: () {},
            icon: const Icon(Icons.attach_file, size: 18),
          ),
          IconButton(
            tooltip: 'Run intent',
            onPressed: () => onSubmitted(controller.text),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.private800,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_forward, size: 18),
          ),
        ],
      ),
    ),
  );
}

String? _stateTitle(SurfaceStatus status) => switch (status) {
  SurfaceStatus.loading => 'Preparing your workspace',
  SurfaceStatus.empty => 'Nothing needs your attention',
  SurfaceStatus.error => 'Workspace unavailable',
  SurfaceStatus.offline => 'Offline - showing cached results',
  SurfaceStatus.partial => 'Some folders could not refresh',
  SurfaceStatus.ready => null,
};

String? _stateMessage(SurfaceStatus status) => switch (status) {
  SurfaceStatus.loading => 'Loading locally available mail and analyses.',
  SurfaceStatus.empty => 'The current mailbox window has no action items.',
  SurfaceStatus.error => 'Cached content is unavailable. Retry the local load.',
  SurfaceStatus.offline => 'Results may be stale until the mailbox reconnects.',
  SurfaceStatus.partial => 'Previously valid results remain available.',
  SurfaceStatus.ready => null,
};

String _briefCount(int count) => switch (count) {
  0 => 'No',
  1 => 'One',
  2 => 'Two',
  3 => 'Three',
  4 => 'Four',
  5 => 'Five',
  6 => 'Six',
  7 => 'Seven',
  _ => '$count',
};

const _overlineStyle = TextStyle(
  color: AppColors.mutedInk,
  fontSize: 11,
  fontWeight: FontWeight.w700,
);

final _surfaceDecoration = BoxDecoration(
  color: AppColors.surface,
  border: Border.all(color: AppColors.border),
  borderRadius: BorderRadius.circular(AppRadii.surface),
  boxShadow: const [
    BoxShadow(color: Color(0x171E2519), blurRadius: 18, offset: Offset(0, 6)),
  ],
);
