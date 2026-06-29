/// Product-owned opaque identifier types.
///
/// These wrap app-issued IDs so provider identifiers such as IMAP UIDs, local
/// database row IDs, or model transport IDs do not leak into domain contracts.
abstract class DomainId {
  const DomainId(this.value) : assert(value.length > 0);

  final String value;

  String toJson() => value;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other.runtimeType == runtimeType &&
            other is DomainId &&
            other.value == value;
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => value;
}

final class AccountId extends DomainId {
  const AccountId(super.value);

  factory AccountId.fromJson(String value) => AccountId(value);
}

final class FolderId extends DomainId {
  const FolderId(super.value);

  factory FolderId.fromJson(String value) => FolderId(value);
}

final class MessageId extends DomainId {
  const MessageId(super.value);

  factory MessageId.fromJson(String value) => MessageId(value);
}

final class ThreadId extends DomainId {
  const ThreadId(super.value);

  factory ThreadId.fromJson(String value) => ThreadId(value);
}

final class DraftId extends DomainId {
  const DraftId(super.value);

  factory DraftId.fromJson(String value) => DraftId(value);
}
