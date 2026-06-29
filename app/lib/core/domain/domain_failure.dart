enum FailureCategory {
  configuration,
  dns,
  tls,
  authentication,
  unsupportedTlsMode,
  imapUnavailable,
  smtpUnavailable,
  rateLimited,
  temporaryServer,
  parse,
  sync,
  localAiUnavailable,
  aiSchema,
  aiEvidence,
  storage,
  permission,
  offline,
  unknown,
}

sealed class DomainResult<T> {
  const DomainResult();

  bool get isSuccess => this is DomainSuccess<T>;
  bool get isFailure => this is DomainFailureResult<T>;
}

final class DomainSuccess<T> extends DomainResult<T> {
  const DomainSuccess(this.value);

  final T value;
}

final class DomainFailureResult<T> extends DomainResult<T> {
  const DomainFailureResult(this.failure);

  final DomainFailure failure;
}

final class DomainFailure {
  const DomainFailure({
    required this.category,
    required this.message,
    this.code,
    this.retryable = false,
    this.context = const <String, String>{},
  });

  factory DomainFailure.fromJson(Map<String, Object?> json) {
    final rawContext = json['context'];
    final context = <String, String>{};
    if (rawContext != null) {
      for (final entry in (rawContext as Map<String, Object?>).entries) {
        context[entry.key] = entry.value! as String;
      }
    }

    return DomainFailure(
      category: FailureCategory.values.byName(json['category']! as String),
      message: json['message']! as String,
      code: json['code'] as String?,
      retryable: json['retryable']! as bool,
      context: context,
    );
  }

  final FailureCategory category;
  final String message;
  final String? code;
  final bool retryable;
  final Map<String, String> context;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'category': category.name,
      'message': message,
      if (code != null) 'code': code,
      'retryable': retryable,
      if (context.isNotEmpty) 'context': context,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DomainFailure &&
            other.category == category &&
            other.message == message &&
            other.code == code &&
            other.retryable == retryable &&
            _mapsEqual(other.context, context);
  }

  @override
  int get hashCode {
    return Object.hash(
      category,
      message,
      code,
      retryable,
      Object.hashAllUnordered(context.entries),
    );
  }
}

bool _mapsEqual(Map<String, String> a, Map<String, String> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
