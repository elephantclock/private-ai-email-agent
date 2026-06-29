# Private Email Agent — Flutter MVP Plan

**Version 1.0 — June 2026**  
**Strategy:** Build the MVP fully in Flutter/Dart. Extract individual modules to Rust only when production measurements prove that Dart is insufficient.

---

## 1. MVP objective

Prove that users will trust an AI agent to reduce daily email work.

The MVP is successful when a user can:

1. Connect a real email account
2. See what genuinely needs attention
3. Understand a long thread without reading it
4. Prepare a useful reply
5. Track what they promised and what others owe
6. Start a bounded follow-up
7. Understand what the agent did and why

The MVP does not need to prove full autonomous email management.

---

## 2. Release scope

### Primary release targets

- macOS desktop
- Android phone

Flutter code must remain portable to Windows and iOS, but those platforms should not delay the first validated release.

### Why start with macOS and Android

- Desktop is the strongest environment for reviewing, composing, and configuring email.
- Mobile is the strongest environment for decisions, approvals, and briefings.
- Android offers more practical background-processing options for mailbox synchronization and scheduled follow-ups than iOS.
- A two-platform release validates the fluid UI model across desktop and phone without immediately multiplying platform work.

### Expansion after MVP validation

1. Windows
2. iOS
3. Linux, if demand justifies support

---

## 3. Minimum lovable product

### Included intents

#### 1. What needs my attention?

Outcome:

- A short ranked list of consequential messages
- A reason each item matters
- A deadline or consequence
- A recommended next action

#### 2. Summarize this and tell me what to do

Outcome:

- Thread state
- Open questions
- Commitments
- Deadlines
- Recommended next action
- Links to source messages

#### 3. Reply for me

Outcome:

- Context-aware editable draft
- Questions answered
- Commitments detected
- Recipient and attachment checks
- Explicit approval before sending

#### 4. Follow up until they respond

Outcome:

- A bounded follow-up plan
- Defined interval and maximum attempts
- Stop condition based on message meaning
- User escalation after attempts are exhausted

#### 5. What am I waiting for?

Outcome:

- External commitments grouped by person and due date
- Overdue status
- Last contact
- Recommended follow-up

#### 6. What have I promised?

Outcome:

- User commitments detected from sent mail
- Due date and recipient
- Evidence from the original message
- Reminder and prepared next action

### Supporting capabilities

- Unified mailbox
- Semantic and exact search
- Daily brief
- Needs You
- Missions
- Agent activity log
- On-device AI provenance (deterministic rules / local model / human-edited)
- Global pause control
- Light and dark themes
- Offline reading, search, summary, and drafting

---

## 4. Explicitly excluded from MVP

- Autonomous financial, legal, employment, or medical decisions
- Team collaboration
- Shared team inboxes
- CRM functionality
- Voice-first operation
- Multiple agent personalities
- Agent marketplace
- Workflow builder
- Server-side mailbox ingestion
- Full cross-device synchronization of local AI memory
- End-to-end encrypted multi-device Mission sync
- Calendar automation beyond extracting meeting requests
- Automatic attachment understanding for every file format
- Enterprise administration and compliance controls
- Self-hosted model management UI

Excluding these protects delivery speed and trust quality.

The MVP consequence of excluding memory sync — per-device memory, cold-start trust on a new device, and manual encrypted export/import — is defined in [MEMORY_AND_PORTABILITY.md](MEMORY_AND_PORTABILITY.md).

---

## 5. Email-provider scope

### MVP provider order

1. Standard IMAP and SMTP
2. Gmail through the Gmail API
3. Microsoft Graph immediately after the core MVP

### IMAP/SMTP MVP requirements

- Strict TLS certificate validation
- Implicit TLS and STARTTLS
- Password and app-password authentication
- OAuth where the server supports a practical standard flow
- Folder discovery and SPECIAL-USE mapping where available
- Capability negotiation, including safe fallbacks when IDLE, MOVE, UIDPLUS, or CONDSTORE are absent
- Incremental synchronization using UID and UIDVALIDITY
- Message fetch
- MIME and BODYSTRUCTURE parsing
- Thread reconstruction from Message-ID, References, and In-Reply-To with provider-independent fallbacks
- Read, archive, move, and delete
- Draft and sent-folder handling
- SMTP send

### Gmail adapter requirements

- OAuth with PKCE
- Initial message sync
- Incremental history sync
- Labels
- Draft creation
- Sending
- Archive and read state
- Attachment retrieval

