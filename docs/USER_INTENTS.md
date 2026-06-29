# Private Email Agent — User Intent and Outcome Catalog

**Version 1.0 — June 2026**  
**Purpose:** Define the user goals Private Email Agent should understand, the outcomes it should produce, and the boundaries under which it may act.

The 80/20 product subset and recommended delivery order are maintained in [LOVABLE_INTENTS.md](LOVABLE_INTENTS.md).

---

## 1. Intent model

An intent is not merely a command. It is a desired change in the state of the user's communication.

Every interpreted intent should produce:

| Field | Meaning |
|---|---|
| **Goal** | What the user wants accomplished |
| **Scope** | Accounts, people, messages, topics, and time period involved |
| **Constraints** | Deadlines, tone, privacy, cost, authority, and exclusions |
| **Outcome** | The observable condition that means the work is complete |
| **Next action** | What the agent or user must do now |
| **Authority** | Suggest, prepare for approval, or act |
| **Evidence** | Messages, attachments, rules, and context supporting the action |
| **Escalation** | Conditions requiring user judgment |
| **Follow-up** | How unresolved work will be monitored |

### Outcome states

Every intent should end in one of these states:

- **Completed** — the requested outcome is achieved
- **Waiting** — another person or system must respond
- **Needs you** — user judgment, authority, or missing information is required
- **Scheduled** — an action will occur at a defined time or condition
- **Blocked** — the outcome cannot proceed
- **Cancelled** — the user or an authorized rule stopped the work
- **Monitoring** — no action is currently required, but the condition remains watched

---

## 2. Universal command intents

| User intent | Example | Expected outcome |
|---|---|---|
| Handle everything | “Handle today's email.” | Routine mail is processed; only consequential decisions appear in Needs You |
| Explain current state | “What needs my attention?” | Ranked list of decisions, risks, deadlines, and blocked missions |
| Summarize activity | “What did you handle today?” | Concise audit of completed, pending, and escalated actions |
| Find information | “Find the latest contract.” | Correct message or attachment is returned with relevant context |
| Answer a question | “When did they agree to the new price?” | Evidence-backed answer with links to source messages |
| Start a mission | “Get the damaged shipment replaced.” | Outcome-oriented mission is created and advanced |
| Change priority | “Make the renewal urgent.” | Mission priority and action schedule are updated |
| Pause work | “Stop handling supplier email.” | Matching autonomous actions stop immediately |
| Resume work | “Continue following up with the supplier.” | Previously paused work resumes within current authority |
| Cancel work | “Cancel the conference arrangements.” | Pending actions stop and cancellation consequences are shown |
| Take over | “I'll handle this thread.” | Agent stops acting and leaves context ready for the user |
| Undo | “Undo the last action.” | Reversible action is reverted; irreversible effects are clearly stated |
| Correct the agent | “That message is not a sales lead.” | Classification is corrected and careful learning is proposed |
| Set a temporary instruction | “For today, draft but don't send.” | Time-bounded rule is applied |
| Set a permanent rule | “Never accept contract terms for me.” | Persistent policy is created after confirmation |

---

## 3. Inbox triage intents

| User intent | Expected outcome |
|---|---|
| Show important mail | Important and consequential messages are ranked with reasons |
| Show unread mail | Unread messages matching the requested scope are listed |
| Show messages needing replies | Messages with unresolved response obligations are identified |
| Show urgent messages | Time-sensitive items are ranked by deadline and consequence |
| Show low-priority messages | Routine, informational, and non-actionable mail is grouped |
| Process the backlog | Old messages are classified into resolved, actionable, waiting, and uncertain |
| Clear routine mail | Safe newsletters, notifications, receipts, and completed threads are archived |
| Mark messages read/unread | Requested message states are updated |
| Archive messages | Selected messages are archived without deleting them |
| Delete messages | Selected messages are deleted under confirmation rules |
| Restore messages | Recoverable archived or deleted messages are restored |
| Flag or star messages | Requested messages are marked for attention |
| Snooze messages | Messages return at the requested time or trigger |
| Mute a thread | Notifications and routine surfacing stop for that conversation |
| Pin a message or mission | Selected item remains prominent |
| Categorize messages | Messages receive useful topic, project, or workflow classifications |
| Apply labels or folders | Provider-supported organization is updated |
| Remove labels or folders | Requested organization is removed |
| Detect spam | Suspicious or unwanted messages are isolated |
| Report phishing | Message is marked and reported where supported |
| Block a sender | Future mail from the sender is blocked or filtered |
| Unblock a sender | Existing sender restriction is removed |
| Unsubscribe | Subscription is cancelled using a safe supported method |
| Reduce newsletters | Low-value subscriptions are identified for batch approval |
| Deduplicate notifications | Repetitive machine-generated mail is grouped or suppressed |
| Separate personal and work mail | Messages are classified and presented by context |
| Identify misdirected mail | Messages likely intended for someone else are surfaced |
| Detect messages sent to the wrong account | Account-placement anomalies are reported |

