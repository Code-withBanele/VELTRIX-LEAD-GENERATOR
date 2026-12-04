# VELTRIX Phase 4.1 — Implementation Roadmap

**Purpose:** Order implementation so the API and synthetic vertical slice can be built without waiting for a dashboard, provider account, or unapproved dealership policy. The progress note below records the current repository state; later milestones remain planned work.

## Repository conventions

Preserve the current `Docs/` path. Keep the seven operating directives unchanged. The repository now contains an initial React + TypeScript + Vite shell, a root `api/health.ts` Vercel Function, TypeScript/Vite/Vercel configuration, and environment parsing. `execution/` and `clients/` remain empty. Suggested future modules below are plans, not files created by this phase.

## Milestone 1 progress — 2026-12-04

- **Scaffold:** Present. `package.json` declares the React/Vite frontend, Zod environment validation, TypeScript, and Vercel CLI. `src/main.tsx`, `src/App.tsx`, `src/styles.css`, `api/health.ts`, and the TypeScript/Vite/Vercel configuration are present. `.env.example` contains only `APP_ENV=development`; `execution/` and `clients/` remain empty.
- **Install/lockfile:** `npm install` completed with Node system certificate trust enabled and a workspace-local cache at `.tmp/npm-cache`; TLS verification remained enabled. `package-lock.json` is present. A subsequent reinstall repaired a corrupt Windows Lightning CSS optional binary. npm reported 4 high severity dependency advisories; no audit fix was applied.
- **Typecheck/build:** `npm run typecheck` passed. `npm run build` passed and emitted the Vite production bundle.
- **Frontend runtime:** `npm run dev` started successfully and the local root page returned HTTP 200.
- **Health handler:** Direct Web API handler invocation returned `200` for GET and `405` with `Allow: GET` for POST. `/api/health` was not verified through Vercel's local runtime because `vercel dev` stopped with `[NOT_AUTHORIZED]` for the configured token. No deployment or production environment was created.
- **Environment validation/bundle:** Empty configuration defaults to `APP_ENV=development`; an invalid value is rejected with an `APP_ENV` validation error. The production bundle contains no `APP_ENV`, `serverEnvironment`, or `process.env` references. Source inspection confirms the server-only module is not imported by frontend entrypoints.
- **Completion:** The scaffold, typecheck, build, frontend startup, direct health handler, environment validation, and bundle check passed. Full Milestone 1 acceptance remains incomplete because the actual Vercel `/api/health` route could not be exercised locally without a valid Vercel CLI token.

Proposed initial layout:

```text
api/                         # Vercel Function entrypoints
src/
  application/               # Use cases and transaction boundaries
  domain/                    # Canonical types and deterministic rules
  validation/                # Zod schemas for external boundaries
  infrastructure/
    db/                      # Drizzle schema, repositories, migrations
    auth/                    # Identity adapter and client authorization
    ai/                       # AIProvider interface and gateway adapters
    providers/                # Inbound, CRM and future communication adapters
    jobs/                     # Outbox dispatcher/consumer logic
  observability/             # Correlation, safe logs, metrics
dashboard/                   # React + TypeScript + Vite, later milestone
Docs/
directives/
execution/                   # Existing deterministic execution area; reuse only when suitable
clients/                      # Approved non-secret client configuration only
```

## Background-processing decision

**MVP recommendation:** Use a PostgreSQL transactional outbox as the durable ledger and an idempotent, bounded Vercel Function worker invoked by a protected/manual synthetic test path initially. Add a Vercel Cron trigger for recurring production dispatch only after deployment configuration is approved. Claim rows atomically with a lease, process a small batch, record attempts/backoff, and allow later invocations to recover expired leases.

This is the simplest viable starting point because no queue vendor or volume requirement is established, while PostgreSQL is already required. It avoids permanent workers and does not rely on post-response promises. Keep queue publishing behind the dispatcher boundary; introduce a managed queue only when load, latency, fan-out, or retry operations justify another service. Since the database outbox remains authoritative, a queue outage must not lose work.

## Milestones

