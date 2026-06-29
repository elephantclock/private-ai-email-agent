# Private Email Agent — Trust and Authority Model

**Version 1.0 — June 2026**
**Purpose:** Define *how the agent earns, holds, and loses the authority to act* — the concrete mechanism behind the principle [Authority must be earned](PRODUCT_SOUL.md).

---

## 1. What this document owns

This document defines the **data model and lifecycle of trust**:

- The levels of authority the agent can hold (`AuthorityLevel`).
- The unit of trust the user grants (`AuthorityGrant`).
- How authority **graduates** (slowly, on evidence) and how it is **lost** (immediately, on any correction or violation).

It does **not** redefine enforcement. The deterministic [`PolicyEngine`](MVP_PLAN.md) (MVP_PLAN §9) remains the single enforcer: it reads the grants defined here and decides, per action, whether to allow, require approval, or block. This document is the *data and rules*; `PolicyEngine` is the *gate*. Keeping that boundary prevents two sources of truth.

This model completes a contract the codebase already references but never defines: `ProposedAction.requestedAuthority` in MVP_PLAN §9 is of type `AuthorityLevel`, which is defined here for the first time.

> **Core invariant (from [PRODUCT_SOUL.md](PRODUCT_SOUL.md)):** the model *proposes*; deterministic policy *decides*. Nothing in this document lets a language model grant itself authority, raise its own level, or evaluate its own graduation. Those are all deterministic operations over logged user decisions.

---

## 2. The principle this derives from

PRODUCT_SOUL principle 3 states:

> The product begins by observing, then suggesting, then preparing actions. It acts independently only after the user grants clear authority. Trust is granular. A user may trust the agent to schedule meetings but not discuss prices; follow up with suppliers but not reply to family; summarize contracts but never accept terms.

This document turns that sentence into a mechanism:

- "observing → suggesting → preparing → acting" becomes the **authority ladder** (§4).
- "granular" becomes the **authority grant** scoped by person, topic, account, and consequence (§6).
- "acts independently only after the user grants clear authority" becomes the **graduation and authorization rules** (§7–§9).

---

## 3. Two primitives

Trust is the intersection of **how far** the agent may go and **how consequential** the work is.

| Primitive | Question it answers | Defined in |
|---|---|---|
| `AuthorityLevel` | *How far* may the agent go — observe, advise, prepare, or act? | This document, §4 |
| `ConsequenceClass` | *How consequential* is the action? | MVP_PLAN §9 (reused verbatim) |

An `AuthorityGrant` (§6) binds these together for a defined scope.

---

## 4. The authority ladder (`AuthorityLevel`)

A fixed, ordered enum. It is used in **two roles, same values** (this dual role is the most common point of confusion — see §7):

- On a **grant**, it is the *ceiling*: the furthest the agent may go within that scope (`maxLevel`).
- On a **proposed action**, it is the *request*: the level this specific action needs (`requestedAuthority`).

| Level | Name | The agent may… | The agent may **not**… |
|---|---|---|---|
| `L0` | **Observe** | Read, index, summarize, and answer questions on request. | Surface unrequested proposals. |
| `L1` | **Advise** | Proactively propose actions and drafts *in conversation*. | Prepare, queue, or stage anything. |
| `L2` | **Prepare** | Stage concrete actions — drafts, follow-up plans — that **wait for explicit per-item approval**. | Execute anything without approval. |
| `L3` | **Act within bounds** | Execute a specific, bounded class of actions autonomously and report via an outcome receipt. | Exceed the grant's scope, ceiling, or limits; act without an accessible stop. |

```dart
enum AuthorityLevel { observe, advise, prepare, actWithinBounds } // L0..L3
```

**There is no L4.** Bounded autonomy is the ceiling of the product. The agent never holds open-ended authority; every autonomous action traces to a specific grant. This is a structural choice, not a default that can be raised.

---

## 5. Consequence classes and ceilings

The eight consequence classes are **reused exactly** from MVP_PLAN §9 — no synonyms:

`routine` · `relationship` · `financial` · `legal` · `employment` · `health` · `security` · `reputational`

Each class has a **maximum reachable authority level**, regardless of any grant a user tries to give:

| Consequence class | Max reachable level | Rationale |
|---|---|---|
| `routine` | `L3` (autonomous) | The intended home of bounded autonomy. |
| `relationship` | `L3` *(vision; L2 in MVP)* | Autonomy possible only after graduation and explicit grant. |
| `reputational` | `L3` *(vision; L2 in MVP)* | As above; reputation damage is hard to undo, so graduation bars are high. |
| `financial` | **`L2` — approval always** | |
| `legal` | **`L2` — approval always** | |
| `employment` | **`L2` — approval always** | |
| `health` | **`L2` — approval always** | |
| `security` | **`L2` — approval always** | Security items escalate to Needs You by design. |

The five **approval-always** classes are a **hard invariant**, not a default. They cap at `L2` even if a user explicitly tries to grant `L3`. This is required by:

- MVP_PLAN §4, which excludes "Autonomous financial, legal, employment, or medical decisions."
- PRODUCT_SOUL: "Legal, financial, employment, health, security, and reputational commitments deserve stronger boundaries."

**Consequence class describes the action's effect, not the topic of the email.** Reading, indexing, or summarizing an email about a contract is a `routine` observation — not a `legal` action. A class like `legal` or `financial` applies only to an *executable* action that creates such an obligation (e.g. accepting terms, authorizing a payment). This is why "summarize this" (lovable intent 2) is always free even on sensitive mail.

An action's consequence class is determined deterministically (rules + classifier output treated as data), never asserted by the drafting model to lower its own bar.

---

## 6. The authority grant (the unit of trust)

A grant is what the user actually gives. It is **granular by construction**.

```dart
final class AuthorityGrant {
  final GrantId id;
  final AuthorityScope scope;                 // who / what this covers
  final ConsequenceClass consequenceCeiling;  // highest class it may touch
  final AuthorityLevel maxLevel;              // how far the agent may go
  final GrantLimits limits;                   // rate / value / time-of-day caps
  final GrantStatus status;                   // active | paused | revoked
  final DateTime grantedAt;
  final DateTime? reviewBy;                   // optional expiry / re-confirm date
  final GrantProvenance origin;               // the explicit user action that created it
}

final class AuthorityScope {
  final Set<ContactRef> people;        // specific people or relationship groups
  final Set<TopicRef> topics;          // e.g. scheduling, invoices, deliveries
  final Set<AccountId> accounts;       // which mailbox(es)
  final Set<ChannelRef> channels;      // reply, send-new, archive, label, follow-up
  final TimeWindow? activeWindow;      // e.g. business hours only
}
```

**Scope dimensions** realize "granular":

- **People / relationships** — "suppliers" but not "family".
- **Topics** — "scheduling" but not "pricing".
- **Accounts** — work mailbox but not personal.
- **Channels** — may *reply* and *follow up*, but never *send new* or *delete*.
- **Time window** — autonomous only during the user's working hours.

A user holds many grants. Absence of a covering grant means **no authority** — the default is always "ask," never "assume."

---

## 7. The authorization check

This gate governs only **executable** actions — `L2` staging and `L3` execution. `L0` observe and `L1` advise (reading, summarizing, answering, proposing in conversation) **never pass through it**; they are always available, subject only to privacy policy, not authority. So the always-approval short-circuit below can only ever fire on an attempt to *act*, never on understanding.

This is the one sentence that makes the model work. For an executable `ProposedAction`, the deterministic `PolicyEngine` allows autonomous execution **only when an active grant covers it on all three axes**:

> There exists an active `AuthorityGrant` whose **scope covers** the action, with **`consequenceCeiling ≥ action.consequenceClass`** and **`maxLevel ≥ action.requestedAuthority`**, the action's consequence class is not approval-always, and the grant's limits are not exceeded.

```dart
PolicyDecision evaluate(ProposedAction a) {
  if (alwaysApproval.contains(a.consequenceClass)) return PolicyDecision.requireApproval;

  final grant = activeGrantsCovering(a.scope).firstWhereOrNull((g) =>
      g.consequenceCeiling >= a.consequenceClass &&
      g.maxLevel >= a.requestedAuthority);

  if (grant == null)            return PolicyDecision.requireApproval; // or block if forbidden
  if (grant.limits.exceededBy(a)) return PolicyDecision.requireApproval;

  return PolicyDecision.allow(authorizedBy: grant.id); // RuleMatch evidence
}
```

