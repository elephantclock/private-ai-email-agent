# Private Email Agent — Intent-Native UI

**Version 1.0 — June 2026**  
**Concept:** A conversational communication workspace that summons the right interface for each intent.

The visual, motion, component, accessibility, and implementation standards for this model are defined in [INTENT_DESIGN_SYSTEM.md](INTENT_DESIGN_SYSTEM.md).

The major-screen interactive mockups are available at [mockups/intent/index.html](mockups/intent/index.html).

---

## 1. Reimagined product

Private Email Agent should not begin as an inbox, dashboard, or chatbot.

It should begin as a **calm intent window**:

> What would you like handled?

The user speaks, types, forwards, shares, selects, or drops something into the window. The agent understands the intended outcome and responds in one of three ways:

1. **Answers directly**
2. **Handles the work and reports the result**
3. **Summons a trusted interactive surface**

The interface expands only when the work requires it.

```text
Intent
  ↓
Understanding
  ↓
Plan and authority check
  ↓
Answer, action, or temporary surface
  ↓
Outcome and evidence
```

This is not chat added to email. Email becomes one of the systems operated through the intent window.

---

## 2. The persistent shell

Only five elements are permanent:

### 1. Conversation

The working history between the user and agent.

It contains:

- User intents
- Agent interpretations
- Results
- Decisions
- Summoned interfaces
- Outcome receipts

### 2. Intent composer

Text, voice, files, screenshots, selected messages, or shared content.

Placeholder:

> Ask, delegate, or find anything…

### 3. Needs You

A small exception counter containing decisions that cannot safely proceed without the user.

### 4. Agent state

Shows:

- Local, connected, or offline
- Working, waiting, or paused
- Current authority
- Active background outcomes

### 5. Recall

A universal way to retrieve Mail, Missions, people, documents, rules, and activity.

Everything else is summoned.

---

## 3. Default screen

### Desktop

```text
┌──────────────────────────────────────────────────────────────────┐
│ Private Email Agent        Needs You 3       Local · Approve   NA │
├──────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Good afternoon.                                                 │
│  Two decisions need you. Six outcomes are moving.                │
│                                                                  │
│  [Decision summary]  [Waiting summary]  [Promise due tomorrow]   │
│                                                                  │
│  You                                                             │
│  What am I waiting for?                                          │
│                                                                  │
│  Agent                                                           │
│  You are waiting for 6 items. Two are overdue.                   │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │ Summoned waiting surface                                   │  │
│  │ People · promised item · due date · next action            │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
├──────────────────────────────────────────────────────────────────┤
│ ✦ Ask, delegate, or find anything…              🎙  Attach   →   │
└──────────────────────────────────────────────────────────────────┘
```

### Phone

```text
┌──────────────────────────────┐
│ Private Agent   Needs You 3  │
├──────────────────────────────┤
│                              │
│ Conversation and             │
│ summoned surface             │
│                              │
│                              │
├──────────────────────────────┤
│ Ask, delegate, or find…  🎙  │
└──────────────────────────────┘
```

Phone shows one focused surface at a time. Desktop may place a surface beside the conversation when comparison is useful.

---

## 4. The home state is a briefing, not a dashboard

When the user returns, the agent opens with a compact orientation:

> **Your email is under control.**
>
> 2 decisions need you.  
> 1 promise is due tomorrow.  
> 6 outcomes are moving.  
> 18 routine messages were handled.

Suggested intents:

- Review what needs me
- Show what I am waiting for
- Handle today’s email
- Continue where I left off

The briefing disappears naturally into conversation after the user acts.

No permanent cards, analytics, or navigation grid are required.

### First run (before any analysis exists)

The returning-user briefing above assumes history. A new user has none, so the cold-start home is different and is the highest-stakes screen in the product — it must earn the first delegation.

The first run is not a settings wizard. It is a short, honest sequence:

1. **Connect** one mailbox (and explain that mail is read locally; nothing is sent and nothing leaves the device without a visible choice).
2. **Observe** — while the first sync and analysis run, the home shows the **Loading skeleton** of the briefing (design system §13), with plain progress ("Reading your recent mail · this stays on your device").
3. **First orientation** — the briefing appears as soon as there is something true to say, even if small.
4. **One safe demonstration** — offer a single low-stakes intent the user can watch end to end ("Show me what needs me" or "Summarize this thread"), so the first experience is the agent being *useful and observable*, not configured.

