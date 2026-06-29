# Private Email Agent — Memory and Portability

**Version 1.0 — June 2026**
**Purpose:** Reconcile the promise of a *learning steward* with the principle of *local-first privacy*. Define what the agent remembers, where it lives, and what happens to it across devices.

---

## 1. The tension this resolves

Two commitments pull against each other:

- [PRODUCT_SOUL.md](PRODUCT_SOUL.md) promises an agent that **learns** the user — earning authority over time, writing in their voice, remembering "what we decided about Falcon," continuing missions where they left off.
- The same document makes **local-first privacy** a principle, and [MVP_PLAN.md](MVP_PLAN.md) §4 explicitly **excludes** cross-device sync of local AI memory and multi-device mission sync from the MVP.

Taken together, everything the agent learns is **per-device**. A user who reinstalls, replaces a phone, or adds a desktop starts over — earned trust, learned style, and mission memory do not follow them. This is currently true but undocumented, so it reads as a bug rather than a deliberate boundary.

This document makes the boundary explicit, defines the honest MVP behavior, and describes the privacy-preserving path that lifts the limitation later. It does **not** introduce new trust mechanics — those live in [TRUST_MODEL.md](TRUST_MODEL.md); this document covers where that trust data and the agent's memory *live and travel*.

---

## 2. Two kinds of state

The critical distinction: **raw mail is re-derivable; the memory/trust layer is not.**

| | Raw mail layer | Memory / trust layer |
|---|---|---|
| Contents | Messages, threads, attachments, labels, read state | Authority grants, learned style and preferences, mission/commitment/waiting state, structured conversation memory, rules, AI artifacts |
| Source of truth | The **email provider** | The **user's accumulated relationship with the agent** |
| If lost on a device | Re-syncs automatically from the provider | **Gone** — there is no upstream to restore it from |
| Storage | Local encrypted cache (MVP_PLAN §10) | Local product database (MVP_PLAN §10) |

Portability matters specifically for the **second** layer. Mail takes care of itself; the relationship does not. Everything below concerns the memory/trust layer.

---

## 3. What the agent holds

The memory/trust layer is:

- **Authority grants** — scoped trust the user has given ([TRUST_MODEL.md](TRUST_MODEL.md) §6).
- **Learned style and preferences** — writing voice, salutations, tone per relationship, density and notification choices, accumulated from explicit settings and confirmed corrections (never a single action — PRODUCT_SOUL).
- **Mission, commitment, and waiting state** — in-flight outcomes and their history.
- **Structured conversation memory** — decisions and outcomes as objects, segmented by mission/person/day (INTENT_UI §17), not raw chat text.
- **Rules** — agent behavior and policy the user has configured.
- **AI artifacts** — summaries and extractions with their provenance.

---

## 4. Principles this derives from

This is not a new policy; it is what existing principles already require:

- **Privacy is part of intelligence** (PRODUCT_SOUL) → the memory layer must never leave the device except by an explicit, user-held, encrypted mechanism.
- **Exit** (PRODUCT_SOUL: "the user's email, rules, memory, and history must not become a trap … data should remain exportable") → portability is an obligation, not a feature; the user owns this layer and can take it with them.
- **Local-first** (MVP_PLAN) → the device, not a server, is the home of memory; any sync is an addition on top, never the default path (MVP_PLAN §21).
- **No training on private content** (PRODUCT_SOUL hard boundary) → this layer is never used to train shared models, synced or not.

---

## 5. MVP behavior — honest per-device

For the MVP, the memory/trust layer is **local and per-device**, encrypted at rest (MVP_PLAN §10).

On a **new or reset device**:

1. **Mail re-syncs automatically** from the provider — the inbox is whole again quickly.
2. **The memory/trust layer does not transfer automatically.** The agent **cold-starts** at observe/advise authority ([TRUST_MODEL.md](TRUST_MODEL.md) §8) and rebuilds trust through observation. It does **not** silently carry earned autonomy onto a device the user has not established.
3. The product **says so plainly** rather than appearing forgetful: "This is a new device. I've loaded your mail. I'll start by observing and earn back what I should handle for you."