Each milestone includes implementation-time tests. Milestone 1 checks and results are summarized above; the tests listed for later milestones remain future acceptance work. Synthetic fixtures and mocks are required unless a later approval explicitly covers a sandbox side effect.

### 1. Project foundation and configuration

- **Objective:** Establish TypeScript/Vite/Vercel structure and local/preview configuration boundaries.
- **Expected files/modules:** `package.json`, TypeScript configs, Vite config, Vercel config, `.env.example`, `.gitignore` review, `api/health` route, `src/config`, `Docs/` setup note. Never inspect/copy local secrets into examples.
- **Dependencies:** Established stack and Vercel deployment decision.
- **Deliverables:** Build scripts, API and static frontend skeleton, environment validation, request/correlation conventions.
- **Acceptance:** Clean install/build; API health route works independently of dashboard; secret-shaped variables are required server-side and absent from client bundle.
- **Tests:** Config parsing, health response, build/type check, environment leak check.
- **Blockers/approval:** Vercel project/account and environment names are technical-owner choices; no dealership approval required.

### 2. Database schema and migrations

- **Objective:** Implement only the reduced foundation/MVP schema from `PHASE-4.1-DATABASE-DESIGN.md`.
- **Expected files/modules:** `src/infrastructure/db/schema`, migration directory/config, repository DB client, migration command, schema documentation.
- **Dependencies:** Foundation; decide Drizzle/Drizzle Kit and exact Neon driver mode.
- **Deliverables:** Versioned schema for clients, memberships, sources, leads, attribution, status, qualification, AI runs, escalations, sync operations/attempts/mappings, idempotency, outbox, audit, consent and required config tables.
- **Acceptance:** Migrations apply to a clean development database; composite tenant foreign keys and uniqueness rules reject cross-tenant relations and duplicate operation keys.
- **Tests:** Migration up/clean setup, constraints, tenant FK negative cases. Use an isolated development database.
- **Blockers/approval:** Technical owner confirms ORM/driver and Neon environment. Real data use additionally needs field/retention decisions.

### 3. Database connection and tenant isolation

- **Objective:** Create safe pooled/serverless access and prove tenant scope in both application and database layers.
- **Expected files/modules:** DB connection factory, repositories requiring `clientId`, auth principal context, RLS policies/context helper if adopted, tenant integration tests.
- **Dependencies:** Milestone 2; auth interface can use a test principal before provider choice.
- **Deliverables:** Short transaction helpers, least-privilege app role, explicit migration role, tenant-local context approach and documented RLS behavior.
- **Acceptance:** All tenant repositories require scope; cross-client reads and writes fail even when query input contains another client’s ID; pooled request context does not leak.
- **Tests:** Two-client isolation matrix, RLS bypass/role tests, pool/context reuse tests, transaction rollback tests.
- **Blockers/approval:** Technical owner decides RLS context design and database roles. Production user authentication provider can remain deferred.

### 4. API foundation

- **Objective:** Create independent TypeScript Vercel Function routes and shared response/security handling.
- **Expected files/modules:** `api/v1/*`, route-to-service wiring, error types, request size limits, correlation middleware, rate-limit interface, test auth adapter.
- **Dependencies:** Milestones 1–3.
- **Deliverables:** API versioning, consistent validation errors, safe error details, authorization seams, API documentation or typed contracts.
- **Acceptance:** API can be called with test identity; protected endpoints reject missing/unauthorized context; dashboard not needed.
- **Tests:** Route contract tests, malformed/oversized input, auth boundary tests, safe error/log assertions.
- **Blockers/approval:** Choose production identity provider before real staff access, not before synthetic API testing.

### 5. Canonical contracts and provider adapter framework

- **Objective:** Define provider-neutral lead, qualification, AI, escalation and CRM result contracts.
- **Expected files/modules:** `src/domain/contracts`, `src/validation`, `src/infrastructure/ai/AIProvider`, `src/infrastructure/providers/InboundAdapter`, `CrmAdapter`, mock adapters, capability/error types.
- **Dependencies:** Milestones 1–4; source directives remain authority for business boundaries.
- **Deliverables:** Runtime-validated canonical inputs/outputs, adapter registration/config metadata, explicit error classification, versioned field/status mapping representation.
- **Acceptance:** Mocks implement interfaces; unsupported mapping/model capability is rejected; no provider-specific type leaks into domain services.
- **Tests:** Contract conformance, Zod boundary tests, provider error classification, unsupported feature cases.
- **Blockers/approval:** None for mocks. Provider documentation required for live adapter implementation.