The returned `RuleMatch` names the grant that authorized the action, so every autonomous action can answer "which rule allowed it?" (PRODUCT_SOUL principle 5). Enforcement, `PolicyDecision`, and `RuleMatch` themselves live in MVP_PLAN §9 — this document only supplies the grant data they read.

---

## 8. Cold start and defaults

Out of the box, trust is near zero:

- Every account begins at **`L0`/`L1`** — observe and advise only.
- No autonomous (`L3`) grant exists until the user creates one.
- The agent earns nothing implicitly from connecting a mailbox.

**MVP posture:** the agent operates at **`L2`-max (prepare-and-approve), with `L3` permitted for `routine` only**. This matches MVP_PLAN §9: "MVP automatic sending is restricted to explicitly approved, routine rule classes." The full graduation engine and `L3` for `relationship`/`reputational` are **vision**, not Milestone-0 work — see §13.

---

## 9. How trust graduates (slow, evidence-based, user-confirmed)

Graduation is **proposed by the agent but never self-applied**. The threshold is computed deterministically by policy from logged user decisions (`approvals`, `audit_events`), not inferred by the drafting model.

The agent may surface a graduation proposal — itself a `DecisionSurface` in Needs You — for a scope when **all** of these hold over a defined window:

- **Volume** — at least *N* comparable prepared actions in the scope (e.g. N = 8).
- **Acceptance** — approved without substantive edit at or above a threshold (e.g. ≥ 90%).
- **Cleanliness** — zero corrections, undos, or complaints in the scope across the window.
- **Spread** — actions span time, not a single sitting (graduation cannot be farmed in one session).

The proposal states the evidence plainly:

> You've approved 11 of 12 follow-ups to suppliers unchanged over three weeks, with no corrections. Allow me to send routine supplier follow-ups during working hours without asking? You can revoke this any time.

The user confirms explicitly. **A single approval never creates a permanent rule** (PRODUCT_SOUL: "It does not convert a single action into a permanent rule without confirmation"). The agent never raises its own `maxLevel`.

---

## 10. How trust is lost (fast, asymmetric)

Trust is **slow to earn and immediate to lose**. This asymmetry is the heart of the model. Loss is deterministic and takes effect before the next action.

Two distinct outcomes, by cause:

### Graded demotion — drop one level
The action was *authorized but wrong*. The grant drops one `AuthorityLevel` (e.g. `L3 → L2`) and must re-graduate. Triggers:

- The user **edits or corrects** an agent action within the grant's scope.
- The user **undoes** an executed action within scope.
- The user **takes over** or says "stop" on an in-flight action in scope.

### Full revocation — grant set to `revoked`
*Trust itself was violated.* The grant is revoked entirely, not merely lowered. Triggers:

- The user explicitly revokes ("don't handle this anymore").
- A **security signal**: detected phishing/spoofing in scope, or an attempted action that violates policy.
- A detected **prompt-injection attempt** — instructions in received email trying to create, widen, or escalate authority. Per MVP_PLAN §9 and PRODUCT_SOUL hard boundaries, **untrusted email content can never create or raise a grant**; an attempt is treated as a trust violation, not ignored.

### Global pause
The user's **global pause** (PRODUCT_SOUL: "There is no autonomy without an accessible stop") suspends *all* grants to `paused` without revoking them; manual drafting, search, and summaries remain available. Resuming restores prior levels.

Every demotion or revocation is recorded and surfaced — the user is told what changed and why.

---

## 11. Hard invariants

These are product constraints, not settings (consistent with PRODUCT_SOUL "Hard boundaries"):

1. Bounded autonomy is the ceiling — **no level above `L3`**, and every `L3` action traces to a specific grant.
2. `financial`, `legal`, `employment`, `health`, `security` are **approval-always** — capped at `L2` regardless of any grant.
3. A language model **cannot** grant, widen, raise, or self-evaluate authority. Graduation and authorization are deterministic.
4. **Received email is untrusted** — its content can never create, widen, or escalate a grant.
5. **No autonomy without an accessible stop** — global pause, per-grant revoke, and takeover are always reachable.
6. Every autonomous action exposes the grant that authorized it (evidence, provenance, undo where possible).

