import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/repository_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/persistence/persistence.dart'
    hide LocalDraft;

import 'draft_test_support.dart';

void main() {
  const codec = DraftCodec();

  test('round-trips complete draft state and edit baseline', () {
    final original = localDraft();
    final result = codec.fromJson(codec.toJson(original));
    final restored = (result as DomainSuccess<LocalDraft>).value;

    expect(restored.id, original.id);
    expect(restored.threadId, original.threadId);
    expect(restored.fromIdentity, original.fromIdentity);
    expect(restored.to, original.to);
    expect(restored.subject, original.subject);
    expect(restored.bodyText, original.bodyText);
    expect(
      restored.questionsAddressed.single.text,
      original.questionsAddressed.single.text,
    );
    expect(restored.commitments.single.text, original.commitments.single.text);
    expect(restored.evidence.single.messageId, const MessageId('message_1'));
    expect(restored.baseline.bodyText, original.baseline.bodyText);
    expect(restored.initialGeneratedLength, original.bodyText.length);
    expect(restored.provenance.model, 'gpt-oss:20b');
  });

  test('rejects an unknown payload version', () {
    final json = DraftCodec().toJson(localDraft());
    json['payload_version'] = '2.0';

    expect(
      (codec.fromJson(json) as DomainFailureResult<LocalDraft>).failure.code,
      'draft_payload_version',
    );
  });
}
