# Private Email Agent — Intent Design System

**Version 2.0 — June 2026**  
**Design direction:** Calm intent-native UI with expressive hierarchy, adaptive surfaces, restrained glass, and visible trust.

---

## 1. Design thesis

Private Email Agent should feel less like software the user operates and more like a private communication environment that forms around the current intent.

The permanent interface is deliberately small:

- Conversation
- Intent composer
- Needs You
- Agent state
- Recall

Everything else appears as a trusted, typed surface.

### Core principle

> **Interface follows intent. Complexity appears only when consequence requires it.**

### Influences

The system combines:

- Calm and quiet UI
- Conversation plus canvas
- Material 3 Expressive hierarchy and motion
- Restrained Liquid Glass layering
- Warm editorial minimalism
- Adaptive composition
- Operational state visibility
- Personalization with stable boundaries

These are interpreted as product principles, not copied visual styles.

---

## 2. Experience qualities

| Quality | Expression |
|---|---|
| Private | Warm protected spaces, visible local processing, no surveillance aesthetic |
| Calm | Limited chrome, quiet transitions, low notification pressure |
| Capable | Strong typography, decisive actions, clear operational states |
| Adaptive | Surfaces change composition without changing meaning |
| Tactile | Controlled spring motion and responsive interaction feedback |
| Transparent | Evidence, authority, provenance, and undo remain accessible |
| Human-controlled | Consequential intent is confirmed before external action |

---

## 3. Visual concept

### Quiet intelligence

The application uses warm neutral space as its default state. Color appears when the product needs to communicate:

- Agent activity
- Human attention
- Privacy
- Connected processing
- Risk
- Completion

The interface should never look permanently “AI active.”

### Content and control layers

Use three visual layers:

1. **Content layer** — opaque, stable, highly readable
2. **Surface layer** — interactive cards, editors, decisions, and collections
3. **Control layer** — temporary floating composer, recall, menus, and overlays

Glass treatment is allowed only on the control layer.

---

## 4. Color system

### 4.1 Brand colors

| Token | Hex | Role |
|---|---:|---|
| `private-900` | `#1E2519` | Deepest structure and pressed state |
| `private-800` | `#2D3628` | Primary brand and desktop structure |
| `private-700` | `#394633` | Elevated dark surface |
| `agent-600` | `#B58B2F` | Accessible agent emphasis on light surfaces |
| `agent-500` | `#C29B40` | Agent activity and selected intelligence |
| `agent-400` | `#D4AA4F` | Dark-mode agent emphasis |
| `attention-600` | `#A85C2F` | Human decision and approval |
| `attention-500` | `#C06E3F` | Warm expressive accent |

### 4.2 Warm neutrals

| Token | Hex | Role |
|---|---:|---|
| `canvas-50` | `#FAF7F1` | Lightest background |
| `canvas-100` | `#F5F0E8` | Main application canvas |
| `canvas-200` | `#EEE8DE` | Secondary grouped area |
| `canvas-300` | `#E8DCC6` | Selected or emphasized warm surface |
| `surface` | `#FFFFFF` | Reading and editing surface |
| `ink-950` | `#171915` | Primary text |
| `ink-700` | `#4D514B` | Secondary strong text |
| `ink-500` | `#71766E` | Metadata |
| `border-300` | `#D0C9BB` | Strong boundary |
| `border-200` | `#E2DDD3` | Quiet divider |

### 4.3 Semantic colors

| Token | Hex | Meaning |
|---|---:|---|
| `local-600` | `#2F6B55` | Local processing and protected state |
| `success-600` | `#247A50` | Completed and safely handled |
| `warning-600` | `#9A641A` | Delay, uncertainty, or waiting |
| `danger-600` | `#B23A35` | Security, destructive action, or failure |
| `info-600` | `#356F8A` | Neutral information |

### 4.4 Soft semantic surfaces

| State | Background |
|---|---:|
| Local | `#E3EEE8` |
| Success | `#E4F0E9` |
| Agent | `#F3ECD8` |
| Attention | `#F5E8DE` |
| Warning | `#F5ECD9` |
| Danger | `#F6E4E2` |
| Information | `#E4EDF1` |

### Color rules