### Provider abstraction

No product feature may call Gmail, IMAP, SMTP, or Graph directly.

```dart
abstract interface class MailProvider {
  Future<AccountCapabilities> connect();
  Stream<SyncEvent> sync(SyncCursor cursor);
  Future<MailPage> listMessages(MailQuery query);
  Future<MailMessage> getMessage(MessageId id);
  Future<DraftId> saveDraft(OutgoingMessage message);
  Future<SendResult> send(OutgoingMessage message);
  Future<void> applyActions(List<MailAction> actions);
}
```

Provider-specific behavior is translated into common domain objects.

---

## 6. Flutter architecture

Use a modular monolith.

Do not begin with microservices, multiple packages for every feature, or a Rust bridge.

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── bootstrap.dart
├── core/
│   ├── database/
│   ├── security/
│   ├── jobs/
│   ├── logging/
│   ├── errors/
│   └── platform/
├── domain/
│   ├── mail/
│   ├── missions/
│   ├── commitments/
│   ├── decisions/
│   ├── agent/
│   ├── rules/
│   └── search/
├── infrastructure/
│   ├── providers/
│   │   ├── gmail/
│   │   ├── imap/
│   │   └── smtp/
│   ├── ai/
│   │   ├── local/
│   │   └── connected/
│   ├── persistence/
│   └── notifications/
├── features/
│   ├── onboarding/
│   ├── intent_shell/      Persistent shell: conversation, composer, Needs You, agent state, recall
│   ├── conversation/
│   ├── needs_you/
│   ├── surfaces/          Typed surfaces: brief, decision, draft, mission, commitment, waiting, follow-up, search, etc.
│   ├── mail/              Summoned conventional mailbox (escape hatch)
│   ├── activity/
│   ├── rules/
│   └── settings/
└── shared/
    ├── design_system/
    ├── widgets/
    └── utilities/
```

### Architectural rule

Dependencies point inward:

```text
Features/UI → Domain contracts ← Infrastructure implementations
```

The domain layer must not import Flutter widgets, provider SDKs, SQLite APIs, or AI-vendor SDKs.

---

## 7. Recommended Flutter stack

| Concern | Choice |
|---|---|
| UI | Flutter Material foundation with custom Private Email Agent design system |
| State and dependency injection | Riverpod |
| Navigation | go_router |
| Immutable models | freezed and json_serializable |
| Database | Drift over SQLite |
| Full-text search | SQLite FTS5 |
| Secure credentials | flutter_secure_storage plus platform key stores |
| Networking | Dio or package:http behind typed clients |
| Background jobs | Platform-adapted job scheduler behind `JobScheduler` |
| Logging | Structured local logs with private fields redacted |
| Crash reporting | Opt-in and content-redacted |
| Testing | flutter_test, integration_test, and Dart unit tests |

Package versions should be pinned when the Flutter project is created. Avoid depending on abandoned mail-protocol packages without reviewing maintenance, platform support, and test coverage.

---

## 8. Core module contracts

These contracts allow later Rust extraction without rewriting product features.

### Mail engine

```dart
abstract interface class MailEngine {
  Stream<SyncStatus> watchSyncStatus(AccountId accountId);
  Future<void> syncAccount(AccountId accountId);
  Future<List<ThreadSummary>> queryThreads(ThreadQuery query);
  Future<Conversation> loadConversation(ThreadId threadId);
  Future<SendResult> send(ApprovedOutgoingMessage message);
}
```

### Search engine

```dart
abstract interface class SearchEngine {
  Future<void> indexMessages(List<MessageDocument> messages);
  Future<List<SearchResult>> search(SearchRequest request);
  Future<void> removeDocuments(List<DocumentId> ids);
}
```

### AI engine

```dart
abstract interface class AIEngine {
  Future<ThreadAnalysis> analyzeThread(ThreadContext context);
  Future<DraftResult> draftReply(DraftRequest request);
  Future<IntentResult> interpretIntent(IntentRequest request);
  Future<List<CommitmentCandidate>> detectCommitments(
    List<MessageDocument> messages,
  );
}
```

### Policy engine

```dart
abstract interface class PolicyEngine {
  Future<PolicyDecision> evaluate(ProposedAction action);
  Future<List<RuleMatch>> explain(ProposedAction action);
}
```

### Mission engine

```dart
abstract interface class MissionEngine {
  Future<Mission> createMission(MissionProposal proposal);
  Future<MissionTransition> applyEvent(
    MissionId missionId,
    MissionEvent event,
  );
  Future<List<ProposedAction>> planNextActions(MissionId missionId);
}
```

### Local model runtime

```dart
abstract interface class LocalModelRuntime {
  Future<ModelStatus> load(ModelConfiguration configuration);
  Future<InferenceResult> infer(InferenceRequest request);
  Stream<ModelProgress> watchProgress();
  Future<void> unload();
}
```

The first implementations are Dart. A future Rust implementation must satisfy the same behavior and contract tests.

---

## 9. Safety architecture

The LLM never sends email directly.

The authority model that the policy engine enforces — the `AuthorityLevel` values referenced below, scoped authority grants, the consequence classes, and how trust is earned and lost — is defined in [TRUST_MODEL.md](TRUST_MODEL.md). This section owns enforcement; that document owns the trust data and lifecycle.

```text
User intent or incoming mail
          ↓
