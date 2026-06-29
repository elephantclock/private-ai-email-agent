import 'package:flutter/material.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';

typedef SaveLocalDraftCallback =
    Future<DomainResult<LocalDraft>> Function(LocalDraft draft);
typedef DiscardLocalDraftCallback = Future<DomainResult<void>> Function();
typedef TransformLocalDraftCallback =
    Future<DomainResult<LocalDraft>> Function(
      LocalDraft draft,
      DraftTransformation transformation,
    );

class DraftEditorSurface extends StatefulWidget {
  const DraftEditorSurface({
    required this.draft,
    required this.onSave,
    required this.onDiscard,
    required this.onTransform,
    required this.onEvidence,
    super.key,
  });

  final LocalDraft draft;
  final SaveLocalDraftCallback onSave;
  final DiscardLocalDraftCallback onDiscard;
  final TransformLocalDraftCallback onTransform;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  State<DraftEditorSurface> createState() => _DraftEditorSurfaceState();
}

class _DraftEditorSurfaceState extends State<DraftEditorSurface> {
  late final TextEditingController _to;
  late final TextEditingController _cc;
  late final TextEditingController _subject;
  late final TextEditingController _body;
  bool _saving = false;
  String? _status;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _to = TextEditingController(text: _formatAddresses(widget.draft.to));
    _cc = TextEditingController(text: _formatAddresses(widget.draft.cc));
    _subject = TextEditingController(text: widget.draft.subject);
    _body = TextEditingController(text: widget.draft.bodyText);
  }

  @override
  void didUpdateWidget(covariant DraftEditorSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draft.id != widget.draft.id ||
        oldWidget.draft.version != widget.draft.version ||
        oldWidget.draft.subject != widget.draft.subject ||
        oldWidget.draft.bodyText != widget.draft.bodyText ||
        _formatAddresses(oldWidget.draft.to) !=
            _formatAddresses(widget.draft.to) ||
        _formatAddresses(oldWidget.draft.cc) !=
            _formatAddresses(widget.draft.cc)) {
      _to.text = _formatAddresses(widget.draft.to);
      _cc.text = _formatAddresses(widget.draft.cc);
      _subject.text = widget.draft.subject;
      _body.text = widget.draft.bodyText;
    }
  }

  @override
  void dispose() {
    _to.dispose();
    _cc.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final to = _parseAddresses(_to.text);
    final cc = _parseAddresses(_cc.text);
    if (to == null || to.isEmpty || cc == null) {
      _showStatus('Enter valid comma-separated email addresses.', error: true);
      return;
    }
    if (_subject.text.trim().isEmpty || _body.text.trim().isEmpty) {
      _showStatus('Subject and draft body cannot be empty.', error: true);
      return;
    }
    setState(() {
      _saving = true;
      _status = null;
    });
    final result = await widget.onSave(
      _editedDraft(to: to, cc: cc, updatedAt: DateTime.now().toUtc()),
    );
    if (!mounted) return;
    if (result is DomainSuccess<LocalDraft>) {
      _showStatus('Saved locally. Nothing was sent.');
    } else {
      _showStatus('The local draft could not be saved.', error: true);
    }
    setState(() => _saving = false);
  }

  Future<void> _discard() async {
    setState(() => _saving = true);
    final result = await widget.onDiscard();
    if (!mounted) return;
    if (result is DomainFailureResult<void>) {
      setState(() => _saving = false);
      _showStatus('The local draft could not be discarded.', error: true);
    }
  }

  Future<void> _transform(DraftTransformation transformation) async {
    final to = _parseAddresses(_to.text);
    final cc = _parseAddresses(_cc.text);
    if (to == null || to.isEmpty || cc == null) {
      _showStatus('Enter valid comma-separated email addresses.', error: true);
      return;
    }
    if (_subject.text.trim().isEmpty || _body.text.trim().isEmpty) {
      _showStatus('Subject and draft body cannot be empty.', error: true);
      return;
    }
    setState(() {
      _saving = true;
      _status = null;
    });
    final result = await widget.onTransform(
      _editedDraft(to: to, cc: cc, updatedAt: DateTime.now().toUtc()),
      transformation,
    );
    if (!mounted) return;
    if (result is DomainSuccess<LocalDraft>) {
      _body.text = result.value.bodyText;
      _showStatus('${_transformationLabel(transformation)} applied locally.');
    } else {
      _showStatus('The bounded transformation was rejected.', error: true);
    }
    setState(() => _saving = false);
  }

  void _showStatus(String text, {bool error = false}) {
    setState(() {
      _status = text;
      _statusIsError = error;
    });
  }

  LocalDraft _editedDraft({
    required List<EmailAddress> to,
    required List<EmailAddress> cc,
    required DateTime updatedAt,
  }) => LocalDraft(
    id: widget.draft.id,
    threadId: widget.draft.threadId,
    fromIdentity: widget.draft.fromIdentity,
    to: to,
    cc: cc,
    subject: _subject.text.trim(),
    bodyText: _body.text,
    questionsAddressed: widget.draft.questionsAddressed,
    commitments: widget.draft.commitments,
    factsRequiringConfirmation: widget.draft.factsRequiringConfirmation,
    evidence: widget.draft.evidence,
    version: widget.draft.version,
    baseline: widget.draft.baseline,
    updatedAt: updatedAt,
    provenance: widget.draft.provenance,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 900;
      final editor = _DraftDocument(
        draft: widget.draft,
        toController: _to,
        ccController: _cc,
        subjectController: _subject,
        bodyController: _body,
        saving: _saving,
        status: _status,
        statusIsError: _statusIsError,
        recipientsChanged: _recipientsChanged,
        hasExternalRecipient: _hasExternalRecipient,
        onChanged: () => setState(() {}),
        onSave: _save,
        onDiscard: _discard,
        onTransform: _transform,
      );
      final disclosures = _DraftDisclosures(
        draft: widget.draft,
        onEvidence: widget.onEvidence,
      );
      return ColoredBox(
        color: AppColors.canvas,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(wide ? AppSpacing.xl : AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: editor),
                        const SizedBox(width: AppSpacing.lg),
                        SizedBox(width: 340, child: disclosures),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        editor,
                        const SizedBox(height: AppSpacing.lg),
                        disclosures,
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );

  bool get _recipientsChanged {
    final currentTo = _parseAddresses(_to.text) ?? const <EmailAddress>[];
    final currentCc = _parseAddresses(_cc.text) ?? const <EmailAddress>[];
    return !_sameAddressSet(currentTo, widget.draft.baseline.to) ||
        !_sameAddressSet(currentCc, widget.draft.baseline.cc);
  }

  bool get _hasExternalRecipient {
    final ownDomain = _domain(widget.draft.fromIdentity.address);
    final recipients = <EmailAddress>[
      ...?_parseAddresses(_to.text),
      ...?_parseAddresses(_cc.text),
    ];
    return recipients.any((address) => _domain(address.address) != ownDomain);
  }
}

