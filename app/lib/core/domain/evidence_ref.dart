import 'domain_ids.dart';

/// A locally validated pointer to message evidence for an AI or rules claim.
final class EvidenceRef {
  const EvidenceRef({
    required this.messageId,
    this.excerpt,
    this.startOffset,
    this.endOffset,
  }) : assert(
         (startOffset == null && endOffset == null) ||
             (startOffset != null &&
                 endOffset != null &&
                 startOffset >= 0 &&
                 endOffset >= startOffset),
       );

  factory EvidenceRef.fromJson(Map<String, Object?> json) {
    final startOffset = json['start_offset'];
    final endOffset = json['end_offset'];

    return EvidenceRef(
      messageId: MessageId.fromJson(json['message_id']! as String),
      excerpt: json['excerpt'] as String?,
      startOffset: startOffset == null ? null : startOffset as int,
      endOffset: endOffset == null ? null : endOffset as int,
    );
  }

  final MessageId messageId;
  final String? excerpt;
  final int? startOffset;
  final int? endOffset;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'message_id': messageId.toJson(),
      if (excerpt != null) 'excerpt': excerpt,
      if (startOffset != null) 'start_offset': startOffset,
      if (endOffset != null) 'end_offset': endOffset,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EvidenceRef &&
            other.messageId == messageId &&
            other.excerpt == excerpt &&
            other.startOffset == startOffset &&
            other.endOffset == endOffset;
  }

  @override
  int get hashCode {
    return Object.hash(messageId, excerpt, startOffset, endOffset);
  }
}