This graceful re-graduation is the *correct* default for an autonomy product: trust should be re-confirmed on a new device, not assumed.

### MVP portability path: export / import

To honor **Exit**, the MVP provides a manual, user-controlled path:

- The user can **export** the memory/trust layer as a single **encrypted bundle** (passphrase or device-key protected).
- The user can **import** it on another device to restore grants, style, missions, rules, and conversation memory.
- Imported authority grants are restored at their prior level **only on explicit confirmation** at import time — import does not silently re-grant autonomy.
- The bundle never contains credentials (those stay in the platform secure store) and need not contain raw mail (which re-syncs from the provider).

Export/import is the MVP's complete portability story. Automatic sync is vision (§6).

---

## 6. Vision — opt-in, end-to-end-encrypted sync

The limitation is lifted later by an **opt-in** sync of the memory/trust layer across the user's own devices:

- **End-to-end encrypted**, with the **user holding the key**. The product and any backend see **ciphertext only** and can never read grants, style, missions, or conversation memory.
- The optional backend is a **relay of encrypted blobs**, consistent with MVP_PLAN §21: the backend "must not become the default mail-processing path," and email content leaves the device only for the provider, an allowed AI provider, or "a future opt-in encrypted synchronization feature" — this is that feature.
- **Raw mail is never part of sync** — it re-syncs from the provider on each device independently. Sync carries only the derived memory/trust layer. (That encrypted derived layer — summaries, mission state, AI artifacts — *is* the "email content" MVP_PLAN §21 contemplates leaving the device via opt-in sync; raw message bodies are not. This tightens §21, it does not widen it.)
- Authority grants may sync, but a **freshly synced device still confirms** before exercising autonomous (L3) authority, preserving the "establish this device" posture.

This gives the user one continuous relationship with the agent across devices **without** ever placing their private communication or its derivatives on a server in readable form.

---

## 7. What never leaves the device in readable form

Regardless of MVP or vision, and regardless of sync being enabled:

- **Credentials** — platform secure store only, never exported or synced (MVP_PLAN §10).
- **Raw mail** — leaves only for the user's own provider or an explicitly allowed AI provider for a specific task; never to a sync server in readable form.
- **The memory/trust layer** — leaves only inside a user-controlled encrypted bundle (export) or end-to-end-encrypted sync (vision).
- **Nothing** in this layer is ever used to train shared models without explicit, informed consent (PRODUCT_SOUL hard boundary).

---

## 8. MVP vs. vision

| Capability | MVP | Vision |
|---|---|---|
| Local, per-device, encrypted memory/trust layer | ✅ | ✅ |
| Automatic mail re-sync from provider on a new device | ✅ | ✅ |
| Cold-start (re-graduate trust) on a new device | ✅ | ✅ |
| Manual encrypted export / import of the memory layer | ✅ | ✅ |
| Confirm-on-import before restoring autonomy | ✅ | ✅ |
| Automatic end-to-end-encrypted cross-device sync | ❌ | ✅ |
| Confirm-on-new-device before autonomy, even when synced | — | ✅ |

---

## 9. Open questions

1. **Key management and recovery.** If the user holds the key and loses it, the synced layer is unrecoverable by design. How is recovery offered without weakening end-to-end encryption (e.g. user-held recovery phrase)?
2. **Conflict resolution.** When two devices change mission or rule state offline, how are conflicts merged without losing user intent?
3. **Sync granularity.** Should learned style, grants, and conversation memory be independently syncable (e.g. sync style but not grants), or always travel together?
4. **Retention.** How long is structured conversation memory kept, and how does the user prune it (ties to Exit and observability without surveillance, MVP_PLAN §17)?

---

## 10. Final test

For anything the agent remembers, ask:

> Does it live on the user's device by default, can the user take it with them, does it ever reach a server only as ciphertext the user controls, and is autonomy re-confirmed rather than assumed on a new device?

If any answer is no, it violates the memory and portability model.
