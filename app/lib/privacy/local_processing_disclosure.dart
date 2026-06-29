import 'package:private_email_agent/ai/domain/ai_domain.dart';

/// Privacy disclosure derived from the authoritative provenance attached to an
/// analysis or draft. Phase 1 has no connected-processing variant.
final class LocalProcessingDisclosure {
  const LocalProcessingDisclosure({
    required this.source,
    required this.createdAt,
    required this.includedMessageCount,
    required this.runtime,
    required this.model,
  });

  factory LocalProcessingDisclosure.fromProvenance(AiProvenance provenance) {
    return LocalProcessingDisclosure(
      source: switch (provenance.kind) {
        AiProvenanceKind.localAi => 'Local AI',
        AiProvenanceKind.deterministicRules => 'Local rules',
        AiProvenanceKind.humanEdited => 'Human edited',
      },
      createdAt: provenance.createdAt,
      includedMessageCount: provenance.includedMessageIds.length,
      runtime: provenance.runtime,
      model: provenance.model,
    );
  }

  final String source;
  final DateTime createdAt;
  final int includedMessageCount;
  final String? runtime;
  final String? model;

  bool get sharedExternally => false;

  String get scopeLabel => switch (includedMessageCount) {
    0 => 'No mailbox messages included',
    1 => '1 mailbox message processed locally',
    _ => '$includedMessageCount mailbox messages processed locally',
  };
}
