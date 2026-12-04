# VELTRIX Phase 4.1 — MVP Scope

**Purpose:** Define the smallest synthetic vertical slice that demonstrates VELTRIX as an AI-assisted lead engagement and operations platform without making unapproved business decisions or contacting customers.

## Established architecture

- Vercel hosting; Neon Serverless PostgreSQL; React + TypeScript + Vite; TypeScript Vercel Functions.
- Client-agnostic modular monolith with provider adapters and tenant-scoped records.
- Internal VELTRIX records remain available if external providers fail.
- Deterministic code validates, authorizes, routes and executes. AI interprets and proposes. Humans retain authority over ambiguous or consequential decisions.
- The API is usable without a dashboard. Initial verification uses synthetic data and mocks.

## MVP vertical slice

```mermaid
flowchart LR
    A[ Synthetic capture request ] --> B[ Validate and normalize ]
    B --> C[ Persist lead, attribution, status and audit ]
    C --> D[ AI interpretation interface: mock first ]
    D --> E[ Validate structured output ]
    E --> F[ Deterministic approved-rule evaluator ]
    F -->|Rule absent or uncertainty| G[ Human-review escalation record ]
    F -->|Approved synthetic rule fixture| H[ Qualification evidence ]
    G --> I[ Draft response proposal; never send ]
    H --> I
    I --> J[ Mock CRM adapter and sync attempts ]
    J --> K[ Inspect persisted lifecycle via API ]
```

### Included functionality

1. A synthetic capture route validates the configured source, request shape and correlation/idempotency key. Invalid requests fail without creating a lead.
2. The canonical lead and available synthetic attribution are persisted under a client. Unknown fields remain null/unknown. The first workflow status is `NEW` only when no prior state exists.
3. The AI engagement interface accepts only the minimum context needed for a task. The first adapter is deterministic/mock so the path works without paid inference or an OpenRouter account. The interface supports a later OpenRouter adapter without coupling domain code to its SDK.
4. AI interpretation output is schema-validated. Customer facts, AI interpretation, uncertainty, and proposed action remain separate. A deterministic evaluator applies only an explicitly labelled test rule fixture. With no approved rule configuration, the outcome is `NEEDS HUMAN REVIEW`; no threshold is invented.
5. Human review is recorded as an escalation/handoff item with reason and state. No notification is sent. Synthetic urgency labels may be omitted or clearly marked test-only because the directive’s example targets are candidates, not approved SLAs.
6. A response may be generated and stored as a draft proposal for review. Consent, approved knowledge, contact rules and commercial claims are still checked by application logic. No real send operation is exposed in the MVP.
7. A mocked CRM adapter records a synchronization operation, attempts, result, and external mapping. It must simulate transient, permanent, and conflict outcomes without contacting a provider.
8. The API exposes enough read endpoints to inspect a synthetic lead lifecycle and safe sync status. No dashboard is required.
9. Tenant scoping, idempotency, audit, and a durable outbox are present in the workflow, even where the external work is mocked.

### Explicitly outside the MVP

- Real customer or dealership data; live OpenRouter inference; live Meta, AutoStake, CRM or messaging accounts.
- Sending email, SMS, WhatsApp messages, or website-chat replies.
- Autonomous message loops or a fully autonomous sales agent.
- Automated appointment booking, live inventory checks, pricing/finance claims, or salesperson assignment.
- Production qualification thresholds, urgency targets, approved templates, or dealership-specific policy invented for demonstration.
- Persistent multi-channel conversation and message storage, delivery receipts, channel identity linking, and customer-facing chat UI.
- Full administration dashboard, multi-tenant SaaS billing, advanced reporting, broad provider marketplace, and reconciliation UI.

## Scope categories

| Category | Included items |
|---|---|
| **MVP implementation** | Synthetic capture and persistence; attribution preservation; deterministic idempotency; conservative duplicate candidate handling; mock AI gateway; validated structured interpretation; rule evaluator with test fixture/fallback-to-human; draft-only response; human escalation record; mock CRM synchronization; audit and outbox; tenant-isolation checks; API-only inspection. |
| **Required technical foundation** | Vercel/TypeScript project structure; Neon schema and versioned migrations; tenant-scoped repository contract plus database-level isolation design; authentication/authorization boundary with test principal injection; canonical contracts; validation; provider interfaces; safe logging; correlation IDs; outbox processing and bounded retries; test harness with synthetic fixtures and provider mocks. |
| **Pilot-dependent functionality** | Mandatory fields; approved qualification criteria and rule version; exact consent/retention policy; actual channels and templates; escalation recipients/urgency/hours/acknowledgment; CRM vendor and field ownership; AutoStake capability confirmation; inventory/calendar authority; production authentication and secret management; live AI provider/model and data-processing approval. |
| **Post-MVP functionality** | Live messaging adapters; persistent conversations/messages and takeover controls; live AI model gateway after privacy and budget review; Meta and website provider integrations; live CRM/AutoStake; calendar and inventory; richer dashboard; reporting integrations and approved metrics; advanced reconciliation and business-hours scheduling. |

