import 'package:private_email_agent/application/repositories.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

final class MessageContentService {
  const MessageContentService({
    required MailProvider provider,
    required MailCacheRepository cache,
  }) : _provider = provider,
       _cache = cache;

  final MailProvider _provider;
  final MailCacheRepository _cache;

  Future<DomainResult<NormalizedMessageContent>> call(
    MessageId messageId, {
    bool allowNetwork = true,
  }) async {
    final cached = await _cache.loadMessageContent(messageId);
    if (cached is DomainSuccess<NormalizedMessageContent>) return cached;
    final cacheFailure =
        (cached as DomainFailureResult<NormalizedMessageContent>).failure;
    if (!allowNetwork || cacheFailure.code != 'content_not_cached') {
      return cached;
    }

    final loaded = await _provider.loadMessageContent(messageId);
    if (loaded is DomainFailureResult<NormalizedMessageContent>) return loaded;
    final content = (loaded as DomainSuccess<NormalizedMessageContent>).value;
    final saved = await _cache.cacheMessageContent(content);
    if (saved is DomainFailureResult<void>) {
      return DomainFailureResult<NormalizedMessageContent>(saved.failure);
    }
    return DomainSuccess<NormalizedMessageContent>(content);
  }
}
