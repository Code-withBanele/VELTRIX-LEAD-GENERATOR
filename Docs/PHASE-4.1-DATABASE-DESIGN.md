# VELTRIX Phase 4.1 — Minimum Viable Database Design

**Purpose:** Reduce the previously proposed schema to the entities needed for the synthetic capture-to-AI-review-to-escalation-to-mocked-CRM slice, while identifying foundation and deferred entities. This is design only; no SQL or migrations are included.

## Design principles

- Neon PostgreSQL is the authoritative internal store for VELTRIX-managed lead data, attribution, qualification evidence, and operational history.
- Every client-owned row carries `client_id`. Tenant ownership is represented in keys and checked in repositories and database policies.
- Use UUID primary keys, `timestamptz` for instants, `numeric` for monetary ranges, and JSONB only for bounded/versioned provider payloads or structured evidence that is not better represented relationally.
- Do not make dealership-optional fields mandatory in the database until the pilot approves them. Preserve unknowns as `NULL` with an explicit distinction between missing and false where needed.
- Keep AI proposals, customer facts, deterministic decisions, and external execution results separate.
- Append status, qualification, AI, audit and sync history; do not overwrite evidence needed to explain prior decisions.

The prior architecture proposal called its schema “17 tables” but actually enumerated 19. This design evaluates each of those 19 proposals and the additional AI/communication entities separately.

## Revised ERD

```mermaid
erDiagram
    CLIENTS ||--o{ CLIENT_CONFIG_VERSIONS : configures
    CLIENTS ||--o{ CLIENT_MEMBERSHIPS : grants
    USERS ||--o{ CLIENT_MEMBERSHIPS : holds
    CLIENTS ||--o{ INTEGRATIONS : owns
    INTEGRATIONS ||--o{ FIELD_MAPPINGS : maps
    CLIENTS ||--o{ LEAD_SOURCES : configures
    LEAD_SOURCES ||--o{ LEADS : captures
    CLIENTS ||--o{ LEADS : owns
    LEADS ||--o{ ATTRIBUTION_TOUCHES : preserves
    LEADS ||--o{ LEAD_STATUS_HISTORY : transitions
    LEADS ||--o{ QUALIFICATIONS : assesses
    LEADS ||--o{ AI_RUNS : interprets
    LEADS ||--o{ ESCALATIONS : hands_off
    LEADS ||--o{ CONSENT_RECORDS : documents
    INTEGRATIONS ||--o{ EXTERNAL_RECORD_MAPPINGS : connects
    LEADS ||--o{ EXTERNAL_RECORD_MAPPINGS : maps
    LEADS ||--o{ SYNC_OPERATIONS : queues
    SYNC_OPERATIONS ||--o{ SYNC_ATTEMPTS : retries
    CLIENTS ||--o{ IDEMPOTENCY_RECORDS : deduplicates
    CLIENTS ||--o{ OUTBOX_EVENTS : publishes
    CLIENTS ||--o{ AUDIT_EVENTS : audits
```

## Minimum schema

`MVP` means needed for the synthetic vertical slice. `Foundation` means required to support platform security/configuration or required before real dealership data. `Deferred` means add it when the associated capability is approved.

### MVP tables