The agent begins at **observe / advise authority only** (see [TRUST_MODEL.md](TRUST_MODEL.md) §8 cold start). It proposes; it does not act autonomously until the user grants authority. Onboarding's job is to reach the first *trustworthy* moment — the first safe action, the first escalation — defined in [PRODUCT_SOUL.md](PRODUCT_SOUL.md) ("Moments that define the product"), not to collect preferences up front.

Empty states throughout the product follow the same posture (design system §13 Empty): an empty Needs You reads "Nothing needs you right now," not as a failure.

---

## 5. Typed surfaces

The agent never generates arbitrary UI. It selects from a finite, product-designed surface system.

### Core surfaces

| Surface | Used for |
|---|---|
| `AnswerSurface` | Direct explanations and mailbox questions |
| `BriefSurface` | Daily orientation and status |
| `DecisionSurface` | Approval, choice, risk, and escalation |
| `DraftSurface` | New messages and replies |
| `ConversationSurface` | Full email thread |
| `SearchSurface` | Messages, documents, people, and semantic retrieval |
| `MissionSurface` | Multi-step outcomes |
| `CommitmentSurface` | What the user promised |
| `WaitingSurface` | What others owe |
| `FollowUpSurface` | Cadence, attempts, and stop condition |
| `ComparisonSurface` | Quotes, documents, terms, or versions |
| `DocumentSurface` | Attachment reading and extraction |
| `ScheduleSurface` | Availability and meeting decisions |
| `TaskSurface` | Actions, owners, and deadlines |
| `ContactSurface` | Person and relationship context |
| `RuleSurface` | Agent behavior and authority |
| `PrivacySurface` | Local versus connected processing |
| `ActivitySurface` | Audit and agent history |
| `MailSurface` | Conventional mailbox |
| `ComposeSurface` | Fully manual composition |
| `SettingsSurface` | Accounts, models, storage, and notifications |

These surfaces cover the complete identified intent catalog. Future intents are compositions of existing surfaces before they justify new UI primitives.

---

## 6. Surface anatomy

Every summoned surface follows the same structure:

```text
┌────────────────────────────────────────┐
│ Outcome or question                    │
│ Context · state · provenance           │
├────────────────────────────────────────┤
│ Essential information                  │
│                                        │
│ Interactive controls appropriate       │
│ to this surface                        │
├────────────────────────────────────────┤
│ Evidence · authority · why             │
├────────────────────────────────────────┤
│ Primary action   Secondary   Take over │
└────────────────────────────────────────┘
```

Every surface must expose:

- What it represents
- Current state
- Relevant scope
- Processing provenance
- Available actions
- Evidence
- Agent authority
- Manual takeover

---

## 7. Surface lifecycle

A surface has five states:

1. **Preview** — compact result inside conversation
2. **Expand** — full interactive view
3. **Pin** — remains visible while the conversation continues
4. **Complete** — collapses into an outcome receipt
5. **Recall** — can be reopened from conversation or search

Example:

```text
User: Get three quotes for office insurance.

Agent:
I will contact the approved providers, collect comparable
terms, and stop before making a commitment.

[Mission preview]

Later:
[Comparison surface]

After user choice:
[Outcome receipt: Provider selected; approval sent]
```

The conversation remains readable because completed surfaces collapse into concise receipts.

---

## 8. Intent resolution

The agent normalizes every request into:

```text
Goal
Scope
Constraints
Authority
Completion condition
Escalation condition
Privacy policy
```

### Simple intent

> Find the latest contract.

Response:

- Search result
- Direct link to document
- Why it is considered latest

No plan confirmation is needed.

### Reversible action

> Archive these receipts.

Response:

- Action completed
- Count and scope
- Undo

### Consequential action

> Accept their revised terms.

Response:

- Interpretation
- Changed obligations
- Decision surface
- Explicit approval

### Multi-step outcome

> Resolve the damaged shipment.

Response:

- Proposed mission
- Completion condition
- Authority boundary
- Plan
- Start action

The UI complexity follows consequence, not sentence length.

---

## 9. Intent-to-surface mapping

### Triage

| Intent | Primary surface |
|---|---|
| Handle today’s email | Brief + Activity receipts |
| What needs me? | Decision collection |
| Show urgent mail | Search collection |
| Clear routine messages | Action preview + outcome receipt |
| Unsubscribe me | Selection + confirmation |

### Understanding

| Intent | Primary surface |
|---|---|
| Summarize this | Answer |
| What do I need to do? | Answer + Task |
| Explain what changed | Comparison |
| Extract deadlines | Commitment/Task collection |
| Build a timeline | Mission timeline |

### Communication

