import 'package:flutter/material.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/surfaces/design/design.dart';

class SafeCachedMessageView extends StatelessWidget {
  const SafeCachedMessageView({
    required this.envelope,
    required this.content,
    super.key,
    this.highlightEvidence = false,
  });

  final MailMessageEnvelope envelope;
  final NormalizedMessageContent content;
  final bool highlightEvidence;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Cached message from ${envelope.from.address}',
      child: Container(
        decoration: BoxDecoration(
          color: highlightEvidence ? AppColors.primarySoft : AppColors.surface,
          border: Border.all(
            color: highlightEvidence ? AppColors.agent : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.secondarySoft,
                    foregroundColor: AppColors.secondary,
                    child: Text(_initials(envelope.from)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          envelope.from.displayName ?? envelope.from.address,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          envelope.from.address,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _dateLabel(envelope.receivedAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SelectableText(
                content.sanitizedDisplayText,
                style: const TextStyle(fontSize: 16, height: 1.55),
              ),
            ),
            if (content.attachments.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final attachment in content.attachments)
                      Chip(
                        avatar: const Icon(Icons.attach_file, size: 16),
                        label: Text(
                          '${attachment.fileName} (${attachment.sizeBytes} bytes)',
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(Icons.image_not_supported_outlined, size: 16),
                  SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Remote images and active content are blocked.',
                      style: TextStyle(fontSize: 12, color: AppColors.mutedInk),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(EmailAddress address) {
    final source = address.displayName ?? address.address;
    final parts = source.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}