| Table | Purpose and essential columns | Keys, tenant ownership and constraints | Indexes / relationships | Why MVP |
|---|---|---|---|---|
| `leads` | Internal lead identity and current state: `id`, `client_id`, `lead_source_id`, `received_at`, `created_at`, `updated_at`, `name`, normalized email/phone, `enquiry_text`, `vehicle_interest jsonb`, optional timeframe/budget/finance/trade-in, `operational_status`, `retention_until` | PK `(id)` plus `UNIQUE(client_id,id)` for composite references; FK `(client_id,lead_source_id)` to source; status CHECK against directive taxonomy; budget checks | `(client_id,created_at DESC)`, `(client_id,operational_status,updated_at DESC)`, client-scoped normalized contact lookup | Central VELTRIX record; must survive any provider outage |
| `lead_sources` | Configured source identity: `id`, `client_id`, `source_type`, `display_name`, `state`, optional `integration_id` | Tenant composite PK/unique `(client_id,id)`; FK to client; unique `(client_id,source_type,display_name)` | `(client_id,state)`; one-to-many leads | Source and tenant attribution anchor for capture |
| `attribution_touches` | Each observed source/campaign touch: `id`, `client_id`, `lead_id`, `observed_at`, source/campaign/ad-set/ad IDs, `utm jsonb`, `click_ids jsonb`, optional safe provider reference | FK `(client_id,lead_id)` to leads; retain multiple touches; no assumption of first-touch winner | `(client_id,lead_id,observed_at)`, `(client_id,campaign_id,observed_at)` | Preserves original attribution and later campaign evidence |
| `lead_status_history` | Append-only transition: `id`, `client_id`, `lead_id`, `from_status`, `to_status`, reason, actor type/id, correlation ID, timestamp | FK `(client_id,lead_id)`; to/from status CHECK; actor fields bounded | `(client_id,lead_id,created_at DESC)` | Makes workflow state auditable; prevents status-only overwrite |
| `qualifications` | Assessment: `id`, `client_id`, `lead_id`, classification, structured evidence, unknown fields, rule version, source type, human-review flag/reason, created time | FK `(client_id,lead_id)`; classification CHECK; rule version non-null (test fixture can be labelled) | `(client_id,lead_id,created_at DESC)`, `(client_id,classification,created_at)` | Stores evidence and separates intent classification from operational status |
| `ai_runs` | AI execution record: `id`, `client_id`, `lead_id`, task type, provider/model, prompt version, input reference/hash, validated output JSON, outcome, usage/cost metadata, latency, error class, created time | FK `(client_id,lead_id)`; task/outcome CHECK; no prompt or response body in operational logs; access/retention controlled | `(client_id,lead_id,created_at DESC)`, `(client_id,provider,created_at)` | Audits AI interpretation and draft generation without treating output as authoritative |
| `escalations` | Human handoff: `id`, `client_id`, `lead_id`, reason, review state, urgency nullable, recipient reference nullable, created/acknowledged/resolved times, resolution, correlation ID | FK `(client_id,lead_id)`; reason/state CHECK; urgency nullable until configured; unique idempotency/business key as appropriate | `(client_id,state,created_at)`, `(client_id,lead_id,created_at DESC)` | Required outcome for uncertain/unapproved rules and human-review cases |
| `external_record_mappings` | Internal/external identity link: `id`, `client_id`, `integration_id`, `lead_id`, external type/ID, last-synced time, state | Composite FKs to same-client integration and lead; unique `(integration_id,external_type,external_record_id)` and `(integration_id,lead_id,external_type)` | `(client_id,lead_id)`, `(integration_id,external_type,external_record_id)` | Keeps CRM identity stable across retries without making CRM authoritative |
| `sync_operations` | Durable unit of CRM work: `id`, `client_id`, `integration_id`, nullable `lead_id`, operation, state, idempotency key, correlation ID, available/completed times, safe error class | Same-client composite FKs; unique `(integration_id,idempotency_key)`; state CHECK | `(client_id,state,available_at)`, `(integration_id,lead_id)` | Records queued, successful, failed, or quarantined sync work |
| `sync_attempts` | Attempt history: `id`, `client_id`, `sync_operation_id`, attempt number, timestamps, outcome, provider status, error class and safe detail | Composite FK `(client_id,sync_operation_id)`; unique `(sync_operation_id,attempt_number)`; positive attempt number | `(client_id,sync_operation_id,attempt_number DESC)` | Demonstrates retry/error handling in mock and live adapters |
| `idempotency_records` | Replay protection: `id`, `client_id`, scope, key, request hash, response status/reference, created/expiry times | Unique `(client_id,scope,key)`; expiry after creation | Unique key index plus expiry index for cleanup | Prevents request replay from creating duplicate leads or side effects |
| `outbox_events` | Durable async work ledger: `id`, `client_id`, aggregate type/ID, event type, minimal payload, created/published/next-attempt times, attempt count, lease fields | FK to client; event/aggregate identifiers; payload contains IDs, not PII where possible | Partial index on due unpublished events; `(client_id,aggregate_type,aggregate_id,created_at)` | Atomically records work to run after lead/qualification/escalation commit |
| `audit_events` | Append-only security/business audit: `id`, `client_id`, actor type/id, action, entity type/ID, correlation ID, timestamp, safe metadata | FK to client; no secrets or unnecessary personal data | `(client_id,occurred_at DESC)`, `(client_id,entity_type,entity_id,occurred_at)` | Traceability for capture, qualification, handoff, config and sync changes |