| Intent | Primary surface |
|---|---|
| Reply for me | Draft |
| Make it shorter | Draft transformation |
| Decline politely | Draft |
| Send now | Send approval |
| Correct a sent message | Draft + consequence notice |

### Follow-up

| Intent | Primary surface |
|---|---|
| Follow up until they respond | Follow-up plan |
| What am I waiting for? | Waiting collection |
| Notify me if they do not reply | Follow-up plan |
| Stop following up | Action receipt |

### Commitments and tasks

| Intent | Primary surface |
|---|---|
| What have I promised? | Commitment collection |
| Create a task | Task |
| Assign this | Task + Draft |
| Show overdue work | Task collection |

### Outcomes

| Intent | Primary surface |
|---|---|
| Handle this outcome | Mission |
| Collect three quotes | Mission + Comparison |
| Resolve a dispute | Mission |
| Arrange travel | Mission + Schedule + Document |

### Search and memory

| Intent | Primary surface |
|---|---|
| Find the thing I remember | Search |
| Who agreed to this? | Answer + evidence |
| Show my history with this person | Contact |
| Find unresolved threads | Search collection |

### Privacy and control

| Intent | Primary surface |
|---|---|
| Which model is running? | Privacy |
| What left my device? | Activity + Privacy |
| Never send about money | Rule |
| Pause all actions | Agent-state confirmation |

### Traditional email

| Intent | Primary surface |
|---|---|
| Show my inbox | Mail |
| Open sent mail | Mail |
| Compose manually | Compose |
| Manage folders | Mail |

---

## 10. Surface composition for future intents

Future capabilities should compose surfaces.

Example:

> Renew my insurance.

The agent may compose:

```text
Mission
├── Search: current policy
├── Document: extract renewal terms
├── Draft: request renewal quote
├── Follow-up: wait for insurer
├── Comparison: current versus renewal
└── Decision: approve or negotiate
```

Example:

> Hire the best candidate from this group.

The system must not invent a “hiring AI” interface. It composes:

```text
Mission
├── Document collection
├── Comparison
├── Evidence
├── Human decision
└── Draft communication
```

Policy may forbid the agent from making the final employment decision.

This compositional model supports new domains without redesigning the shell.

---

## 11. Three interaction modes

### Conversation mode

Best for:

- Questions
- Direct commands
- Short results
- Voice use
- Continuing context

### Focus mode

A single surface occupies the workspace.

Best for:

- Decisions
- Draft editing
- Document review
- Phone interaction

### Studio mode

Conversation and one or more pinned surfaces coexist.

Best for:

- Desktop comparison
- Complex Missions
- Reviewing evidence while drafting
- Rule and policy configuration

The user can move between modes without losing context.

---

## 12. Desktop composition

### Default

One centered conversation column, approximately 760px wide.

### Surface expanded

```text
┌──────────────────────┬───────────────────────────────────────────┐
│ Conversation         │ Active surface                            │
│                      │                                           │
│ Intent and result    │ Decision, draft, mail, document, mission │
│ history              │                                           │
└──────────────────────┴───────────────────────────────────────────┘
```

### Studio mode

```text
┌────────────────┬──────────────────────────┬──────────────────────┐
│ Conversation   │ Primary surface          │ Evidence / secondary │
│                │                          │ surface              │
└────────────────┴──────────────────────────┴──────────────────────┘
```

The agent does not automatically open multiple panes unless simultaneous context materially helps.

---

## 13. Mobile composition

### Default

- Compact header
- Conversation
- Persistent voice/text composer
- Needs You counter

### Summoned surface

The surface becomes a full-screen card with:

- Back to conversation
- State and provenance
- Main interaction
- Sticky primary action

### Minimized surface

The surface becomes a compact chip above the composer:

> Draft to Kareem · Ready

The user can continue talking without losing it.

### Voice

Holding the microphone begins a scoped command:

> “Tell Kareem 2 July works, but confirm there is no extra cost.”

The agent displays:

```text
Reply to Kareem

✓ Accept 2 July
✓ Confirm no additional cost
✕ Do not accept new charges

[Send] [Edit]
```

Voice never bypasses visual confirmation for consequential actions.

---

## 14. Predefined intent launcher

Natural language is primary, but users need discoverability.

Opening the composer shows contextual suggestions:

### No selected context

- Handle today’s email
- What needs me?
- What am I waiting for?
- What have I promised?
- Find something
- Show my inbox

### Thread selected

- Summarize
- Tell me what to do
- Reply for me
- Follow up
- Create a Mission

### Document selected

- Summarize
- Compare
- Extract terms
- Check sensitive data
- Draft a response