### 6. Lead capture and persistence

- **Objective:** Accept a synthetic lead, validate source, persist lead/attribution/status/audit, and return a confirmed persisted outcome.
- **Expected files/modules:** Capture route, capture service, source registry, normalizers, lead and attribution repositories, capture tests/fixtures.
- **Dependencies:** Milestones 2–5.
- **Deliverables:** Mock source endpoint, canonical lead schema, safe raw payload policy, correlation ID and outbox event.
- **Acceptance:** Valid synthetic lead creates exactly one internal record and preserves received time/available attribution; invalid or unauthenticated source is rejected; CRM outage has no effect on internal persistence.
- **Tests:** Valid/invalid payloads, missing optional data, tenant isolation, transaction rollback, attribution preservation.
- **Blockers/approval:** No business approval for synthetic fixtures. Pilot must approve actual mandatory fields, channels and retention before live ingress.

### 7. Idempotency and duplicate handling

- **Objective:** Prevent replay duplicates while preserving ambiguity for human review.
- **Expected files/modules:** Idempotency repository, canonical normalization, candidate-match service, duplicate outcome types, replay tests.
- **Dependencies:** Milestone 6.
- **Deliverables:** Request idempotency by client/source scope, provider event correlation, candidate matching without name-only auto-merge.
- **Acceptance:** Same request replay returns the original capture outcome; conflicting identifiers/multiple candidates become review outcomes; separate opportunities are not silently collapsed.
- **Tests:** Replay concurrency, same key/different payload rejection, phone/email candidate cases, name-only case, conflicting identifier case.
- **Blockers/approval:** Conservative behavior is sufficient for synthetic MVP. Live merge rules require client approval.

### 8. Qualification and AI engagement engine

- **Objective:** Interpret a synthetic enquiry through a provider-neutral interface, validate output, run deterministic rules where a versioned configuration exists, and produce a draft response proposal.
- **Expected files/modules:** `src/application/interpretLead`, AI orchestrator, prompt/config version interface, mock AI provider, later OpenRouter adapter seam, `qualificationEngine`, `ai_runs` repository, draft response representation.
- **Dependencies:** Milestones 2–5 and 6; no live provider dependency.
- **Deliverables:** Strict schemas for extracted facts/unknowns/classification recommendation; separation of AI interpretation from deterministic qualification; prompt/model metadata; human-review fallback; no-send draft proposal.
- **Acceptance:** Malformed output rejected; model cannot alter status or invoke external tools directly; absent approved qualification rule yields `NEEDS HUMAN REVIEW`; test fixture results are explicitly synthetic; draft is not sent.
- **Tests:** Schema-invalid output, uncertain facts, unsupported claims, no-rule fallback, deterministic rule tests, cost/timeout/error simulation, prompt injection as untrusted lead content.
- **Blockers/approval:** Synthetic mock requires none. Live inference requires provider/model selection, per-task capability checks, data-handling review, spending limits and approval. Dealership qualification rules block production classification, not pipeline work.

### 9. Human escalation and durable processing

- **Objective:** Persist required human-review/escalation state and reliably process follow-on work.
- **Expected files/modules:** Escalation service/repository, status transition guard, outbox repository/worker, lease/retry policy, protected worker route, later Vercel Cron configuration.
- **Dependencies:** Milestones 2–8.
- **Deliverables:** Escalation record, reason and review state; atomic status/history/audit/outbox; bounded idempotent outbox dispatch; mock notification boundary only.
- **Acceptance:** Required human-review cases are persisted; retries do not duplicate escalation; transient failures retry; permanent/configuration failures surface; work is recoverable after worker termination; no message is sent.
- **Tests:** Concurrent claim, lease recovery, idempotent retry, poison/config error, escalation creation transaction, cross-tenant worker scope.
- **Blockers/approval:** Synthetic human review is unblocked. Live recipients, urgency targets, operating hours and notification channel require dealership approval.