class _DraftDocument extends StatelessWidget {
  const _DraftDocument({
    required this.draft,
    required this.toController,
    required this.ccController,
    required this.subjectController,
    required this.bodyController,
    required this.saving,
    required this.status,
    required this.statusIsError,
    required this.recipientsChanged,
    required this.hasExternalRecipient,
    required this.onChanged,
    required this.onSave,
    required this.onDiscard,
    required this.onTransform,
  });

  final LocalDraft draft;
  final TextEditingController toController;
  final TextEditingController ccController;
  final TextEditingController subjectController;
  final TextEditingController bodyController;
  final bool saving;
  final String? status;
  final bool statusIsError;
  final bool recipientsChanged;
  final bool hasExternalRecipient;
  final VoidCallback onChanged;
  final VoidCallback onSave;
  final VoidCallback onDiscard;
  final ValueChanged<DraftTransformation> onTransform;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DRAFT READY', style: _overlineStyle),
                    Text(
                      'Local draft · Not sent',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                Text('VERSION ${draft.version}', style: _overlineStyle),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Reply editor',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                _ReadOnlyAddress(identity: draft.fromIdentity),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey<String>('draft-to'),
                  controller: toController,
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(labelText: 'To'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey<String>('draft-cc'),
                  controller: ccController,
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(labelText: 'Cc'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey<String>('draft-subject'),
                  controller: subjectController,
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(labelText: 'Subject'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  key: const ValueKey<String>('draft-body'),
                  controller: bodyController,
                  onChanged: (_) => onChanged(),
                  minLines: 10,
                  maxLines: 18,
                  decoration: const InputDecoration(labelText: 'Draft body'),
                ),
                if (recipientsChanged || hasExternalRecipient) ...[
                  const SizedBox(height: AppSpacing.md),
                  _RecipientWarning(
                    changed: recipientsChanged,
                    external: hasExternalRecipient,
                  ),
                ],
                if (status != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    status!,
                    style: TextStyle(
                      color: statusIsError
                          ? AppColors.danger
                          : AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                MenuAnchor(
                  menuChildren: [
                    for (final transformation in DraftTransformation.values)
                      MenuItemButton(
                        onPressed: saving
                            ? null
                            : () => onTransform(transformation),
                        child: Text(_transformationLabel(transformation)),
                      ),
                  ],
                  builder: (context, controller, child) => OutlinedButton.icon(
                    onPressed: saving ? null : controller.open,
                    icon: const Icon(Icons.auto_fix_high, size: 17),
                    label: const Text('Transform'),
                  ),
                ),
                FilledButton.icon(
                  onPressed: saving ? null : onSave,
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: const Text('Save locally'),
                ),
                OutlinedButton.icon(
                  onPressed: saving ? null : onDiscard,
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Discard'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyAddress extends StatelessWidget {
  const _ReadOnlyAddress({required this.identity});

  final EmailAddress identity;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: const InputDecoration(labelText: 'From'),
    child: Text(identity.address),
  );
}

class _RecipientWarning extends StatelessWidget {
  const _RecipientWarning({required this.changed, required this.external});

  final bool changed;
  final bool external;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.sm),
    color: AppColors.warningSoft,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_outlined, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            [
              if (changed)
                'The recipient set differs from the generated reply.',
              if (external)
                'One or more recipients are outside your email domain.',
            ].join(' '),
          ),
        ),
      ],
    ),
  );
}