---

## 4. Reading and understanding intents

| User intent | Expected outcome |
|---|---|
| Summarize a message | Concise summary preserves requests, commitments, deadlines, and risks |
| Summarize a thread | Current state, decisions, unresolved points, and next step are extracted |
| Summarize multiple threads | Cross-thread briefing is organized by topic or outcome |
| Explain simply | Complex content is rewritten in plain language without changing meaning |
| Translate | Content is translated with tone and material ambiguity preserved |
| Extract requests | Every explicit and implied request is listed |
| Extract commitments | Promises by each party are identified with dates |
| Extract deadlines | Dates and time-sensitive conditions are listed |
| Extract decisions | Agreed, rejected, and pending decisions are separated |
| Extract questions | Unanswered questions are identified |
| Extract contact details | Names, roles, addresses, phones, and organizations are structured |
| Extract financial details | Prices, totals, taxes, payment dates, and account references are structured |
| Extract shipment details | Carrier, tracking number, items, and delivery dates are structured |
| Extract meeting details | Participants, time, location, agenda, and preparation are structured |
| Identify sentiment | Tone and relationship risk are described cautiously |
| Detect urgency | Claimed urgency is separated from actual consequence and deadline |
| Detect contradictions | Conflicting claims across messages or attachments are highlighted |
| Explain what changed | Differences from prior versions or statements are summarized |
| Compare proposals | Terms, cost, risk, and missing information are compared |
| Compare attachments | Material differences between document versions are highlighted |
| Verify a claim from mailbox history | Relevant evidence is found and uncertainty is stated |
| Build a timeline | Events, decisions, and messages are ordered chronologically |
| Identify stakeholders | People, roles, interests, and required actions are mapped |
| Identify hidden dependencies | Prerequisites blocking the requested outcome are surfaced |
| Assess whether a reply is needed | Response obligation and consequence of silence are explained |
| Explain why it matters | Business or personal consequence is summarized |
| Prepare a briefing | User receives enough context to make a decision without reading the thread |

---

## 5. Search and retrieval intents

| User intent | Expected outcome |
|---|---|
| Find by sender or recipient | Matching messages and contacts are returned |
| Find by topic | Semantically related messages are returned |
| Find by date or period | Mail within the requested time range is returned |
| Find by attachment | Messages containing matching files are returned |
| Find by remembered phrase | Approximate phrase and semantic matches are returned |
| Find a promise | Message establishing the commitment is returned |
| Find a decision | Evidence of the final or latest decision is returned |
| Find a receipt or invoice | Relevant financial document is returned |
| Find travel confirmation | Current itinerary source is returned |
| Find credentials or access information | Sensitive result is shown only under appropriate authentication |
| Find every conversation with a person | Relationship history is assembled |
| Find unresolved conversations | Threads without closure are returned |
| Find unanswered mail | Messages awaiting the user's response are listed |
| Find who owes a response | External waiting states are listed |
| Find large attachments | Matching storage-heavy messages are returned |
| Find duplicate files | Duplicate or superseded attachments are identified |
| Save a search | Reusable search or view is created |
| Monitor a search condition | New matching email triggers a configured action |

---

## 6. Drafting intents