### Mission selected

- What is blocking this?
- Take the next step
- Change the deadline
- Pause
- Show activity

Suggestions teach capability without restricting language.

---

## 15. Needs You

Needs You remains persistent because conversation alone cannot safely represent asynchronous exceptions.

It is a counter and a focused collection—not a notification feed.

### It contains only

- Decisions
- Approval requests
- Security risks
- Failed consequential actions
- Ambiguity blocking an outcome
- Deadlines that cannot safely wait

### It does not contain

- Routine completions
- New-mail notifications
- Successful synchronization
- Every prepared draft
- Agent activity

Selecting Needs You summons a `DecisionCollectionSurface`.

---

## 16. Notification architecture

### In conversation

Record:

- Completed actions
- Mission progress
- Draft preparation
- Routine exceptions

These appear as quiet outcome receipts.

### Needs You

Notify inside the product when the user must act.

### Operating-system notification

Use only for:

- Time-sensitive decision
- Security risk
- User-requested reminder
- Consequential failure
- Important Mission completion

### Activity

Record everything meaningful for audit.

Governing rule:

> Notify when the user must act. Record when the agent acts.

---

## 17. Conversation memory

Conversation is not one endless transcript.

It is segmented by:

- Day
- Mission
- Person
- Decision
- User-created topic

The system may collapse routine history:

> 18 routine actions completed today.

Expanding shows individual receipts.

Users can ask:

- What did we decide about Falcon?
- Continue the insurance renewal.
- Show what you handled yesterday.

The agent retrieves structured objects, not merely old chat text.

---

## 18. Recall and navigation

The product still requires navigation, but it becomes **recall**, not permanent application chrome.

Open with:

- Keyboard shortcut
- Swipe
- Search button
- “Show…”

Recall categories:

- Recent
- Needs You
- Missions
- Mail
- People
- Documents
- Drafts
- Rules
- Activity
- Settings

Desktop may show Recall as a command palette or compact rail. Mobile uses a sheet.

Frequently used destinations may be pinned, but the default remains conversation.

---

## 19. Mail as a summoned instrument

The full mailbox remains necessary.

It is summoned when the user says:

- Show my inbox
- Browse mail from Leila
- Open sent messages
- Let me handle this manually

`MailSurface` provides:

- Accounts and folders
- Message list
- Conversation
- Search
- Compose
- Archive, move, delete, label, spam

It can occupy the whole workspace and feel like a conventional email client.

The agent remains available contextually but does not obstruct manual work.

---

## 20. Trust architecture

Every agent contribution carries compact provenance:

- Deterministic rule
- Local model (on-device)
- Human edited

All processing is local; provenance never names an external provider, because there is none.

Every action supports:

- Why?
- Evidence
- Rule used
- Data shared
- Undo or correction
- Take over

For consequential actions, show an interpretation contract:

```text
You asked me to:
✓ Accept delivery on 2 July
✓ Confirm no additional charge
✕ Make no other commitment
```

The user approves meaning, not merely prose.

---

## 21. Agent progress

Do not stream internal chain-of-thought.

Show a compact operational state:

```text
Reviewing 8 related messages
Finding the latest attachment
Checking your rules
Preparing a reply
```

For longer outcomes:

```text
Mission: Collect three quotes
2 of 3 received · Next follow-up Thursday
```

The user sees progress and blockers without implementation noise.

---

## 22. Error and uncertainty surfaces

Errors are also typed surfaces.

### Recoverable error

> The reply was not sent because Gmail needs to be reconnected. Your draft is saved locally.

Actions:

- Reconnect
- Keep draft

### Ambiguity

> I found two possible current contracts.

Surface:

- Side-by-side candidates
- Evidence for each
- User selection

### Unsupported intent

> I cannot make the payment, but I can verify the invoice, prepare approval, and track confirmation.

Offer safe adjacent actions.

### Repair (an autonomous action was wrong)

The hardest case is not a blocked action — it is one the agent already took under its authority that turns out wrong. The product must repair, never conceal. Two distinct paths, chosen by whether the action is reversible:

**Reversible action → undo.**
Archiving, labeling, moving, or a still-staged draft can be reverted directly.

> I archived 6 receipts. That was wrong — they were not receipts.
> [Undo all] [Show them]

**Already sent → forward correction.**
A sent message cannot be unsent. The agent does not pretend otherwise. It surfaces the consequence honestly and offers a correcting message.

> I sent the supplier a confirmation for 2 July. You've told me that was wrong.
> A message has already been delivered — it cannot be recalled.
> [Draft a correction] [Show what was sent] [Take over]

