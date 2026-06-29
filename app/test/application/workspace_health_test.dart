import 'package:flutter_test/flutter_test.dart';
import 'package:private_email_agent/application/application.dart';
import 'package:private_email_agent/core/domain/domain.dart';

void main() {
  const policy = WorkspaceHealthPolicy();

  test('mail outage keeps cached content available and marks it offline', () {
    final health = policy.evaluate(
      cachedContentAvailable: true,
      failure: const DomainFailure(
        category: FailureCategory.imapUnavailable,
        message: 'mail server unavailable',
        retryable: true,
      ),
    );

    expect(health.availability, WorkspaceAvailability.offlineCached);
    expect(health.canUseCachedContent, isTrue);
    expect(health.retryable, isTrue);
  });

  test('local AI outage keeps cached analysis but reports partial state', () {
    final health = policy.evaluate(
      cachedContentAvailable: true,
      failure: const DomainFailure(
        category: FailureCategory.localAiUnavailable,
        message: 'local runtime unavailable',
        retryable: true,
      ),
    );

    expect(health.availability, WorkspaceAvailability.partialCached);
    expect(health.canUseCachedContent, isTrue);
  });

  test('partial folder sync preserves cache and reports every failure', () {
    final health = policy.evaluate(
      cachedContentAvailable: true,
      partialFailures: const <DomainFailure>[
        DomainFailure(
          category: FailureCategory.sync,
          message: 'Sent did not refresh',
          code: 'folder_sync_failed',
        ),
        DomainFailure(
          category: FailureCategory.parse,
          message: 'one message could not be parsed',
          code: 'message_parse_failed',
        ),
      ],
    );

    expect(health.availability, WorkspaceAvailability.partialCached);
    expect(health.failures, hasLength(2));
    expect(health.canUseCachedContent, isTrue);
  });

  test('a failure without cached content is unavailable', () {
    final health = policy.evaluate(
      cachedContentAvailable: false,
      failure: const DomainFailure(
        category: FailureCategory.storage,
        message: 'cache could not be opened',
      ),
    );

    expect(health.availability, WorkspaceAvailability.unavailable);
    expect(health.canUseCachedContent, isFalse);
  });
}