class _DraftDisclosures extends StatelessWidget {
  const _DraftDisclosures({required this.draft, required this.onEvidence});

  final LocalDraft draft;
  final ValueChanged<EvidenceRef> onEvidence;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.canvasLight,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadii.small),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.shield_outlined, size: 18, color: AppColors.secondary),
              SizedBox(width: AppSpacing.xs),
              Text('PREPARE ONLY', style: _overlineStyle),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text('This draft is local and cannot be sent from this app.'),
          _DisclosureSection(
            title: 'Questions addressed',
            emptyText: 'No questions were marked as addressed.',
            items: draft.questionsAddressed,
            onEvidence: onEvidence,
          ),
          _DisclosureSection(
            title: 'Commitments',
            emptyText: 'No material commitments identified.',
            items: draft.commitments,
            onEvidence: onEvidence,
          ),
          _DisclosureSection(
            title: 'Facts requiring confirmation',
            emptyText: 'No missing facts identified.',
            items: draft.factsRequiringConfirmation,
            onEvidence: onEvidence,
            warning: draft.factsRequiringConfirmation.isNotEmpty,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: draft.evidence.isEmpty
                ? null
                : () => onEvidence(draft.evidence.first),
            icon: const Icon(Icons.article_outlined, size: 17),
            label: Text(
              draft.evidence.length == 1
                  ? 'Evidence from 1 supporting message'
                  : 'Evidence from ${draft.evidence.length} supporting messages',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: 'Draft provenance: processed locally',
            child: Text(
              'Prepared locally${draft.provenance.model == null ? '' : ' | ${draft.provenance.model}'}',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DisclosureSection extends StatelessWidget {
  const _DisclosureSection({
    required this.title,
    required this.emptyText,
    required this.items,
    required this.onEvidence,
    this.warning = false,
  });

  final String title;
  final String emptyText;
  final List<EvidencedText> items;
  final ValueChanged<EvidenceRef> onEvidence;
  final bool warning;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: AppSpacing.md),
    padding: const EdgeInsets.only(top: AppSpacing.md),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: _overlineStyle.copyWith(
            color: warning ? AppColors.warning : AppColors.mutedInk,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (items.isEmpty)
          Text(emptyText, style: const TextStyle(color: AppColors.mutedInk))
        else
          for (final item in items) ...[
            Text(item.text),
            Wrap(
              spacing: AppSpacing.xxs,
              children: [
                for (var index = 0; index < item.evidence.length; index++)
                  TextButton.icon(
                    onPressed: () => onEvidence(item.evidence[index]),
                    icon: const Icon(Icons.article_outlined, size: 15),
                    label: Text('Evidence ${index + 1}'),
                  ),
              ],
            ),
          ],
      ],
    ),
  );
}

String _formatAddresses(List<EmailAddress> addresses) =>
    addresses.map((address) => address.address).join(', ');

List<EmailAddress>? _parseAddresses(String input) {
  if (input.trim().isEmpty) return <EmailAddress>[];
  final values = input.split(',').map((value) => value.trim()).toList();
  if (values.any((value) => !_looksLikeEmail(value))) return null;
  return values.map((address) => EmailAddress(address: address)).toList();
}

bool _looksLikeEmail(String value) {
  final at = value.indexOf('@');
  return at > 0 && at < value.length - 1 && !value.contains(' ');
}

String _domain(String address) => address.split('@').last.toLowerCase();

bool _sameAddressSet(List<EmailAddress> left, List<EmailAddress> right) {
  final leftSet = left.map((item) => item.address.toLowerCase()).toSet();
  final rightSet = right.map((item) => item.address.toLowerCase()).toSet();
  return leftSet.length == rightSet.length && leftSet.containsAll(rightSet);
}

String _transformationLabel(DraftTransformation transformation) =>
    switch (transformation) {
      DraftTransformation.shorter => 'Shorter',
      DraftTransformation.warmer => 'Warmer',
      DraftTransformation.clearer => 'Clearer',
      DraftTransformation.moreDirect => 'More direct',
    };

const _overlineStyle = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w800,
  color: AppColors.mutedInk,
);