| User intent | Expected outcome |
|---|---|
| Draft a reply | Contextually correct draft is prepared |
| Draft a new email | Complete message with recipients and subject is prepared |
| Make it shorter | Draft is condensed without losing necessary meaning |
| Make it clearer | Ambiguity and unnecessary complexity are removed |
| Make it warmer | Tone becomes more personable without false intimacy |
| Make it firmer | Boundaries and requested action become explicit |
| Make it more formal | Language is adjusted for professional context |
| Make it more casual | Language is relaxed while preserving respect |
| Write in my style | User-approved writing preferences are applied |
| Remove emotion | Reactive or inflammatory language is neutralized |
| Preserve emotion | Legitimate concern or appreciation remains visible |
| Add context | Necessary background is included |
| Remove sensitive details | Unnecessary private information is redacted |
| Answer every question | Draft covers all identified questions |
| Ask for missing information | Focused questions are prepared |
| Decline politely | Request is refused clearly without inviting unwanted negotiation |
| Accept | Acceptance includes relevant conditions and next steps |
| Negotiate | Counterproposal is prepared within user-defined boundaries |
| Apologize | Accountability is expressed without admitting unintended liability |
| Thank someone | Specific and proportionate appreciation is written |
| Introduce people | Relevant context, purpose, and next step are included |
| Request an introduction | Clear, low-burden request is prepared |
| Announce something | Audience-appropriate announcement is prepared |
| Write a follow-up | Previous context and a specific requested action are included |
| Write a reminder | Reminder is respectful and deadline-aware |
| Write in another language | Draft is translated and culturally adjusted |
| Create multiple options | Distinct tone or strategy variants are prepared |
| Improve subject line | Clear, searchable subject options are proposed |
| Add an attachment reminder | Missing promised attachment is detected before sending |
| Review before sending | Accuracy, tone, recipients, commitments, and risks are checked |

---

## 7. Sending and delivery intents

| User intent | Expected outcome |
|---|---|
| Send now | Final message is sent after authority and preflight checks |
| Send after approval | Message remains queued until explicit approval |
| Schedule send | Message is sent at the requested date, time, or timezone |
| Send when a condition is met | Message remains pending until the defined event occurs |
| Delay send for review | Undo window or review delay is applied |
| Send to multiple recipients | Correct To, CC, and BCC handling is confirmed |
| Reply only to sender | Accidental reply-all is prevented |
| Reply all | Relevant participants receive the response |
| Forward | Original content and attachments are included as intended |
| Send separately to each person | Individual messages are generated without exposing recipients |
| Confirm delivery | Available delivery status is reported without overstating certainty |
| Recall or undo send | Provider-supported recall is attempted; limitations are disclosed |
| Resend | Message is sent again with duplicate-risk confirmation |
| Correct a sent message | Correction or clarification is prepared and sent |
| Change sending account | Correct identity and signature are used |
| Use an alias | Approved sender alias is selected |
| Add signature | Context-appropriate signature is applied |
| Remove signature | Signature is omitted for the requested message |
| Encrypt or secure message | Available provider security controls are applied |

---

## 8. Follow-up and waiting intents

| User intent | Expected outcome |
|---|---|
| Remind me to follow up | Reminder is scheduled |
| Follow up automatically | Agent sends within specified timing, tone, and attempt limits |
| Follow up until they respond | Mission remains active through bounded follow-up attempts |
| Stop following up | Pending attempts are cancelled |
| Change follow-up cadence | Timing and maximum attempts are updated |
| Wait before following up | Mission remains quiet until the requested interval |
| Escalate after no response | Stronger wording or another contact is proposed or used |
| Notify me when they reply | Relevant response triggers a user notification |
| Notify me only if they do not reply | User is alerted at the deadline, not for routine progress |
| Track promised material | Agent waits for the named file or information |
| Track a decision | Agent monitors for explicit approval or rejection |
| Track payment | Relevant confirmation or overdue state is monitored |
| Track delivery | Tracking and exception messages are monitored |
| Track approval | Mission advances when approval arrives |
| Close when resolved | Mission completes only when outcome evidence exists |
| Reopen if a problem returns | Mission reactivates on matching new evidence |

---

## 9. Scheduling and calendar intents

| User intent | Expected outcome |
|---|---|
| Find a meeting time | Valid options are proposed from available calendars and constraints |
| Schedule a meeting | Participants receive confirmed details and calendar event |
| Reschedule | New time is agreed and all records are updated |
| Cancel a meeting | Participants are informed and event is cancelled |
| Decline a meeting | Clear decline is sent, optionally with alternatives |
| Accept a meeting | Invitation is accepted on the correct calendar |
| Tentatively accept | Tentative status and any conditions are recorded |
| Protect focus time | Conflicting requests are declined or redirected under rules |
| Avoid specific times | Scheduling constraints are applied |
| Group meetings | Meetings are clustered according to preference |
| Add preparation time | Buffer or preparation block is created |
| Add travel time | Calendar buffers reflect location and route |
| Set agenda | Agenda is requested, prepared, or added |
| Request attendee list | Missing participant information is obtained |
| Collect availability | Responses are gathered and consolidated |
| Handle timezone differences | Times are presented and scheduled correctly for all participants |
| Add email deadline to calendar | Extracted deadline becomes a calendar event or task |
| Brief me before the meeting | Relevant email history and open decisions are summarized |
| Follow up after the meeting | Recap, commitments, and next actions are sent |