### 10. Mock CRM synchronization

- **Objective:** Demonstrate an adapter-based CRM create/update lifecycle and honest error state without a dealership account.
- **Expected files/modules:** Mock CRM adapter, sync service, mapping validation, external mapping/sync repositories, mock fixtures.
- **Dependencies:** Milestones 2–9.
- **Deliverables:** Durable sync operation/attempt history, stable idempotency, external record mapping and conflict/quarantine outcomes.
- **Acceptance:** Success creates one mock mapping; retry does not create another; transient, auth/config, validation and conflict outcomes are differentiated; internal lead remains available in every case.
- **Tests:** Repeated request, retry path, invalid mapping, conflict, auth failure, client isolation.
- **Blockers/approval:** Mock adapter is unblocked. Live AutoStake/CRM requires official documentation, vendor confirmation, permissions, credentials, sandbox and approved field ownership/sync direction.

### 11. Synthetic end-to-end verification

- **Objective:** Verify capture → persist → interpret → qualify/review → draft → mocked CRM with traceable state.
- **Expected files/modules:** Synthetic fixtures and test harness, API workflow tests, developer runbook under `Docs/`.
- **Dependencies:** Milestones 1–10.
- **Deliverables:** Repeatable local/CI synthetic scenario with mock AI, mock notification and mock CRM; no dashboard or paid provider.
- **Acceptance:** Replaying the flow is safe; each state is auditable; one tenant cannot access another; no test claims a real message, appointment or CRM write occurred.
- **Tests:** End-to-end happy path and failure/uncertainty cases; tests run without network credentials and external paid services.
- **Blockers/approval:** No pilot policy needed for explicit synthetic rules; ensure fixtures are not presented as approved dealership configuration.

### 12. Minimal management dashboard

- **Objective:** Add a small staff UI after API workflow is independently usable.
- **Expected files/modules:** `dashboard/` React + Vite app; sign-in integration; lead list/detail; qualification/evidence and escalation review; sync status view.
- **Dependencies:** API milestones 4–11; production auth selection for real staff access.
- **Deliverables:** Client-scoped read/review view; no arbitrary workflow policy editor in first cut.
- **Acceptance:** Dashboard uses API only; role-gated client context; it can inspect synthetic leads and review status; API tests do not depend on it.
- **Tests:** Component/route tests, auth/client switching, role access and API contract integration.
- **Blockers/approval:** User roles and provider selection before real staff access; pilot need confirmation before expanding admin configuration.

## External-provider prerequisites

| Integration | Required before live implementation |
|---|---|
| Meta Lead Ads | Current official API/webhook docs; app, page and lead retrieval permissions; access token lifecycle; client account authorization; test page/app and verified signature procedure. |
| Website form / generic capture | Approved canonical fields; source authentication/signature and key rotation; rate/body limits; consent evidence; endpoint owner and test environment. |
| OpenRouter/model provider | Official API/model capability docs; supported structured-output/tool-call details for chosen endpoint; API key and spend limit; endpoint/provider retention/training terms; DPA/data transfer review and approval before personal data. |
| AutoStake / dealership CRM | Vendor API documentation and written confirmation of capabilities; tenant sandbox; credentials/scopes; field/status schema; duplicate and ownership policy; rate limits and webhook/reconciliation behavior. |
| WhatsApp/SMS/email | Chosen vendor’s official API/docs; sender verification; inbound webhook verification; templates/messaging-window or delivery/bounce semantics; consent policy; sandbox/test recipient. |
| Website chat | Approved browser/customer experience, authentication/session approach, abuse controls, origin policy, persistence and retention requirements. |
| Calendar/inventory | Authoritative system and vendor docs; read/write permissions; confirmation semantics; sandbox; dealership safety and human-approval rules. |

Do not infer endpoint paths, permissions, booking guarantees, field availability, or model capabilities from a provider’s name alone.