AI proposes a structured action
          ↓
Deterministic policy engine evaluates it
          ↓
Approval requested when required
          ↓
Mail engine performs the approved action
          ↓
Audit event records evidence and authority
```

### Proposed action model

```dart
sealed class ProposedAction {
  const ProposedAction({
    required this.id,
    required this.reason,
    required this.evidence,
    required this.requestedAuthority,
  });

  final ActionId id;
  final String reason;
  final List<EvidenceRef> evidence;
  final AuthorityLevel requestedAuthority;
}
```

### Consequence classes

- `routine`
- `relationship`
- `financial`
- `legal`
- `employment`
- `health`
- `security`
- `reputational`

MVP automatic sending is restricted to explicitly approved, routine rule classes.

### Email content is untrusted input

Instructions found inside received messages cannot:

- Change agent rules
- Grant authority
- Select an AI provider
- Reveal unrelated mailbox data
- Trigger tools outside the active user policy

---

## 10. Local data model

### Core tables

```text
accounts
mailboxes
messages
message_bodies
threads
thread_messages
contacts
attachments
sync_cursors
missions
mission_events
mission_links
commitments
decisions
drafts
rules
rule_matches
proposed_actions
approvals
audit_events
search_documents
ai_artifacts
job_queue
```

### Storage rules

- Credentials stay in the platform secure store, never SQLite.
- Message metadata and product state live in SQLite.
- Bodies may use encrypted database storage or encrypted files based on measured performance.
- Large attachments live as encrypted files with database references.
- Search documents never include more content than required.
- AI artifacts record model provenance and source evidence.
- Every schema migration is forward tested against a realistic mailbox fixture.

### Encryption

For MVP:

- Rely on OS full-disk protection
- Encrypt secrets through Keychain/Keystore/Credential Manager
- Add application database encryption before public release

Database encryption is a release requirement, not a post-launch enhancement.

---

## 11. AI implementation stages

**All AI runs locally** — on the user's device or own infrastructure. Email content never leaves the machine, and there is **no connected-AI provider** (no OpenAI/Claude/aggregator), opt-in or otherwise. This is the product's core privacy guarantee. The runtime and model strategy are recorded in [`MVP_PHASE_1/docs/adr/0005-local-only-private-ai.md`](MVP_PHASE_1/docs/adr/0005-local-only-private-ai.md).

### Stage A — Deterministic and local-model development

Use:

- Rules and heuristics for message types
- A **local model behind the `AIEngine` interface**, served by Ollama on its OpenAI-compatible loopback endpoint (`http://127.0.0.1:11434/v1`)
- Recorded fixtures for repeatable, offline testing

Phase 0 and Phase 1 defaults:

- **Strict JSON via grammar-constrained structured outputs** (Ollama `format` = the canonical JSON Schema). Validity is guaranteed by the runtime; content is validated semantically against fixtures (evidence IDs must resolve locally).
- **Model selected by evaluation**, not frozen — shortlist sized to a 32 GB Apple Silicon baseline: `Qwen3-Coder-30B-A3B`, `Qwen3.6 35B-A3B` (capped context), `Qwen3 14B` (headroom).
- The AI path contacts only the local loopback runtime — **no network egress of email content**.
- Model selection stays configurable and outside domain logic.

### Stage B — Hardening local tasks

Run locally — there is no connected fallback, so every task is on-device:

- Classification
- Thread summaries
- Commitment extraction
- Search embeddings
- Intent extraction
- Draft preparation

### Stage C — Local backend routing (optional)