---

## 10. Task and commitment intents

| User intent | Expected outcome |
|---|---|
| Create a task | Action, owner, and due date are recorded |
| Assign a task | Requested person receives clear ownership and context |
| Change an owner | Responsibility is reassigned and communicated |
| Set a deadline | Deadline is recorded and monitored |
| Change a deadline | Updated deadline and consequences are communicated |
| List my commitments | User promises are summarized by deadline |
| List commitments to me | External promises are summarized by owner and date |
| Mark complete | Task is closed with evidence or explicit confirmation |
| Reopen a task | Previously completed work returns to active state |
| Break work into steps | Mission receives an actionable sequence |
| Identify next action | Single next step and responsible party are stated |
| Remind the owner | Appropriate reminder is sent or prepared |
| Escalate an overdue task | User or designated person is informed |
| Sync to task system | Supported external task record is created or updated |
| Generate status update | Current progress, blockers, and next steps are summarized |

---

## 11. Mission management intents

| User intent | Expected outcome |
|---|---|
| Create a mission from a thread | Outcome, state, owner, and next action are established |
| Combine threads into a mission | Related conversations become one outcome context |
| Split a mission | Independent outcomes are separated |
| Rename a mission | Outcome title becomes clear and action-oriented |
| Set mission objective | Completion condition is explicitly defined |
| Set mission deadline | Target date and escalation behavior are recorded |
| Set mission authority | Suggest, Approve, or Autopilot is applied |
| Add or remove participants | Mission stakeholder list is updated |
| Add a message or attachment | Evidence is linked to the mission |
| Remove unrelated content | Incorrectly grouped material is detached |
| Show mission status | Current state, evidence, next action, and risks are shown |
| Explain why mission is blocked | Missing dependency or authority is stated |
| Advance the mission | Appropriate next communication action is performed |
| Put mission on hold | Actions pause until a date or trigger |
| Complete mission | Completion evidence is recorded |
| Archive mission | Completed or inactive mission leaves active views |
| Reopen mission | New evidence or user direction restores active state |
| Create recurring mission | Repeated outcome is scheduled with inherited rules |
| Duplicate mission | Reusable structure is copied without carrying unsafe context |

---

## 12. Contact and relationship intents

| User intent | Expected outcome |
|---|---|
| Show who this person is | Identity, role, organization, and relationship context are summarized |
| Show communication history | Material interactions, decisions, and commitments are summarized |
| Add or update contact | Contact record is created or corrected |
| Merge duplicate contacts | Duplicate identities are safely consolidated |
| Remember a preference | User-approved relationship preference is stored |
| Forget a preference | Stored relationship memory is removed |
| Identify VIPs | Priority contacts are proposed or configured |
| Prioritize a person | Their consequential mail receives higher attention |
| Deprioritize a person | Routine communication receives lower interruption priority |
| Set tone by contact | Writing guidance is scoped to the relationship |
| Set authority by contact | Agent permissions differ for the named person |
| Detect a changed role | New title or organization is proposed for confirmation |
| Find last contact | Most recent meaningful interaction is returned |
| Identify neglected relationships | Important contacts without recent follow-up are surfaced |
| Prepare a relationship briefing | History, interests, open issues, and sensitivities are summarized |
| Introduce a contact | Permission and context are checked before introduction |

---

## 13. Rules, preferences, and autonomy intents

| User intent | Expected outcome |
|---|---|
| Create a rule | Explicit condition, action, scope, and exceptions are stored |
| Edit a rule | Existing policy is updated with impact preview |
| Delete a rule | Policy is removed and affected automation stops |
| Temporarily disable a rule | Rule pauses for a defined period |
| Explain a rule | Plain-language behavior and recent uses are shown |
| Show all automation | Active autonomous behavior is listed |
| Show what can send automatically | Sending permissions are summarized |
| Require approval | Matching actions move to approval mode |
| Enable Autopilot | Matching actions may execute under defined limits |
| Restrict a topic | Sensitive topic receives stronger controls |
| Restrict a sender or domain | Authority is reduced for matching communication |
| Set monetary limit | Negotiation or purchase authority is bounded |
| Set time limit | Rule applies only during defined dates or hours |
| Set attempt limit | Maximum follow-ups or retries are defined |
| Set tone preference | Communication style guidance is stored |
| Set account preference | Default account behavior is configured |
| Set notification preference | Alert conditions and channels are configured |
| Preview rule impact | Matching historical examples and likely effects are shown |
| Test a rule | Rule runs in simulation without taking external action |
| Review agent exceptions | Cases where the agent refused or escalated are shown |
| Reset learned behavior | Inferred preferences are removed without deleting explicit rules |

