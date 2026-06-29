import 'package:private_email_agent/ai/domain/ai_domain.dart';
import 'package:private_email_agent/core/domain/domain.dart';
import 'package:private_email_agent/mail/domain/mail_domain.dart';

enum FeedbackTargetType { triageResult, triageItem, threadAnalysis, draft }

enum FeedbackKind {
  mattered,
  didNotNeedMe,
  importantMissing,
  incorrectFact,
  missedQuestion,
  wrongNextAction,
  incorrectDeadlineOrCommitment,
}

final class AccountRecord {
  const AccountRecord({
    required this.id,
    required this.displayName,
    required this.emailAddress,
    required this.createdAt,
  });

  final AccountId id;
  final String displayName;
  final EmailAddress emailAddress;
  final DateTime createdAt;
}

enum AccountDataKind {
  secureStoreSecrets,
  mailCache,
  analyses,
  drafts,
  feedback,
  accountMetadata,
}

/// Exact result of a local account-erasure attempt.
///
/// Partial completion is a successful, inspectable outcome rather than an
/// opaque exception. [remaining] tells the UI what still exists and therefore
/// what a retry must remove.
final class AccountRemovalReport {
  const AccountRemovalReport({
    required this.accountId,
    required this.removed,
    required this.remaining,
    this.failures = const <AccountDataKind, DomainFailure>{},
  });

  final AccountId accountId;
  final Set<AccountDataKind> removed;
  final Set<AccountDataKind> remaining;
  final Map<AccountDataKind, DomainFailure> failures;

  bool get complete => remaining.isEmpty;
}

final class CachedThread {
  const CachedThread({required this.threadId, required this.messages});

  final ThreadId threadId;
  final List<MailMessageEnvelope> messages;
}

enum AnalysisFreshness { fresh, stale }

/// A thread analysis together with the cache state that produced it.
///
/// A stale result remains usable when refreshing after new mail fails. Callers
/// can distinguish that state and show the refresh failure without discarding
/// the previous analysis.
final class ThreadAnalysisState {
  const ThreadAnalysisState({
    required this.analysis,
    required this.freshness,
    required this.wasContextTruncated,
    required this.missingBodyMessageIds,
    this.refreshFailure,
  });

  final ThreadAnalysisResult analysis;
  final AnalysisFreshness freshness;
  final bool wasContextTruncated;
  final List<MessageId> missingBodyMessageIds;
  final DomainFailure? refreshFailure;
}

final class LocalDraft {
  const LocalDraft({
    required this.id,
    required this.threadId,
    required this.fromIdentity,
    required this.to,
    required this.cc,
    required this.subject,
    required this.bodyText,
    required this.questionsAddressed,
    required this.commitments,
    required this.factsRequiringConfirmation,
    required this.evidence,
    required this.version,
    required this.baseline,
    required this.updatedAt,
    required this.provenance,
  }) : assert(version > 0);

  final DraftId id;
  final ThreadId threadId;
  final EmailAddress fromIdentity;
  final List<EmailAddress> to;
  final List<EmailAddress> cc;
  final String subject;
  final String bodyText;
  final List<EvidencedText> questionsAddressed;
  final List<EvidencedText> commitments;
  final List<EvidencedText> factsRequiringConfirmation;
  final List<EvidenceRef> evidence;
  final int version;
  final DraftBaseline baseline;
  final DateTime updatedAt;
  final AiProvenance provenance;

  int get initialGeneratedLength => baseline.bodyText.length;

  int get currentLength => bodyText.length;

  bool get recipientsChanged =>
      !_addressSetsEqual(to, baseline.to) ||
      !_addressSetsEqual(cc, baseline.cc);

  bool get subjectChanged => subject != baseline.subject;

  bool get bodyChanged => bodyText != baseline.bodyText;

  bool get commitmentsChanged => !_stringsEqual(
    commitments.map((item) => item.text).toList(),
    baseline.commitmentTexts,
  );
}

/// The locally retained generated state used to calculate edit metrics.
///
/// Draft text is already local mailbox-derived state. This baseline never
/// leaves the local database and avoids content telemetry for edit metrics.
final class DraftBaseline {
  const DraftBaseline({
    required this.generatedAt,
    required this.to,
    required this.cc,
    required this.subject,
    required this.bodyText,
    required this.commitmentTexts,
  });

  final DateTime generatedAt;
  final List<EmailAddress> to;
  final List<EmailAddress> cc;
  final String subject;
  final String bodyText;
  final List<String> commitmentTexts;
}

final class FeedbackRecord {
  const FeedbackRecord({
    required this.targetType,
    required this.targetId,
    required this.kind,
    required this.analysisCreatedAt,
    required this.createdAt,
    this.note,
  });

  final FeedbackTargetType targetType;
  final String targetId;
  final FeedbackKind kind;
  final DateTime analysisCreatedAt;
  final DateTime createdAt;
  final String? note;
}

bool _addressSetsEqual(List<EmailAddress> left, List<EmailAddress> right) {
  final leftSet = left.map((item) => item.address.toLowerCase()).toSet();
  final rightSet = right.map((item) => item.address.toLowerCase()).toSet();
  return leftSet.length == rightSet.length && leftSet.containsAll(rightSet);
}

bool _stringsEqual(List<String> left, List<String> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index += 1) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}