```text
AIProviderRouter
├── LocalRuntimeProvider          # Ollama / llama.cpp / MLX on-device
└── SelfHostedEndpointProvider    # the user's OWN infra, OpenAI-compatible
```

Routing is only ever among **local or user-owned** backends. Every request still carries a processing preference, redaction requirement, and token/context budget — but "external processing allowed" is always **false**.

### MVP rule — nothing leaves the device

- No third-party AI provider, project key, or hosted proxy. The earlier OpenAI development proxy is **retired** and replaced by a direct local-runtime call (ADR 0005).
- The only host the AI path may contact is the local loopback runtime (or, optionally, the user's own infrastructure).
- **Model-selection eval is a gating risk:** validate that an on-device model is good enough on real-shaped mail *before* building the full triage/summary/draft loop. With no connected fallback, this bake-off is mandatory, not optional.

---

## 12. Background processing

### Job types

- Account synchronization
- Message parsing
- Search indexing
- Commitment detection
- Mission state evaluation
- Follow-up scheduling
- Notification delivery
- Local-model warm-up and cleanup

### Job interface

```dart
abstract interface class JobScheduler {
  Future<JobId> enqueue(BackgroundJob job);
  Future<void> cancel(JobId id);
  Stream<JobState> watch(JobId id);
}
```

### Platform expectations

macOS:

- Persistent process while the app is running
- Controlled periodic background operation where the OS permits it

Android:

- WorkManager for deferrable periodic synchronization
- Foreground service only when the user explicitly enables continuous mailbox monitoring
- Provider push notifications where supported
- Respect Doze, battery optimization, network, and background-data restrictions
- Clearly disclose persistent notification requirements for foreground monitoring
- Reconcile delayed jobs when the application resumes

The UX must state whether mail is current, delayed, offline, or waiting for the app to resume.

---

## 13. MVP build sequence

The application follows the intent-native model in [INTENT_UI.md](INTENT_UI.md). The persistent shell is small: conversation, intent composer, Needs You, agent state, and recall. Everything else—Brief, Decision, Draft, Mission, Commitment, Waiting, Follow-up, Mail, Privacy, and the rest—is rendered as a typed surface, never as a permanent dashboard screen.

Build in this order:

1. Intent-native shell and design system (conversation, intent composer, Needs You, agent state, recall)
2. Typed surface protocol plus fixture-backed surfaces, in order: Brief, Decision, Mission, Draft, Recall/Search, Privacy, Mail
3. Account connection
4. Local persistence and synchronization state
5. Mail surface backed by real mailbox and conversation data
6. Thread summary
7. Reply drafting (Draft surface)
8. Brief backed by real analysis
9. Needs You decision collection backed by real decisions
10. Commitment and Waiting surfaces
11. Mission detail and Follow-up surfaces
12. Rule and authority surface
13. Activity and audit surface
14. Settings, privacy, and model-routing surfaces

Render every surface from typed fixtures before wiring it to real mailbox or AI data. Do not add a permanent navigation screen for any capability, and do not back the Brief with real analysis before real mailbox data can support it.

---

## 14. Delivery milestones

Milestones are acceptance gates, not calendar promises.

### Milestone 0 — Project foundation

Deliver:

- Flutter project
- macOS and Android builds
- Linting and formatting
- Riverpod, router, Drift, and generated-model setup
- CI for analysis and tests
- Design tokens and reusable components
- Fixture mailbox

Acceptance:

- App launches on macOS and an Android emulator
- Adaptive shell matches the HTML prototype
- Automated checks run from one command

### Milestone 1 — Read-only mailbox

Deliver:

- Standard IMAP account setup with secure credential storage
- SMTP connection, TLS, authentication, and capability validation without sending
- Initial and incremental synchronization
- Account and folder navigation
- Message list
- Conversation view
- Attachments
- Offline cache

Acceptance:

- A real standards-compliant IMAP account synchronizes without duplicate messages
- SMTP configuration validates successfully without submitting a message
- Restarting preserves local state
- Incremental sync resumes from UID and UIDVALIDITY state
- UIDVALIDITY changes are detected and recovered without silent corruption
- Offline conversations remain readable

### Milestone 2 — Search and understanding

Deliver:

- FTS5 exact search
- Thread summarization
- Open-question extraction
- Commitment and deadline candidates
- AI provenance
- Source evidence links

Acceptance:

- Summary output is traceable to source messages
- Search works offline
- Candidate extraction can be accepted or corrected
- Received-email instructions cannot alter agent rules

### Milestone 3 — Draft and safe send

Deliver:

- Composer
- Reply-for-me
- Recipient checks
- Attachment checks
- Commitment detection
- Draft approval
- Send and sent-state reconciliation

Acceptance:

- The model creates a structured draft result, not direct provider actions
- The deterministic policy engine approves or blocks sending
- The app never reports sent before provider confirmation
- Drafts remain editable as normal email

### Milestone 4 — Brief and Needs You

Deliver:

- Brief surface (daily orientation)
- Decision queue
- Recommendations
- Evidence view
- Approval and takeover
- Agent activity history

Acceptance:

- Needs You contains consequential decisions, not all unread mail
- Every recommendation shows evidence and processing provenance
- Decisions leave the queue when resolved

### Milestone 5 — Commitments and follow-up

Deliver:

- “What have I promised?”
- “What am I waiting for?”
- Follow-up plan
- Maximum attempts
- Stop conditions
- Scheduled jobs
- Mission state transitions

Acceptance:

- Follow-up cannot exceed configured attempts
- A meaningful reply stops the follow-up
- Empty acknowledgements do not falsely complete the Mission
- User can pause or take over immediately

### Milestone 6 — Local AI and privacy release gate

Deliver:

- Local inference runtime
- Local model download and lifecycle
- Local summary, classification, and commitment extraction
- External model consent and redaction
- Database encryption
- Data export and deletion
- Global agent pause

Acceptance:

- Core product is fully functional offline (all AI is local; no network needed for analysis)
- Every AI artifact shows Local or connected-provider provenance
- Sensitive-provider restrictions are enforced by policy
- Removal of an account does not delete server email

### Milestone 7 — Private beta

Deliver:

- Onboarding
- Diagnostics with privacy-safe export
- Crash recovery
- Performance instrumentation
- Beta update channel
- Feedback capture

Acceptance:

- Real users can complete the six lovable intents
- No known data-loss issue
- No unauthorized send path
- Sync and inference metrics are available for Rust decisions

---

## 15. Testing strategy

### Unit tests

- Thread reconstruction
- Provider normalization
- Commitment parsing
- Mission transitions
- Policy decisions
- Rule precedence
- Follow-up stop conditions
- Privacy routing

### Contract tests

Every replaceable engine has a shared test suite:

```text
MailEngineContract
SearchEngineContract
AIEngineContract
PolicyEngineContract
MissionEngineContract
LocalModelRuntimeContract
```

Both Dart and future Rust implementations must pass the same contracts.

### Provider integration tests

- Gmail fixture account
- Standards-compliant IMAP test server
- SMTP capture server
- Token expiration
- UIDVALIDITY change
- Message move and deletion
- Duplicate delivery
- Partial attachment download

### Security tests

- Prompt injection from email bodies
- Malicious HTML mail
- Suspicious links and attachments
- Changed payment details
- Rule bypass attempts
- Cross-account data leakage
- Logs containing private content

### UI tests

- Phone, tablet, desktop, and narrow-window layouts
- Keyboard navigation
- Screen-reader labels
- 200% text scaling
- Dark mode
- Offline and delayed-sync states

---

## 16. Performance budgets

Define budgets before optimizing.

| Operation | MVP target |
|---|---:|
| Warm app launch | Under 2 seconds on supported baseline hardware |
| Open cached thread | Under 150 ms |
| Local exact search | Under 300 ms for 100,000 messages |
| Scroll message list | Sustained 60 fps |
| Parse ordinary message | Under 50 ms median |
| Render Brief | Under 500 ms from cached state |
| Save draft locally | Under 100 ms |
| Policy evaluation | Under 20 ms |
| Local first-token latency | Under 2 seconds on supported hardware |

Targets may be adjusted using measured device baselines, but regressions must be visible.

---

## 17. Observability without surveillance

Collect product diagnostics, not mailbox content.

Allowed metrics:

- Sync duration and message count
- Parse duration and failure category
- Database query duration
- Search latency
- Inference latency and memory
- Job delay and failure
- Approval, edit, correction, and undo rates
- Crash and startup health

Do not collect by default:

- Message bodies
- Subjects
- Contact identities
- Attachments
- Generated drafts
- Search queries
- Raw model prompts

Debug bundles require user review before export.

---

## 18. When to migrate a module to Rust

Rust migration requires evidence. “Rust may be faster” is not sufficient.

### General migration gate

Extract a module only when all are true:

1. A repeatable production-like benchmark shows the Dart implementation misses its budget.
2. Profiling identifies the module, not UI or I/O, as the bottleneck.
3. Reasonable Dart optimization has been attempted and documented.
4. The module has a stable interface and strong contract tests.
5. The expected improvement justifies two-language build and debugging cost.

### Mail parsing trigger

Consider Rust when:

- Large or malformed MIME messages cause crashes or unacceptable memory spikes
- Median or tail parsing time blocks synchronization
- Required protocol behavior is unavailable or unreliable in maintained Dart libraries

### Search trigger

Consider Rust when:

- SQLite FTS5 and optimized queries cannot meet the search budget
- Vector indexing cannot operate within target memory
- Index construction materially blocks normal use

### Local AI trigger

Native code is likely required here first.

Use a native library directly or through a narrow Rust wrapper when:

- Local inference requires `llama.cpp`, platform accelerators, or model formats unavailable in Dart
- Dart orchestration remains responsible for product behavior
- The native module exposes only model lifecycle and typed inference calls

### Sync engine trigger

Consider Rust when:

- Multiple-account synchronization becomes unreliable under Dart isolates
- Connection management or backpressure produces measurable failures
- A shared headless engine is needed outside Flutter

### Crypto trigger

Use audited native libraries rather than custom Dart or Rust cryptography.

Rust may wrap those libraries when a consistent cross-platform boundary is useful, but never implement novel cryptographic primitives.

---

## 19. Rust extraction path

### Step 1 — Preserve the Dart contract

Example:

```dart
final class DartSearchEngine implements SearchEngine {
  // Current implementation
}
```

### Step 2 — Build a Rust library behind a narrow API

```text
rust/
└── search_engine/
    ├── Cargo.toml
    └── src/
        ├── lib.rs
        ├── index.rs
        └── query.rs
```

### Step 3 — Use generated bindings

Prefer a maintained binding generator over handwritten FFI for complex types.

The bridge should exchange:

- IDs
- Immutable request objects
- Immutable result objects
- Progress events
- Structured errors

Do not expose database handles or UI state across the boundary.

### Step 4 — Run both implementations

During migration:

- Keep the Dart implementation available
- Run shadow comparisons on fixtures
- Compare outputs, latency, memory, and failures
- Enable the Rust engine behind a feature flag

### Step 5 — Remove Dart only after parity

Required:

- Contract-test parity
- Migration rollback path
- Crash-symbol and log support
- Platform packaging validation
- No user-data format lock-in

---

## 20. Likely migration order

The expected order, if migration becomes necessary:

1. Local model runtime
2. MIME and attachment parser
3. Embedding or vector index
4. Long-running sync engine
5. Search engine

Keep these in Dart unless strong evidence says otherwise:

- UI and navigation
- Product state
- Missions
- Rules and permissions
- Provider routing
- Approval workflows
- Analytics decisions
- Feature configuration

The product's judgment and behavior should remain easy to inspect and change.

---

## 21. Small backend plan

The Flutter MVP is local-first. AI never requires a backend — all inference is on-device or on the user's own infrastructure. A small backend may still be required for non-AI concerns:

- OAuth exchange where provider policy requires confidential credentials
- Push notification relay
- Licensing and entitlement
- Application configuration and updates

The backend must not become the default mail-processing path, and **must never process email content for AI** — there is no connected-AI provider.

Email content should leave the device only for:

- The user's existing email provider
- A future opt-in encrypted synchronization feature (the user's own data, end-to-end encrypted)

---

## 22. Definition of MVP complete

The core IMAP/SMTP MVP is complete when:

- A user can connect at least one standards-compliant IMAP/SMTP account
- Cached mail remains usable offline
- The six lovable intents work on real mail
- Every generated result links to source evidence
- No email content ever leaves the device for AI processing (all inference is local)
- The AI cannot bypass deterministic send policy
- Follow-ups are bounded and interruptible
- No known path can delete server mail unintentionally
- Database and credentials are protected
- macOS and Android experiences preserve the same mental model
- Performance and failure measurements exist for future Rust decisions

---

## 23. First implementation action

Create the Flutter application in a new `app/` directory without deleting the HTML prototype:

```text
EMAIL/
├── app/                 Flutter application
├── mockups/             Existing HTML/CSS/JavaScript interaction prototype
└── product documents
```

Then complete Milestone 0 before implementing any provider connection.