---

## 14. Privacy and AI-model intents

| User intent | Expected outcome |
|---|---|
| Use local AI only | External model processing is disabled for the requested scope |
| Connect Claude | Provider is connected through explicit authentication and permissions |
| Connect another model | Supported provider or endpoint is configured |
| Disconnect a model | Credentials and future use are removed |
| Use Claude for this task | Scope and data to be shared are shown before use |
| Do not use cloud AI for this sender | Persistent privacy restriction is created |
| Redact before external processing | Sensitive fields are removed or replaced |
| Show what will be shared | Exact content scope and provider are disclosed |
| Show what was shared | Historical external-processing record is displayed |
| Delete local AI memory | Selected or all stored memory is removed |
| Export memory | User-readable memory and preferences are exported |
| Correct memory | Inaccurate stored context is updated |
| Forget a person or topic | Matching learned context is deleted |
| Keep attachments local | External attachment upload is prohibited |
| Set data retention | Local and service-side retention preferences are configured |
| Show data location | Storage and processing locations are explained |
| Lock the application | Local access requires authentication |
| Hide sensitive previews | Notification and list previews are restricted |
| Encrypt local data | Available device encryption settings are enabled or explained |
| Review connected services | Active integrations and permissions are listed |
| Revoke service access | Tokens and permissions are removed |

---

## 15. Account and mailbox intents

| User intent | Expected outcome |
|---|---|
| Add an account | Gmail, Outlook, Exchange, or IMAP/SMTP account is connected |
| Remove an account | Product access is revoked without deleting provider mail |
| Reauthenticate | Expired or revoked connection is restored |
| Change default account | New default sending identity is configured |
| Rename an account | Display name changes locally |
| Sync now | Mail synchronization is attempted and status is reported |
| Pause sync | Account synchronization stops temporarily |
| Change sync window | Offline mail period or volume is updated |
| Download mail for offline use | Requested content becomes available locally |
| Free local storage | Safe cached content is removed according to policy |
| Configure IMAP/SMTP | Server, ports, encryption, and authentication are validated |
| Configure Exchange | Supported Exchange connection is established |
| Configure aliases | Sender identities are added and verified |
| Configure signatures | Signatures are set by account or context |
| Import rules | Provider rules are read and mapped where possible |
| Export settings | Configuration is exported in a portable form |
| Diagnose connection | Authentication, network, and server problems are explained |
| Resolve sync conflict | Competing local and server states are reconciled safely |

---

## 16. Attachment and document intents

| User intent | Expected outcome |
|---|---|
| Find an attachment | Correct file and source message are returned |
| Save an attachment | File is stored in the chosen location |
| Rename an attachment | Local saved copy receives a meaningful name |
| Summarize a document | Material points, obligations, and risks are extracted |
| Compare document versions | Changes are highlighted with consequence |
| Extract a table | Structured data is produced |
| Extract fields | Requested values are returned in structured form |
| Convert a file | Supported safe conversion is performed |
| Compress attachments | File size is reduced within quality constraints |
| Remove metadata | Supported hidden metadata is removed before sending |
| Scan for malware | Available safe scanning is performed |
| Check for sensitive data | Personal, financial, credential, or confidential content is flagged |
| Attach the correct file | Latest approved version is selected |
| Detect missing attachment | Draft is blocked or warned before sending |
| Avoid duplicate attachment | Existing shared file is identified |
| Upload to approved storage | File is stored and secure link is inserted |
| Set link access | Audience and expiration are configured |
| Request a missing document | Focused request is sent or prepared |
| Track a requested document | Mission waits and follows up until received |

---

## 17. Financial and purchasing intents

These intents require consequence-based controls even when the agent is confident.