Every repair surface must:

- State plainly what happened and that it was wrong, leading with the consequence.
- Distinguish *reversed* from *cannot be reversed* — never imply an unsend.
- Link to the evidence and the authority that allowed the action.
- **Demote the authority that permitted it.** A repaired autonomous action is a trust-loss trigger: per [TRUST_MODEL.md](TRUST_MODEL.md) §10, the correcting action lowers (or, for a violation, revokes) the grant that authorized the original. Repair and trust-loss are one mechanism, not two.

This is the UI form of the "Correct a sent message" intent (§9) and of the product's repair principle in [PRODUCT_SOUL.md](PRODUCT_SOUL.md).

---

## 23. Structured surface protocol

The agent returns typed structures, not markup.

```json
{
  "response_type": "surface",
  "surface": "decision",
  "version": 1,
  "title": "Approve revised delivery date",
  "state": "needs_user",
  "provenance": {
    "provider": "local",
    "sources": ["message_128", "inventory_note_8"]
  },
  "content": {
    "summary": "The supplier cannot meet the original date.",
    "recommendation": "accept_2_july",
    "options": [
      {
        "id": "accept_2_july",
        "label": "2 July",
        "consequence": "No additional cost"
      },
      {
        "id": "expedite",
        "label": "28 June",
        "consequence": "AED 1,200 additional cost"
      }
    ]
  },
  "actions": [
    {"id": "approve", "style": "primary"},
    {"id": "edit", "style": "secondary"},
    {"id": "take_over", "style": "quiet"}
  ]
}
```

Flutter maps this structure to a tested component.

Unknown surface versions degrade to a safe text answer with no external action.

---

## 24. Extensibility model

A future intent is supported when the system can define:

1. Domain objects involved
2. Read operations
3. Proposed actions
4. Consequence class
5. Completion condition
6. Required surface composition

New surface primitives should be rare.

Most product expansion should add:

- New domain adapters
- New action types
- New policies
- New compositions of existing surfaces

This keeps the interface coherent as capabilities grow.

---

## 25. MVP adaptation

The conversation-first MVP needs these surfaces:

1. Brief
2. Decision
3. Draft
4. Thread
5. Search
6. Commitment
7. Waiting
8. Follow-up
9. Mission
10. Activity
11. Privacy
12. Mail

Initial persistent shell:

- Conversation
- Intent composer
- Needs You
- Agent state
- Recall

This satisfies the six lovable intents while preserving a path to the complete catalog.

---

## 26. Product advantages

### Lower interface burden

Users do not navigate before expressing what they want.

### Better mobile fit

Conversation and one focused surface work naturally on a phone.

### Future capability without navigation growth

New intents do not require adding permanent tabs.

### Stronger differentiation

The product behaves like an agent, not an email client with an AI sidebar.

### Preserved trust

Typed surfaces keep decisions, evidence, and actions deterministic.

---

## 27. Risks

### Chat can hide discoverability

Mitigation:

- Contextual intent suggestions
- Recall
- Daily brief
- Visible examples during onboarding

### Chat history can become cluttered

Mitigation:

- Collapse completed surfaces into receipts
- Group routine work
- Segment by Mission and day

### Agent interpretation can be wrong

Mitigation:

- Interpretation contract
- Consequence-based confirmation
- Evidence
- Manual takeover

### Users may want direct manipulation

Mitigation:

- Every surface is interactive
- Mail can occupy the full workspace
- Keyboard and selection actions remain available

### Generated UI can become inconsistent

Mitigation:

- Typed surface protocol
- Fixed design-system components
- No arbitrary model-generated markup

---

## 28. Recommended product direction

Use the intent-native shell as the default experience.

Keep the existing Today, Needs You, Missions, and Mail concepts, but change their role:

| Existing concept | Intent-native role |
|---|---|
| Today | Opening brief inside conversation |
| Needs You | Persistent exception counter and decision surface |
| Missions | Recallable outcome objects |
| Mail | Summoned conventional mailbox |
| Activity | Summoned audit history |
| Rules | Summoned policy editor |

This preserves the product model while removing permanent interface weight.

---

## 29. Final test

The interface must handle any supported intent by answering:

1. Can this be answered directly?
2. Can this be handled safely and reported?
3. Which trusted surface is required?
4. What authority is needed?
5. What evidence must remain visible?
6. How does the user take over?
7. What object persists after the surface closes?

The interface is future-proof when new capabilities expand what the agent can do without expanding what the user must learn.