- Green is structural and private, not a generic success color.
- Gold means agent-selected, agent-generated, or agent-active.
- Cognac means human judgment is required.
- All AI is on-device; provenance distinguishes deterministic rules, local-AI output, and human-edited content — never an external provider, because there is none.
- Red is reserved for actual risk, failure, or destructive action.
- Never communicate status using color alone.
- Do not use blue-purple AI gradients.
- Do not place body text directly on translucent backgrounds.

---

## 5. Dark mode

| Element | Dark value |
|---|---:|
| Canvas | `#151814` |
| Secondary canvas | `#1B2019` |
| Surface | `#222720` |
| Raised surface | `#293027` |
| Primary text | `#F5F0E8` |
| Secondary text | `#B8B5AD` |
| Border | `#3C4438` |
| Agent emphasis | `#D4AA4F` |
| Selected surface | `#333A2F` |

Dark mode should remain warm and low-glare. Avoid pure black and saturated neon states.

---

## 6. Typography

### Families

```css
--font-display: "Plus Jakarta Sans", "DM Sans", sans-serif;
--font-body: "Inter", -apple-system, BlinkMacSystemFont, sans-serif;
--font-arabic: "IBM Plex Sans Arabic", "Noto Sans Arabic", sans-serif;
--font-mono: "JetBrains Mono", "SFMono-Regular", monospace;
```

### Scale

| Token | Size / line height | Weight | Use |
|---|---|---:|---|
| `micro` | 11 / 16 | 600 | Compact metadata |
| `caption` | 12 / 17 | 500 | Provenance and timestamps |
| `label` | 13 / 18 | 700 | Controls and badges |
| `body-sm` | 14 / 21 | 400 | Supporting UI |
| `body` | 16 / 25 | 400 | Conversation and email |
| `body-lg` | 18 / 28 | 400 | Lead explanation |
| `title-sm` | 20 / 27 | 700 | Surface title |
| `title-md` | 26 / 33 | 700 | Focus view title |
| `title-lg` | 36 / 42 | 800 | Briefing headline |
| `display` | 52 / 57 | 800 | Desktop opening statement |

### Typography behavior

- Use editorial headings to carry hierarchy.
- Prefer sentence case.
- Headings use tight tracking between `-0.02em` and `-0.04em`.
- Conversation and email body remain at least 16px.
- Keep reading content between 60 and 75 characters per line.
- Use all caps only for short state labels.
- Mono is restricted to headers, identifiers, and audit details.

---

## 7. Shape language

Material 3 Expressive encourages differentiated shape. Use it with restraint.

| Shape | Radius | Use |
|---|---:|---|
| Precise | `6px` | Tables, dense controls, evidence |
| Standard | `10px` | Buttons, inputs, list selection |
| Surface | `14px` | Typed surfaces and panels |
| Focus | `20px` | Mobile sheets and major decision surfaces |
| Capsule | `9999px` | Status, filters, and compact context |

### Shape rules

- Stable reading surfaces use 10–14px radii.
- Temporary controls may use capsule geometry.
- Consequential surfaces should look more structured, not softer.
- Avoid placing every item in an isolated rounded card.
- Do not use irregular playful shapes for security, financial, or legal work.

---

## 8. Spacing

Use a 4px base:

```text
4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96
```

### Responsive variables

```css
--page-gutter: clamp(16px, 3vw, 48px);
--surface-padding: clamp(16px, 2vw, 24px);
--section-gap: clamp(24px, 4vw, 64px);
--conversation-width: 760px;
--reading-width: 720px;
```

Whitespace communicates calm and grouping. Do not use it to hide weak hierarchy.

---

## 9. Elevation and materials

### Opaque surfaces

Most product content uses:

- Opaque background
- 1px warm border
- Little or no shadow

### Elevation

| Token | Value | Use |
|---|---|---|
| `level-1` | `0 1px 2px rgba(30,37,25,.06)` | Resting surface |
| `level-2` | `0 6px 18px rgba(30,37,25,.09)` | Menu or pinned surface |
| `level-3` | `0 18px 48px rgba(30,37,25,.16)` | Modal and command layer |
| `agent-glow` | `0 5px 20px rgba(194,155,64,.20)` | Temporary AI focus |

### Restrained glass

Allowed for:

- Intent composer
- Recall palette
- Floating toolbar
- Temporary navigation
- Context menu

Glass specification:

```css
background: color-mix(in srgb, var(--surface) 88%, transparent);
backdrop-filter: blur(18px) saturate(115%);
border: 1px solid rgba(255,255,255,.28);
```

Never use glass for:

- Email body
- Long-form text
- Decision consequences
- Financial values
- Evidence
- Privacy disclosure

Always provide an opaque fallback.

---

## 10. Persistent shell

### Conversation

Default workspace with:

- Opening brief
- User intents
- Agent responses
- Surface previews
- Outcome receipts

### Intent composer

Persistent and visually prominent without becoming a floating sparkle button.

Contains:

- Text
- Voice
- Attach
- Current context
- Submit

### Needs You

Persistent compact counter:

```text
Needs You  3
```

It uses cognac only when items exist.

### Agent state

Examples:

- Local · Ready
- Working · 3 messages
- Waiting · 2 outcomes
- Local model · Qwen3
- Offline · fully available
- Paused

### Recall

Keyboard, search, or gesture access to all durable objects.

---

## 11. Conversation design

Do not render every message as a chat bubble.

### User intent

- Compact
- Right-aligned or distinctly indented
- Warm selected background
- Plain language

### Agent response

- Left-aligned editorial content
- No avatar repeated on every response
- Direct answer first
- Evidence and actions below

### Outcome receipt

Collapsed stable object:

```text
✓ Reply sent to Kareem
Waiting for collection date · Local
```

### Grouped routine activity

```text
18 routine actions handled
```

Expand only on request.

---

## 12. Typed surface taxonomy

All surfaces inherit the same structural contract:

- Title
- State
- Provenance
- Body
- Evidence
- Authority
- Actions
- Takeover

### Surface families

#### Information

- Answer
- Brief
- Search
- Contact
- Document
- Conversation

#### Action

- Draft
- Compose
- Task
- Schedule
- Follow-up

#### Outcome

- Mission
- Commitment
- Waiting
- Activity

#### Consequence

- Decision
- Comparison
- Privacy
- Rule
- Error

#### Escape hatch

- Mail
- Settings

---

## 13. Surface visual states

### Loading

- Use a content-shaped skeleton, not a spinner, whenever the final layout is known.
- Skeleton blocks use `canvas-200` on light, raised surface on dark, with a single slow shimmer (respect reduced motion: hold static).
- Show real operational progress (§17) instead of a skeleton when the agent is actively working, e.g. "Reviewing 8 related messages."
- Never animate a skeleton longer than a few seconds without switching to a labeled progress or a recoverable error.

### Preview

- Inline in conversation
- Maximum 420px height before expansion
- Shows state and primary action

### Expanded

- Full focus on mobile
- Side-by-side with conversation on desktop

### Pinned

- Fixed workspace pane
- Retains current selection and edits

### Complete

- Collapses into an outcome receipt

### Empty

- A calm, branded state — not an apology and not a blank panel.
- States plainly that nothing is here yet and why that is good ("Nothing needs you right now."), or offers the one action that creates the first item.
- Never an illustration-heavy "zero data" placeholder; the absence of work is itself the reassuring message for this product.
- Distinguish *genuinely empty* (no items) from *nothing matched a filter* (offer to clear the filter).

### Offline

- The surface remains fully readable from cache; never blank it.
- Mark staleness honestly with a compact banner ("Showing cached mail · last synced 2h ago").
- Actions that require connectivity are queued, not failed, and labeled as queued.
- Use `warning` semantics, never `danger` — offline is expected, not an error.

### Blocked

- Shows blocker, consequence, and safe next options
- Never relies on red alone

---

## 14. Buttons and actions

### Primary

Deep green fill on light mode. Agent gold fill on dark mode.

Use once per decision region.

### Agent action

Gold fill with deep-green text.

Examples:

- Draft reply
- Analyze
- Compare
- Continue Mission

### Secondary

Opaque surface with strong border.

### Quiet

Text or low-emphasis control:

- Why?
- Evidence
- Take over
- View activity

### Destructive

Outlined red by default. Filled red only in final confirmation.

### Consequential action labeling

Use explicit outcomes:

- Send reply
- Accept 2 July
- Delete local copy

Avoid vague labels:

- Continue
- Okay
- Confirm

---

## 15. Inputs

### Intent composer

- Minimum height: 56px desktop, 52px mobile
- Expands to multiline
- Displays selected context
- Shows voice state
- Shows local or connected provenance before submission when relevant

### Text inputs

- Opaque
- 1px border
- Gold focus ring
- Persistent label for consequential information

### Selection

Selected objects reveal contextual intent suggestions.

### Voice

Voice states:

- Ready
- Listening
- Interpreting
- Confirm meaning
- Acting

Do not use animated waveforms continuously. Use a restrained pulse while listening.

---

## 16. Motion system

Motion explains:

- Where a surface came from
- Whether an action is pending
- What became selected
- What completed
- What remains in progress

### Timing

| Token | Duration | Use |
|---|---:|---|
| Instant | `90ms` | Press and toggle |
| Fast | `160ms` | Hover and focus |
| Standard | `260ms` | Surface expansion |
| Emphasis | `420ms` | Mode transition |
| Progress | variable | Real operation progress |

### Easing

```css
--ease-standard: cubic-bezier(.2, 0, 0, 1);
--ease-emphasized: cubic-bezier(.16, 1, .3, 1);
--ease-spring: linear(
  0, .009, .035 2.1%, .141, .281 6.7%, .723 12.9%,
  .938 16.7%, 1.017, 1.077 20.7%, 1.121, 1.149 24.3%,
  1.159, 1.163, 1.153 29.3%, 1.129 32.8%,
  1.051 39.6%, 1.017 43.1%, .991, .977 51%,
  .974 56.7%, .996 69.5%, 1.003 76.1%, 1
);
```

### Motion rules

- Surface preview expands from its location.
- Completed surfaces compress into receipts.
- Selection may use subtle shape and color transition.
- Mobile actions may include light haptic confirmation.
- Never animate email text while the user reads.
- No perpetual sparkle, breathing, or glowing AI states.
- Respect reduced motion.

---

## 17. Operational states

Operational state is first-class UI.

| State | Display |
|---|---|
| Working | Current task plus bounded progress |
| Waiting | Person or condition being awaited |
| Scheduled | Time and trigger |
| Needs You | Required decision and deadline |
| Blocked | Cause and safe options |
| Complete | Outcome and evidence |
| Paused | Scope of paused authority |
| Offline | Local capabilities and queued actions |

Avoid generic spinners when meaningful progress can be shown.

---

## 18. Notifications

### Conversation receipts

Record normal agent actions.

### Needs You

Contains decisions, risks, and blocked work.

### OS notifications

Reserved for:

- Time-sensitive decision
- Security risk
- Requested reminder
- Consequential failure
- Important outcome completion

### Live operational notification

On Android, use persistent progress only for user-enabled, meaningful ongoing work. Never keep a notification merely to advertise that the agent exists.

---

## 19. Responsive composition

### Focus: under 560px

- One surface at a time
- Conversation or active surface
- Sticky intent composer
- Needs You in header
- Recall as bottom sheet

### Compact: 560–839px

- Conversation plus overlay
- Expanded surface replaces or partially covers conversation

### Split: 840–1199px

- Conversation and active surface
- Recall as temporary rail

### Workspace: 1200–1599px

- Conversation
- Active surface
- Optional evidence pane

### Command center: 1600px and above

- Conversation
- Primary surface
- Secondary evidence or related object

Larger screens add context, not larger empty cards.

---

## 20. Platform behavior

### macOS

- Native window controls and resizing
- Keyboard-first Recall
- Drag and drop
- Hover previews
- Multi-pane Studio mode
- Context menus
- Menu-bar access only if it offers real quick value

### Android

- Material interaction behavior
- Expressive hierarchy, not unrestricted color
- Predictive back
- Bottom sheets
- Haptics for consequential confirmation
- Dynamic color optional and bounded by brand contrast
- One focused surface at a time

The design language remains recognizably Private Email Agent on both platforms.

---

## 21. Iconography

- Lucide-style 1.5px outline foundation
- Platform-native icons where expected
- 16, 20, and 24px standard sizes
- Filled state only for selected or critical controls

Preferred metaphors:

- Shield/device: local privacy
- Route: orchestration
- Check: handled
- Person-check: approval
- Clock: waiting
- Chip/CPU: on-device model
- Stack: evidence
- Arrow-return: takeover

Avoid:

- Robot heads
- Brains
- Magic wands
- Sparkles on every AI control
- Provider logos as dominant navigation

One restrained four-point agent symbol may represent intelligent assistance.

---

## 22. Personalization

Users may choose:

- Comfortable or compact density
- Light, dark, or system theme
- Reduced or standard motion
- Voice behavior
- Briefing schedule
- Notification thresholds
- Pinned Recall destinations
- Dynamic color on Android

Users may not personalize:

- Risk meanings
- Approval semantics
- Provenance colors
- Destructive action conventions
- Evidence availability

Trust-critical patterns remain stable.

---

## 23. Accessibility

- Target WCAG 2.2 AA
- Minimum touch target: 48dp Android, 44px desktop
- Body text minimum: 16px for reading
- Support 200% text scaling
- No color-only state
- Logical focus order across summoned surfaces
- Full keyboard operation on macOS
- Screen-reader announcements for state transitions
- Voice alternatives for all manual controls
- Opaque fallback for transparency reduction
- Reduced-motion mode
- RTL-ready logical layout properties

Agent progress announcements should be polite and avoid repeated interruption.

---

## 24. Content style

### Lead with state

> Replacement approved.

Not:

> I reviewed the latest email and determined that…

### Separate fact, inference, and recommendation

```text
Fact
The supplier offered 2 July at no extra cost.

Inference
Current stock should cover the delay.

Recommendation
Accept 2 July.
```

### Use concrete actions

> Send reply  
> Review evidence  
> Pause follow-up

### Avoid

- Magical
- Human-like
- I took care of everything
- Trust me
- Revolutionary
- AI-powered as repeated UI language

---

## 25. Flutter component system

### Shell

```text
IntentShell
├── ConversationViewport
├── NeedsYouIndicator
├── AgentStateIndicator
├── RecallLauncher
└── IntentComposer
```

### Surface renderer

```text
IntentSurfaceRenderer
├── AnswerSurface
├── BriefSurface
├── DecisionSurface
├── DraftSurface
├── SearchSurface
├── MissionSurface
├── CommitmentSurface
├── WaitingSurface
├── FollowUpSurface
├── ComparisonSurface
├── DocumentSurface
├── RuleSurface
├── PrivacySurface
├── ActivitySurface
└── MailSurface
```

### Shared primitives

```text
SurfaceFrame
SurfaceHeader
SurfaceState
ProvenanceBadge
EvidenceDisclosure
AuthorityDisclosure
OutcomeReceipt
ActionBar
AgentProgress
IntentSuggestion
RiskNotice
TakeoverAction
```

The model returns typed data. Flutter owns rendering, accessibility, interaction, and policy enforcement.

---

## 26. Design tokens

An implementation-oriented CSS reference is available at:

[mockups/styles/intent-tokens.css](mockups/styles/intent-tokens.css)

The Flutter implementation should generate equivalent `ThemeExtension` classes from the same semantic token names.

Interactive major-screen mockups are available at [mockups/intent/index.html](mockups/intent/index.html).

---

## 27. Design review checklist

Before accepting a screen or component:

### Intent

- Is the user’s current goal clear?
- Does the UI show only the complexity required?

### Hierarchy

- Is the outcome more prominent than system activity?
- Is the primary action explicit?

### Trust

- Are evidence, provenance, and authority accessible?
- Can the user take over?

### Adaptation

- Does it work as Focus, Split, and Workspace composition?
- Does text scaling preserve actions?

### Motion

- Does animation explain state?
- Is reduced motion supported?

### Visual restraint

- Is glass limited to transient controls?
- Is expressive color serving attention rather than decoration?

### Completion

- What persistent object or receipt remains when the surface closes?

---

## 28. Final standard

The design system succeeds when Private Email Agent feels:

- Simpler as its capability grows
- Quiet while work is proceeding
- Expressive when attention is required
- Solid when consequence is high
- Fluid across phone and desktop
- Transparent whenever AI acts

The interface should not advertise intelligence. It should demonstrate judgment.