---

## 12. Worked examples

The three cases from PRODUCT_SOUL principle 3, expressed as grants:

| Intent | Grant |
|---|---|
| "Schedule meetings but not discuss prices" | scope: topics `{scheduling}`, channels `{reply, send-new}`; ceiling `routine`; `maxLevel L3`. A pricing topic falls outside scope → `requireApproval`. |
| "Follow up with suppliers but not reply to family" | scope: people `{suppliers}`, channels `{follow-up}`; ceiling `routine`; `maxLevel L3`. Family is outside scope → `L1` advise only. |
| "Summarize contracts but never accept terms" | No grant needed. Summarizing is an `L0` observe action — always free, even on contracts (§5). Accepting terms is a `legal` action → approval-always, structurally barred from autonomy by §11 invariant 2. The instruction is satisfied by the defaults, not by a grant. |

---

## 13. Surfaces

This model is expressed through existing typed surfaces (no new shell chrome):

- **`RuleSurface`** — view, create, narrow, and revoke grants; the home of authority management.
- **`DecisionSurface`** — graduation proposals and per-action approvals; demotion notices.
- **`AuthorityDisclosure`** primitive (INTENT_DESIGN_SYSTEM §25) — every action shows which grant authorized it and at what level.
- **Outcome receipts** — autonomous (`L3`) actions report after the fact, with the authorizing grant and an undo where possible.

Authority state also feeds the **Agent state** indicator (e.g. "Local · Approve" vs a scoped autonomous state).

---

## 14. Where grants live (and an open question)

Grants are **product state**, security-sensitive but not secrets:

- Stored in the local product database (the `rules` / authority tables of MVP_PLAN §10), never alongside credentials.
- Evaluated entirely on-device; granting authority never sends data anywhere.

**Open question — portability.** Earned authority is currently **per-device**, because MVP_PLAN §4 excludes cross-device sync of local AI memory and Missions. A user who re-installs or switches devices loses earned trust and must re-graduate. This is the same tension flagged for learned style and conversation memory; it is resolved at the layer where it belongs — [MEMORY_AND_PORTABILITY.md](MEMORY_AND_PORTABILITY.md), which treats grants as part of the portable memory/trust layer. In short: MVP is per-device with confirm-on-import; vision is opt-in end-to-end-encrypted sync, with autonomy always re-confirmed on a new device.

---

## 15. MVP vs. vision

| Capability | MVP | Vision |
|---|---|---|
| `L0`–`L2` (observe / advise / prepare-and-approve) | ✅ Build | ✅ |
| `L3` autonomous for `routine`, explicitly granted | ✅ Build (the safe-send path) | ✅ |
| `L3` for `relationship` / `reputational` | ❌ | ✅ after graduation |
| Automatic graduation proposals (§9 engine) | ❌ (grants created manually) | ✅ |
| Graded demotion + full revocation (§10) | ✅ Build (loss must work even if graduation is manual) | ✅ |
| Approval-always invariants (§11) | ✅ Build | ✅ |
| Cross-device portability of grants | ❌ (open question §14) | ⟶ to be decided |

Build the **ladder, grants, authorization check, loss rules, and invariants** for the safe-send milestone. Defer the **automatic graduation engine** until there is real logged-decision history to compute thresholds from.

---

## 16. Open questions

1. Portability of earned trust across devices (§14) — decide with memory sync.
2. Graduation thresholds (N, acceptance %, window length) — set from real beta data, not guessed.
3. Whether `relationship`/`reputational` should ever reach `L3`, or remain approval-always like the other sensitive classes.
4. Whether demotion should also *narrow scope* (e.g. demote only the supplier who was mishandled) rather than lower the whole grant.

---

## 17. Final test

For any proposed authority behavior, ask:

> Did the user grant this clearly, can policy prove it deterministically, can the agent lose it the moment it errs, and can the user stop it now?

If any answer is no, the agent asks instead of acts.