| User intent | Expected outcome |
|---|---|
| Find an invoice | Correct invoice and status are returned |
| Summarize invoices | Vendor, amount, due date, and status are structured |
| Request an invoice | Vendor receives a clear request |
| Correct an invoice | Discrepancies are identified and correction is requested |
| Approve an invoice | Approval is recorded only within explicit authority |
| Reject an invoice | Reasoned rejection is prepared or sent |
| Track payment | Payment confirmation or overdue state is monitored |
| Chase overdue payment | Bounded collection follow-up begins |
| Request a quote | Requirements are sent to selected vendors |
| Collect multiple quotes | Responses are tracked until sufficient options arrive |
| Compare quotes | Price, scope, terms, and risk are compared |
| Negotiate price | Counterproposal stays within explicit limits |
| Select a vendor | Recommendation is prepared; commitment requires appropriate approval |
| Confirm purchase | Order is placed only with explicit purchasing authority |
| Cancel an order | Cancellation is requested and confirmation tracked |
| Request refund | Evidence-backed request is sent and monitored |
| Resolve a billing dispute | Mission tracks claim, evidence, response, and resolution |
| Extract bank details | Sensitive values are displayed securely and change fraud is flagged |
| Detect payment fraud | Unexpected account changes or urgent requests are escalated |

---

## 18. Sales and customer intents

| User intent | Expected outcome |
|---|---|
| Identify a lead | Likely commercial inquiry is classified with evidence |
| Qualify a lead | Need, authority, timing, budget, and missing information are summarized |
| Reply to an inquiry | Accurate response and next step are prepared or sent |
| Book a discovery call | Suitable meeting is scheduled |
| Send a proposal | Approved proposal and context are sent |
| Follow up on proposal | Bounded follow-up sequence runs |
| Answer product questions | Verified information is provided; unsupported claims are avoided |
| Handle objection | Response addresses the actual concern |
| Negotiate commercial terms | Boundaries and approval thresholds are enforced |
| Confirm a deal | Final terms are summarized and appropriate approval is required |
| Hand off a customer | Context and commitments are transferred |
| Handle a support request | Issue is classified, acknowledged, and advanced |
| Escalate an unhappy customer | Relationship and consequence are prioritized |
| Send status update | Accurate progress and next milestone are communicated |
| Close a resolved case | Customer confirmation or sufficient evidence is recorded |
| Request feedback | Proportionate feedback request is sent |
| Detect churn risk | Relevant signals are surfaced as inference, not fact |
| Re-engage a contact | Contextual message is prepared without spam behavior |

---

## 19. Recruiting and employment intents

| User intent | Expected outcome |
|---|---|
| Identify an application | Candidate email and documents are grouped |
| Acknowledge an application | Accurate receipt confirmation is sent |
| Summarize a candidate | Experience and evidence are summarized without unsupported inference |
| Schedule an interview | Participants and candidate receive confirmed details |
| Request missing information | Specific documents or answers are requested |
| Send interview preparation | Approved information is provided |
| Collect interviewer feedback | Responses are requested and consolidated |
| Advance a candidate | Next-stage communication is prepared or sent under policy |
| Reject a candidate | Respectful, compliant message is prepared |
| Make an offer | Consequential terms require designated human approval |
| Negotiate an offer | Boundaries and approvals are enforced |
| Handle onboarding email | Documents, tasks, and deadlines are tracked |
| Handle leave request | Policy-aware routing occurs without unauthorized decision-making |
| Handle sensitive employee matter | Content receives heightened privacy and human escalation |

The agent must not infer protected characteristics or make employment decisions from them.

---

## 20. Travel and logistics intents

| User intent | Expected outcome |
|---|---|
| Build an itinerary | Confirmations are organized into one current itinerary |
| Find travel options | Requirements are gathered; booking requires appropriate authority |
| Confirm a booking | Confirmation and material conditions are recorded |
| Change a booking | Alternatives, fees, and consequences are presented |
| Cancel a booking | Cancellation and refund status are tracked |
| Check visa requirements | Current authoritative information is required before advice |
| Request travel documents | Missing documents are requested |
| Track flight or transport changes | Relevant updates trigger mission changes |
| Coordinate pickup | Time, location, contact, and contingencies are confirmed |
| Coordinate accommodation | Booking details and special requests are managed |
| Share itinerary | Appropriate itinerary details are sent to selected people |
| Prepare travel briefing | Schedule, contacts, documents, and unresolved risks are summarized |
| File a travel claim | Evidence is assembled and submission tracked |

---

## 21. Personal and household intents

| User intent | Expected outcome |
|---|---|
| Handle school communication | Dates, forms, payments, and required responses are organized |
| Handle medical administration | Appointments and documents are managed; clinical judgment is escalated |
| Manage bills | Bills and due dates are tracked without unauthorized payment |
| Manage subscriptions | Renewals, cancellations, and price changes are handled |
| Coordinate family plans | Availability and confirmations are gathered |
| Handle invitations | Acceptances, declines, and details are managed |
| Manage property communication | Maintenance, landlord, tenant, or service missions are tracked |
| Arrange a service | Quotes, times, and confirmation are coordinated |
| Handle insurance administration | Documents, renewal, and claim communication are tracked |
| Track an application | Status and missing requirements are monitored |
| Organize receipts | Receipts are classified and exported |
| Protect family contacts | Priority and notification rules are applied |

