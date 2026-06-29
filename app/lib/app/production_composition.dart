import 'package:http/http.dart' as http;
import 'package:private_email_agent/account/account.dart';
import 'package:private_email_agent/ai/infrastructure/ai_infrastructure.dart';
import 'package:private_email_agent/app/live_workspace_controller.dart';
import 'package:private_email_agent/draft/draft.dart';
import 'package:private_email_agent/mail/infrastructure/mail_infrastructure.dart';
import 'package:private_email_agent/persistence/persistence.dart';
import 'package:private_email_agent/sync/sync.dart';
import 'package:private_email_agent/thread/thread.dart';
import 'package:private_email_agent/triage/triage.dart';

/// Owns production resources and wires the existing application services into
/// the live workspace controller.
final class ProductionComposition {
  ProductionComposition({AppDatabase? database, http.Client? httpClient})
    : _database = database ?? AppDatabase(),
      _httpClient = httpClient ?? http.Client() {
    final accounts = DriftAccountsRepository(_database);
    final accountConfigs = DriftMailAccountConfigStore(_database);
    final credentials = SecureCredentialStore(
      const FlutterSecureStorageSecretStore(),
    );
    final accountConfiguration = AccountConfigurationService(
      credentials: credentials,
      accountStore: accountConfigs,
      accounts: accounts,
    );
    final provider = EnoughMailMailProvider(
      credentials: credentials,
      accountStore: accountConfigs,
    );
    final cache = DriftMailCacheRepository(_database);
    final analyses = DriftAnalysesRepository(_database);
    final drafts = DriftDraftsRepository(_database);
    final feedback = DriftFeedbackRepository(_database);
    final analyzer = OllamaAiAnalyzer(
      client: _httpClient,
      timeout: const Duration(minutes: 3),
      // Headroom for a full Needs You list over a real-sized context: several
      // detailed items plus thread/draft analyses can exceed the 4096 default
      // and truncate the JSON (then nothing persists). think:'low' keeps the
      // reasoning small, so this rarely runs to the cap.
      maxOutputTokens: 6144,
    );
    final threadContext = ThreadContextBuilder(cache: cache);
    final draftContext = DraftContextBuilder(
      threadContextBuilder: threadContext,
    );

    controller = LiveWorkspaceController(
      accounts: accounts,
      accountConfiguration: accountConfiguration,
      connectAccount: ConnectAccountUseCaseImpl(
        mailProvider: provider,
        accountService: accountConfiguration,
      ),
      synchronizeMailbox: MailboxSyncService(provider: provider, cache: cache),
      cache: cache,
      analyses: analyses,
      messageContent: MessageContentService(provider: provider, cache: cache),
      refreshTriage: RefreshTriageUseCaseImpl(
        // Bound the live triage prompt: the builder defaults (30 threads × 20
        // messages × 4000 chars) produce a ~12k-token prompt from a real inbox,
        // which makes gpt-oss run long and exhaust its output budget (truncated
        // JSON, ~2 min latency). These bounds are EMPIRICALLY VERIFIED on the
        // real example.com inbox: ~8.4k-token prompt, completes in ~15s, persists
        // an evidence-backed result. (A wider 24-thread variant re-inflated the
        // prompt to ~14.5k tokens and re-broke triage, so coverage cannot be
        // widened without also raising the analyzer output budget — and watching
        // latency.)
        //
        // TRADEOFF (tune + validate during P11-T03 dogfood): recency-ordered
        // threads past 12, and messages older than the newest 4 in a thread,
        // are not seen by triage — watch for missed "Needs You" items. To widen
        // coverage, raise maxThreads AND OllamaAiAnalyzer.maxOutputTokens
        // together and re-measure latency against a real inbox.
        contextBuilder: TriageContextBuilder(
          cache: cache,
          maxThreads: 12,
          maxMessagesPerThread: 4,
          maxCharsPerMessage: 1200,
        ),
        analyzer: analyzer,
        analyses: analyses,
      ),
      analyzeThread: AnalyzeThreadUseCaseImpl(
        contextBuilder: threadContext,
        analyzer: analyzer,
        analyses: analyses,
      ),
      prepareDraft: PrepareDraftUseCaseImpl(
        contextBuilder: draftContext,
        analyzer: analyzer,
      ),
      transformDraft: TransformDraftUseCaseImpl(
        contextBuilder: draftContext,
        analyzer: analyzer,
      ),
      drafts: drafts,
      triageFeedback: SaveTriageFeedbackService(repository: feedback),
      threadFeedback: SaveThreadAnalysisFeedbackService(repository: feedback),
    );
  }

  final AppDatabase _database;
  final http.Client _httpClient;
  late final LiveWorkspaceController controller;

  Future<void> close() async {
    _httpClient.close();
    await _database.close();
  }
}
