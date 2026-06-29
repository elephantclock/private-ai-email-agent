import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/privacy/privacy.dart';

void main() {
  test('discloses exact local runtime, model, and bounded message scope', () {
    final disclosure = LocalProcessingDisclosure.fromProvenance(
      AiProvenance(
        kind: AiProvenanceKind.localAi,
        createdAt: DateTime.utc(2026, 6, 28),
        runtime: 'ollama',
        model: 'gpt-oss:20b',
        includedMessageIds: const <MessageId>[
          MessageId('message_1'),
          MessageId('message_2'),
        ],
      ),
    );

    expect(disclosure.source, 'Local AI');
    expect(disclosure.runtime, 'ollama');
    expect(disclosure.model, 'gpt-oss:20b');
    expect(disclosure.scopeLabel, '2 mailbox messages processed locally');
    expect(disclosure.sharedExternally, isFalse);
  });
}