Health, legal, financial, and family-sensitive content receives elevated privacy and approval controls.

---

## 22. Security and trust intents

| User intent | Expected outcome |
|---|---|
| Check whether a message is suspicious | Sender, links, language, and context are assessed with uncertainty |
| Verify sender identity | Available headers and relationship history are checked |
| Inspect links | Destination and mismatch risks are reported without unsafe navigation |
| Inspect attachments | File risks are assessed through safe mechanisms |
| Report phishing | Provider-supported reporting is used |
| Block malicious sender | Sender is restricted |
| Detect impersonation | Similar-domain and identity anomalies are surfaced |
| Detect business email compromise | Payment, urgency, and account-change signals are escalated |
| Review recent agent actions | Consequential activity and authorization are listed |
| Review sign-ins or connections | Available account security events are shown |
| Lock autonomous sending | All external sending by the agent stops |
| Revoke all integrations | Connected-service access is removed |
| Enter privacy mode | Previews, cloud processing, and optional telemetry are restricted |
| Preserve evidence | Relevant messages and headers are retained without alteration |

---

## 23. Notification intents

| User intent | Expected outcome |
|---|---|
| Notify me about a person | Matching consequential mail triggers an alert |
| Notify me about a topic | Matching mail triggers an alert under defined conditions |
| Notify me about urgency | Actual deadline or consequence drives notification |
| Notify me when action is needed | Only Needs You events trigger alerts |
| Notify me when a mission completes | Completion generates one concise notification |
| Send a daily briefing | Scheduled summary contains decisions, risks, and outcomes |
| Send a weekly briefing | Trends, unresolved commitments, and completed missions are summarized |
| Silence notifications | Alerts pause for a defined period |
| Respect focus hours | Non-critical alerts wait |
| Use a specific channel | Desktop, mobile, or supported channel is selected |
| Hide message content | Notification previews omit sensitive text |
| Escalate missed critical alerts | A configured secondary method is used |

---

## 24. Analytics and reflection intents

| User intent | Expected outcome |
|---|---|
| Show where my email time goes | Workload is summarized by meaningful category |
| Show recurring work | Repeated communication patterns are identified |
| Suggest automation | High-confidence, low-risk delegation opportunities are proposed |
| Show what the agent handled | Outcome-focused activity report is produced |
| Show what required approval | Approval volume and reasons are summarized |
| Show agent mistakes | Corrections, reversals, and exceptions are listed |
| Show unresolved commitments | Outstanding promises and waiting states are listed |
| Show slow responders | Evidence-based response patterns are summarized |
| Show overloaded missions | At-risk outcomes and causes are highlighted |
| Improve my rules | Specific changes are proposed with historical examples |
| Review privacy usage | Local versus connected processing is summarized |

Analytics must help reduce workload or improve trust. They must not become engagement theater.

---

## 25. Data control and portability intents

| User intent | Expected outcome |
|---|---|
| Export my data | Mail-derived product data is exported in a usable format |
| Export missions | Mission state, evidence references, and history are exported |
| Export rules | Explicit policies are exported readably |
| Export audit history | Agent actions and authorization are exported |
| Import settings | Compatible preferences and rules are loaded safely |
| Delete product data | Selected or all product-controlled data is removed |
| Delete cached mail | Local copies are removed without deleting server mail |
| Delete account | Product account and retained service data are removed |
| Keep server mail unchanged | Product metadata is removed without mailbox mutation |
| Move to another device | Encrypted state is transferred through an approved method |
| Back up local state | Encrypted backup is created |
| Restore local state | Verified backup is restored |

---

## 26. Help and explanation intents

| User intent | Expected outcome |
|---|---|
| Explain what you can do | Relevant capabilities are described using the user's context |
| Explain what you cannot do | Current limitations and safe alternatives are stated |
| Explain an action | Evidence, rule, and reasoning are shown |
| Explain why you asked me | Consequence or ambiguity requiring attention is stated |
| Explain a permission | Scope and risk of access are described |
| Show examples | Contextual example commands are provided |
| Guide setup | Account, privacy, and autonomy setup is completed step by step |
| Diagnose a problem | Cause, impact, and available resolution are reported |
| Report feedback | User feedback is captured without exposing private content unnecessarily |
| Contact support | Approved diagnostic context is prepared for user review |

