# VELTRIX Phase 4.1 — Decision Register

**Purpose:** Keep remaining decisions finite and assign ownership. Established architecture is recorded in the other Phase 4.1 documents and is not reopened here.

“Blocks MVP?” means blocks the synthetic mocked vertical slice. It does not mean “blocks live customer use.”

## Technical decisions

| Decision required | Why it matters | Blocks MVP? | Recommended default | Approver |
|---|---|---:|---|---|
| Confirm implementation package combination: Drizzle ORM, Drizzle Kit, Zod and Neon serverless driver/adapter | Determines schema/migration workflow, runtime validation and connection behavior | Yes, before Milestone 2 | Evaluate Drizzle + Drizzle Kit + Zod; use a Neon serverless-compatible connection, verify transactional paths before selecting HTTP vs pooled TCP per path | VELTRIX technical owner |
| Select Neon/Vercel ownership, environments and regions | Controls credentials, preview isolation, deployment and data locality | Yes, before shared environment work; local synthetic setup can start | Separate local/preview/production credentials and database branches/projects; keep production empty until approvals | VELTRIX technical owner |
| Choose tenant database enforcement mechanism and RLS context | Prevents cross-client access through bugs or pooled connection context leakage | Yes, before MVP acceptance | Require tenant-scoped repositories plus PostgreSQL composite foreign keys and RLS defense-in-depth; test with a non-owner app role | VELTRIX technical owner |
| Choose authentication provider and production identity lifecycle | Maps real people to internal user IDs and client roles | No for synthetic test principal; yes before staff access | Keep an identity-provider adapter; select an OIDC-compatible managed service after needs/security review | VELTRIX technical owner |
| Confirm Drizzle/Neon transaction semantics for capture and outbox | Capture must commit lead and durable follow-on work atomically | Yes, before capture implementation | Use a transactional pooled connection for multi-statement atomic operations if HTTP mode cannot meet required semantics | VELTRIX technical owner |
| Choose initial outbox invocation schedule/operations | Determines worker recovery latency and deployment setup | No for manually invoked synthetic worker; yes before unattended live operations | DB outbox + idempotent bounded worker; manual test trigger in MVP, Vercel Cron after deploy approval; add queue only when measurable need exists | VELTRIX technical owner |
| Confirm canonical lead field representation and config version format | Keeps API/provider boundary stable while fields remain partly optional | Yes for fixture schema only; real mandatory set can remain nullable | Version the canonical contract; allow nullable optional data; reject only agreed technical validity requirements | VELTRIX technical owner |
| Select AI gateway and initial model by task | Affects capability, cost, latency, privacy and output behavior | No with mock AI; yes before live model call | Implement provider-neutral `AIProvider`; evaluate official `@openrouter/sdk` adapter; choose model per task only after capability and data review; keep tool execution in VELTRIX | VELTRIX technical owner |
| Set AI timeout, retry, fallback, and spending limit mechanics | Avoids runaway cost and incompatible model failover | No for mock; yes before live AI | Bounded timeouts/retries; fallback only to explicitly capability-compatible endpoints; hard per-client/request budget gate; fail to human review on exhausted budget | VELTRIX technical owner; client budget approval for live use |
| Determine AI input minimization, prompt retention and model audit detail | Lead text/contact data may contain personal information | No for synthetic mock; yes before real data | Send only required context; default to no prompt/body logging; store hashes/references, model/prompt version and safe usage metadata; inspect selected provider terms | VELTRIX technical owner and pilot dealership |
| Confirm Vercel deployment region and any queue/cron restrictions | Affects latency, cost, and provider routing | No for local mock; yes before production deployment | Keep async jobs database-led and bounded; choose region based on client/data requirements after deployment review | VELTRIX technical owner |
| Resolve project identity discrepancy in maintained documentation | Current `AGENTS.md`/directive index say Banele while brief says VELTRIX Systems | No for code foundation; yes for coherent human-facing docs | Handle as a separate authorized documentation change; this Phase 4.1 set refers to VELTRIX and does not alter instructions/directives | VELTRIX technical owner |

## Dealership business-policy decisions