## AI engagement boundaries

**Provider gateway:** A replaceable adapter owns transport, model identifier, supported features, timeout/retry settings, and usage metadata. It does not make business decisions. OpenRouter is an evaluated initial gateway, not a permanent platform dependency.

**Engagement orchestrator:** Builds a task-specific prompt from authorized context and approved dealership information; invokes the gateway; validates structured output; records model/prompt version and usage; returns a typed interpretation or draft proposal to application services. It does not pass database credentials or arbitrary provider access to the model.

**Application services:** Authorize access, enforce consent and suppression, validate knowledge freshness, enforce deterministic qualification/status rules, decide whether escalation is required, and execute only approved operations. AI-produced tool/action proposals require normal application authorization and audit checks.

**Tools:** `get_lead_context`, `get_vehicle_information`, `get_approved_dealership_information`, `record_qualification_evidence`, `propose_status_transition`, `request_human_escalation`, `propose_appointment`, and `send_customer_message` are capability proposals. The MVP may implement only read-only synthetic context and proposal generation. `send_customer_message` must not be callable against a live provider in this phase.

### OpenRouter evaluation

OpenRouter’s current official TypeScript offering is `@openrouter/sdk`; its agent/tool orchestration is separately packaged. The recommended direction is a VELTRIX-owned `AIProvider` interface with an OpenRouter adapter evaluated later, while keeping tool execution inside VELTRIX application services. Model capability and provider data practices vary; structured outputs must still be validated locally. Track provider/model, prompt version, task, latency, token usage/cost where returned, and safe outcome metadata. Do not store full prompts or customer content in logs by default. Before sending real data, review the applicable model endpoint’s retention/training terms, data routing, DPA and client approval. See [OpenRouter SDK](https://github.com/OpenRouterTeam/typescript-sdk), [structured output guidance](https://openrouter.ai/blog/tutorials/structured-output-llm/), and [privacy policy](https://openrouter.ai/privacy/).

## Synchronous and asynchronous work

| Work | Execution mode | Reason |
|---|---|---|
| Authenticate source, validate request, claim idempotency, persist lead/attribution/status/audit/outbox | Synchronous bounded API request | Caller receives a truthful persisted capture result; transaction is short. |
| AI interpretation and qualification | Durable asynchronous work after lead persistence | External inference can be slow/fail; capture remains available. In the initial synthetic demo, an explicit test worker can drive the job. |
| Escalation creation and CRM operation creation | Database transaction | Persist state, audit and outbox atomically; external calls happen later. |
| Mock notification / CRM adapter call | Asynchronous worker or deterministic test runner | Exercise retry and state transitions without external side effects. |
| Live message send, appointments, reconciliation | Deferred | Requires provider, consent, business policy and human approval. |

Never rely on an in-memory worker or unawaited promise. Use an outbox as the durable work ledger and a bounded scheduled dispatcher/worker as described in the implementation roadmap. A database transaction must not remain open while waiting for a model or external provider.

## MVP exit criteria

- A valid synthetic request creates or matches one tenant-scoped lead; replay is idempotent.
- Invalid source/request is rejected without a false success response.
- Attribution and the original received time survive persistence and later workflow steps.
- Qualification is reproducible and evidence/versioned; absent rules lead to human review.
- AI mock output is validated and cannot directly change status, send a message, confirm availability, or authorize a consequential action.
- Draft response is inspectable and never sent.
- Escalation is recorded; CRM mock reports success/failure/conflict accurately, with attempts and no lost internal lead.
- Cross-tenant reads/writes are rejected at repository and database protection layers.
- Tests use synthetic data and mocks only; no paid API, live communication, or production records are involved.
- The endpoints and worker can be exercised without a dashboard.

## Not a production approval

Passing synthetic acceptance criteria demonstrates only the implemented test path. It does not mean a qualification policy is dealership-approved, the model/provider is suitable for personal data, a CRM integration is live, a message was sent, or the system is production-enabled.