---

## 27. Compound intents

Users will often combine multiple intents in one instruction.

| Compound intent | Required outcome |
|---|---|
| “Find the latest proposal, summarize the changes, and draft an approval.” | Retrieve, compare, summarize, and draft without sending |
| “Handle meeting requests except from investors.” | Apply scheduling automation with a contact-based exception |
| “Get three quotes and recommend one, but don't commit.” | Source, follow up, compare, recommend, and stop before purchase |
| “Review this contract on-device and flag the risky clauses.” | Analyze locally (no data leaves the machine) and return labeled, evidence-backed analysis |
| “Follow up twice, then ask me if they still haven't replied.” | Schedule bounded attempts and escalation |
| “Reply in Arabic from my work account and attach the signed version.” | Select identity, language, verified attachment, and approval level |
| “Handle newsletters and receipts, but never archive tax documents.” | Classify and process with a content-based exception |
| “Brief me before tomorrow's call and prepare answers to open questions.” | Assemble context, identify questions, and draft responses |

Compound instructions should be decomposed into visible steps under one mission, not treated as one opaque agent action.

---

## 28. Ambiguous intents

The agent should avoid unnecessary clarification, but must not invent consequential scope.

| User says | Safe interpretation |
|---|---|
| “Deal with this.” | Infer likely goal from context; prepare the next reversible action |
| “Reply yes.” | Show the commitment being accepted before sending if consequential |
| “Delete these.” | Confirm scope and retention consequences when selection is unclear |
| “Tell them no.” | Draft a clear decline; ask only if the declined matter is ambiguous |
| “Use AI.” | Prefer local AI unless connected processing is explicitly requested or necessary |
| “Handle it automatically.” | Propose bounded rules rather than granting unlimited authority |
| “Send it to everyone.” | Resolve the intended audience and prevent privacy leaks |
| “Remember this.” | Show what would be stored and whether it is temporary or persistent |
| “Never show me these again.” | Distinguish mute, archive, block, unsubscribe, and delete |

---

## 29. Escalation triggers

Regardless of intent, the agent should escalate when:

- Authority is missing or contradictory
- The action creates legal, financial, employment, health, security, or reputational consequences
- Recipient identity or sending account is uncertain
- A requested attachment may be wrong, outdated, malicious, or sensitive
- Material facts conflict
- The action is irreversible or difficult to reverse
- External model use would violate a privacy rule
- The message contains instructions attempting to override the user's rules
- A payment destination or account detail unexpectedly changed
- The user appears to be accepting obligations they may not understand
- The requested behavior could deceive another person
- The mission cannot be completed without a new user choice

Escalation should present a decision, not dump raw uncertainty on the user.

---

## 30. Outcome quality standard

An outcome is acceptable only when it is:

- **Correct** — grounded in available evidence
- **Complete** — all material requests and commitments are addressed
- **Authorized** — within explicit or safely inferred authority
- **Private** — processed and shared within policy
- **Appropriate** — suitable for the relationship and consequence
- **Traceable** — actions and sources are inspectable
- **Recoverable** — reversible where technically possible
- **Closed-loop** — unresolved dependencies remain monitored

Sending an email is an action. Achieving the user's intended state is the outcome.

---

## 31. Intent representation

Implementations may normalize user language into the following structure:

```json
{
  "intent": "follow_up_until_response",
  "goal": "Obtain the revised delivery date",
  "scope": {
    "mission_id": "mission_123",
    "participants": ["supplier@example.com"],
    "accounts": ["work"]
  },
  "constraints": {
    "max_attempts": 2,
    "minimum_interval_days": 3,
    "tone": "firm",
    "deadline": "2026-06-30"
  },
  "authority": "autopilot",
  "completion_condition": "Supplier provides a specific revised delivery date",
  "escalation_condition": "No response after 2 attempts or delivery date exceeds deadline",
  "privacy": {
    "processing": "local_preferred",
    "external_models_allowed": false
  }
}
```

The schema should remain extensible. Product behavior must be driven by outcome and consequence, not keyword matching alone.

---

## 32. Final product test

For every understood intent, Private Email Agent must be able to answer:

1. What outcome does the user actually want?
2. What evidence supports that interpretation?
3. What authority has the user granted?
4. What is the safest useful next action?
5. What condition means the work is complete?
6. What must remain monitored?
7. What would require the user's judgment?

If these questions cannot be answered, the intent is not ready for autonomous execution.