### Foundation tables

| Table | Purpose and essential columns | Keys / constraints | Why foundation |
|---|---|---|---|
| `clients` | Tenant identity: `id`, slug, display name, state, timestamps | PK UUID; unique normalized slug | Needed for all tenant ownership and client lifecycle |
| `users` | Internal user identity: `id`, unique auth subject, email/display name, state | PK UUID; unique `(auth_issuer,auth_subject)` recommended to avoid issuer collisions | Internal role records must not depend on provider-specific user IDs alone |
| `client_memberships` | User access: `client_id`, `user_id`, role, state, created time | Composite PK `(client_id,user_id)`; allowed role CHECK | Enforces client-scoped authorization; roles remain small and explicit |
| `client_config_versions` | Versioned client policy/config snapshot: `id`, client, version, config JSON, effective time, actor | Unique `(client_id,version)`; config schema version | Qualifications, model controls, mappings and future channels must be explainable by version |
| `integrations` | Provider metadata: `id`, client, provider, category/direction, state, credential reference, config version | Same-client composite keys; no secret values; active provider uniqueness as configured | Common replaceable adapter registry for mock CRM and future channels |
| `field_mappings` | Versioned internal/external field/status mapping: integration, version, direction, internal/external field, ownership, transform key | Unique mapping key per integration/version; ownership CHECK | Makes mock sync exercise the replaceable mapping boundary; live use needs dealer-approved mappings |
| `consent_records` | Consent/withdrawal evidence: `id`, client, lead, channel, purpose, status, captured/withdrawn time, source and evidence reference | Composite FK; status CHECK; provider event uniqueness where available | No live outbound action may bypass consent; synthetic policy-gate tests can use fixtures |

### Deferred tables and records

| Entity/table candidate | Classification | Reason and trigger to add |
|---|---|---|
| `conversations` | Deferred | Add after a channel and conversation ownership model are selected. A lead may have multiple conversations. |
| `messages` | Deferred | Add with persistent inbound/outbound channel support, delivery state, provider IDs and retention design. The MVP draft proposal is stored on the AI run, not represented as a sent message. |
| Conversation participants/channel identities | Deferred | Required when linking customer identities across channels is approved; avoid premature identity merging. |
| Generic `interactions` table | Deferred | The prior proposal’s broad interaction record is ambiguous. Add only after defining event/message/task semantics; do not use it as a substitute for conversation/message tables. |
| Tool execution records | Deferred | No model tool executes a live action in MVP. When tools are enabled, record tool proposal and application authorization/execution separately. |
| Separate prompt/model catalog tables | Deferred | MVP records provider/model and prompt/config versions in `ai_runs` and versioned config. Normalize into catalog tables when lifecycle/search requires it. |
| Message delivery attempts | Deferred | Add with real messaging adapter and provider callbacks; CRM sync attempts do not represent communication delivery. |
| Suppression table | Foundation for live messaging; otherwise deferred | Before any send path, implement durable channel/purpose suppression and opt-out lookup. It can be a distinct table or a clearly specified consent state model, but cannot be an informal flag only. |
| Appointment records | Deferred | Appointment booking and authoritative calendar are explicitly outside MVP. Add after booking states, authority, and retention are approved. |
| Reconciliation/report snapshots | Deferred | Add when scheduled CRM reconciliation and approved reports are implemented. |

## Evaluation of the previous 19-table proposal

The previous list was: `clients`, `client_config_versions`, `users`, `client_memberships`, `integrations`, `field_mappings`, `lead_sources`, `leads`, `attribution_touches`, `lead_status_history`, `interactions`, `qualifications`, `consent_records`, `external_record_mappings`, `sync_operations`, `sync_attempts`, `audit_events`, `idempotency_records`, `outbox_events`. This design retains 16 as MVP/foundation, defers the broad `interactions` table, and adds `ai_runs` and `escalations` for the extension’s actual MVP requirements. It does not introduce conversation/message tables yet.

## Tenant-safe relational constraints

Use composite tenant foreign keys, not just application conventions:

- Parent client-owned rows expose a unique `(client_id,id)` key in addition to the UUID primary key.
- `leads(client_id,lead_source_id)` references `lead_sources(client_id,id)`.
- Lead-owned rows such as attribution, status history, qualifications, AI runs, escalations, and consent reference `leads(client_id,id)`.
- Sync operations and external mappings reference `(client_id,integration_id)` against integrations and `(client_id,lead_id)` against leads.
- Sync attempts reference `(client_id,sync_operation_id)` against sync operations.
- Never permit a foreign key to connect a lead from one client to another client’s source, configuration, integration, or external mapping.

Use a database role that does not own tables and cannot bypass row-level security. Repository methods always require an authorized client scope. Where RLS is used, set tenant context transaction-locally from verified server identity and test RLS with pooled connections to ensure context cannot leak between requests. Application filtering alone is not the database isolation design.

## Uniqueness and indexes

- `clients`: unique lowercased slug.
- `users`: unique identity-provider issuer plus subject.
- `client_memberships`: PK `(client_id,user_id)`.
- `lead_sources`: unique `(client_id,source_type,display_name)` unless a provider-stable source key is available.
- `idempotency_records`: unique `(client_id,scope,key)`.
- `sync_operations`: unique `(integration_id,idempotency_key)`.
- `external_record_mappings`: unique `(integration_id,external_type,external_record_id)` and `(integration_id,lead_id,external_type)`.
- Leads: client/status/time indexes; normalized phone/email lookup indexes. Do not enforce a global phone/email unique constraint because a customer may have multiple opportunities. Do not auto-merge by name alone. Add stronger uniqueness only after the duplicate policy is approved.
- Outbox: partial due-work index on `(next_attempt_at,created_at)` for unpublished rows; claim with bounded batch and lease.
- Every tenant list/history index begins with `client_id`.

## Transaction boundaries

1. **Capture transaction:** claim/verify idempotency key; insert or match lead according to the conservative configured policy; insert attribution touches; insert initial `NEW` history if applicable; insert audit event; insert AI-work outbox event. Commit before model call.
2. **AI result transaction:** persist validated AI run metadata/output and qualification evidence; apply only an allowed deterministic status transition; create escalation when review is required; insert audit/outbox events. If the model output is invalid, record a safe failed run and route to retry or human review rather than asserting qualification.
3. **Escalation transaction:** create/update escalation state and related status history/audit/outbox atomically. Notification is not sent in MVP.
4. **CRM transaction:** persist sync operation/outbox before provider call. Perform adapter call outside a database transaction. Persist attempt, mapping, result and audit in a short follow-up transaction.
5. **Worker claim transaction:** atomically claim due outbox work using row locks/lease (for example `FOR UPDATE SKIP LOCKED`); commit claim; perform bounded external/mock work; persist result and release/complete lease. Recover expired leases on later runs.

Never hold a database transaction across model, CRM or messaging network calls. Use idempotency at both request and provider-operation boundaries.

## Migration and Neon connection strategy

- Version migration files in source control and run them through an explicit deployment/CI migration step using a restricted migration credential. Do not run migrations from each API invocation.
- Use preview database branches or isolated databases for schema review; production deploys require reviewed forward migrations and a recovery plan.
- For Vercel Functions, use TLS and Neon pooled/serverless-compatible connections. Keep transactions short and avoid session state that assumes a persistent connection. Evaluate the selected Neon driver/Drizzle adapter against transaction requirements before implementation.
- Do not expose database credentials to the Vite client. Use environment secrets and separate local, preview and production credentials/projects.
- Neon references: [Vercel integration overview](https://neon.com/docs/guides/vercel-overview), [serverless driver](https://neon.com/docs/serverless/serverless-driver), and [connection pooling](https://neon.com/docs/connect/connection-pooling).

## ORM and validation recommendation

Evaluate **Drizzle ORM + Drizzle Kit + Zod + Neon serverless driver** as the initial combination. Drizzle keeps schema/migrations TypeScript-oriented and supports a relatively small abstraction over PostgreSQL; Zod validates network/provider/model payloads at boundaries. The trade-off is that transaction/driver behavior must be verified for the selected serverless mode, and ORM types do not replace tenant-aware queries, database constraints, or runtime validation. Keep repository and adapter interfaces independent enough to replace the ORM/driver if later evidence warrants it.