| Decision required | Why it matters | Blocks MVP? | Recommended default | Approver |
|---|---|---:|---|---|
| Which lead fields are mandatory and which source payload may be retained? | Determines live validation, data minimization and retention | No for synthetic data; yes for live capture | Keep optional until dealer approval; retain raw payload only when justified and time-limited | Pilot dealership |
| Consent evidence, allowed purposes, opt-out handling, and retention/deletion period | Determines whether data can be stored/used and whether any contact is permitted | No for draft-only synthetic MVP; yes before real data/contact | No outbound if consent is absent, uncertain or withdrawn; establish documented retention/deletion before onboarding live leads | Pilot dealership with compliance review |
| Exact duplicate matching/merge policy and separate-opportunity behavior | Avoids merging distinct vehicle enquiries or customer records | No for safe synthetic case; yes before automated live merge | Never auto-merge on name alone; ambiguous candidates go to human review | Pilot dealership |
| Qualification thresholds, evidence, required fields, and rule-version approver | AI classification alone is not sufficient evidence | No if missing rules route to human review; yes for automated classification | Keep rules versioned and deterministic; no universal score; no approved rule means `NEEDS HUMAN REVIEW` | Pilot dealership |
| Allowed operational status transitions and who may perform each | Prevents invalid lifecycle changes and records incorrect appointment/qualification state | Yes for any nontrivial transition behavior; the basic synthetic flow must use an explicitly defined transition fixture | Preserve the documented status taxonomy; define an explicit small transition map for test fixtures; do not infer production transitions | Pilot dealership for business transitions; VELTRIX technical owner for enforcement |
| Human escalation recipients, urgency rules, operating hours, acknowledgement target and fallback | Needed before real routing or SLA promise | No for stored synthetic escalation; yes before live notification | Persist handoff without asserting urgency or response time until configured; route ambiguous/sensitive cases to human review | Pilot dealership |
| Which CRM provider, including AutoStake, and permitted API operations | Needed to implement any live CRM adapter | No for mock adapter; yes for live sync | Start with mock interface; select provider only after docs, permissions, sandbox and vendor confirmation | Pilot dealership and external provider |
| CRM field ownership, sync direction, status mapping, duplicate/conflict and retry policy | Prevents overwriting dealership-owned data and duplicate CRM records | No for mock; yes for live CRM sync | Internal system owns capture attribution/qualification; CRM ownership only for explicitly designated fields; default one-way outbound until dealer chooses otherwise | Pilot dealership |
| Which dealership knowledge is approved for AI answers and how freshness is verified | Prevents fabricated stock, prices, finance or contractual claims | No for draft with generic/no commercial claims; yes before live customer-facing response | Restrict model context to versioned approved content; omit unknown prices/availability and escalate/ask instead | Pilot dealership |
| Which channels, sender accounts, templates, consent language and contact windows are approved | Needed for any outbound communication | No; messaging is excluded | No live send path in MVP; choose one initial channel only after customer process and provider constraints are confirmed | Pilot dealership |
| Human takeover and AI pause/resume policy | Prevents automation from continuing after salesperson or customer requests control | No for mock; yes before AI conversation handling | Default AI pause on human takeover, opt-out, complaint, ambiguity, or policy-sensitive request | Pilot dealership |
| Appointment/calendar/inventory authority and test-drive requirements | Required before offering/confirming slots or vehicle availability | No; appointments are deferred | Do not confirm or imply availability; require authoritative source or authorized staff | Pilot dealership |
| Reporting metrics, attribution model, systems of record, timezone, cadence and recipients | Ensures reports use supported denominators and verified sales | No; reporting beyond data traceability is deferred | Do not calculate unsupported metrics; first-touch remains only a candidate until approved | Pilot dealership |

## External-provider decisions and prerequisites

| Decision / evidence required | Why it matters | Blocks MVP? | Owner |
|---|---|---:|---|
| OpenRouter: selected model endpoint capability, provider ordering/fallback, rate limits, data retention/training terms, DPA, account limits | Capabilities and data practices vary by model endpoint and provider; customer text may contain PII | No for mock; yes for live inference | VELTRIX technical owner and provider; pilot dealership approves personal-data use |
| Meta: current official webhook/API docs, app/page permissions, token lifecycle, signed webhook verification and test account | Needed for safe lead ingestion from Meta | No, mock is sufficient | External provider and pilot dealership |
| AutoStake/CRM: current vendor API documentation, operations, scopes, sandbox, schema, rate/error semantics | No provider capabilities are established in repository documentation | No, mock is sufficient | External provider and pilot dealership |
| Notification vendors: official inbound/outbound/webhook docs, sender identity, template/window/delivery rules and sandbox | Required to distinguish queued, accepted, delivered, failed and replied states | No, channel adapters are deferred | External provider and pilot dealership |
| Calendar/inventory providers: authoritative source, read/write permissions, confirmation semantics and test environment | Prevents false appointment/availability claims | No, deferred | External provider and pilot dealership |

## Settled decisions — do not reopen

- Vercel hosting/deployment; Neon Serverless PostgreSQL; React + TypeScript + Vite; TypeScript Vercel Functions.
- Client-agnostic modular monolith and configurable, replaceable provider adapters.
- Internal database as authoritative source for VELTRIX-managed lead identity, attribution, qualification evidence and operational history; retain records despite external provider outages.
- Three-layer separation of directives, orchestration and deterministic execution.
- AI interprets and proposes; application code validates, authorizes and executes; humans retain authority over consequential or ambiguous cases.
- API delivery and testing are independent of the later dashboard milestone.
- Initial verification uses synthetic data and mocked AI/CRM/communication behavior; no live accounts or customer messages.

## Phase 4.1 completion gate

The synthetic MVP can begin once the technical owner accepts the proposed package/driver choice and tenant-isolation design. Missing dealership policy must cause an explicit placeholder or human-review outcome, not block all foundation work and not be silently invented. Live data and customer-facing operations remain gated by the relevant business and provider approvals above.
