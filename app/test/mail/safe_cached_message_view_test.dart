import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';
import 'package:private_email_agent/surfaces/mail/mail.dart';

void main() {
  const messageId = MessageId('message_1');
  final envelope = MailMessageEnvelope(
    id: messageId,
    accountId: const AccountId('account_1'),
    folderId: const FolderId('inbox_1'),
    subject: 'Quarterly review',
    from: const EmailAddress(
      address: 'sender@example.com',
      displayName: 'Example Sender',
    ),
    to: const <EmailAddress>[EmailAddress(address: 'user@example.com')],
    sentAt: DateTime.utc(2026, 6, 27, 8),
    receivedAt: DateTime.utc(2026, 6, 27, 8, 1),
    flags: const <MailFlag>{MailFlag.seen},
    hasAttachments: true,
  );

  const content = NormalizedMessageContent(
    messageId: messageId,
    normalizedPlainText: 'Review the attached report.',
    sanitizedDisplayText:
        '<script>run()</script> Review the attached report. '
        '<img src="https://tracker.example/pixel.png">',
    attachments: <AttachmentMetadata>[
      AttachmentMetadata(
        fileName: 'report.pdf',
        contentType: 'application/pdf',
        sizeBytes: 4096,
      ),
    ],
  );

  testWidgets('renders cached content as inert selectable text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafeCachedMessageView(envelope: envelope, content: content),
        ),
      ),
    );

    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.textContaining('<script>run()</script>'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(
      find.text('Remote images and active content are blocked.'),
      findsOneWidget,
    );
  });

  testWidgets('shows sender, attachment metadata, and evidence semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafeCachedMessageView(
            envelope: envelope,
            content: content,
            highlightEvidence: true,
          ),
        ),
      ),
    );

    expect(find.text('Example Sender'), findsOneWidget);
    expect(find.text('sender@example.com'), findsOneWidget);
    expect(find.text('report.pdf (4096 bytes)'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Cached message from sender@example.com',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
