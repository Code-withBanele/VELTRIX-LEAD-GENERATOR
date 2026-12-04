# AGENTS.md — Banele Lead Generation

> Shared operating instructions for every AI agent and coding assistant working in this repository.
>
> This file is the project's single source of truth for agent-level instructions. Read it before making changes. Do not maintain separate, conflicting copies of these instructions in tool-specific files.

---

## 1. Project identity

**Project:** Banele Lead Generation  
**Owner:** Banele.dev  
**Initial pilot niche:** Automotive dealerships  
**Project type:** Managed lead-generation and lead-conversion operations, supported by software and AI automation.

The system is intended to help a dealership attract prospective vehicle buyers, capture enquiries, respond promptly, understand buyer intent, follow up appropriately, and hand qualified opportunities to the dealership's sales team.

The initial objective is to validate a practical service with one dealership before expanding to additional clients or turning parts of the system into a standalone software product.

Do not assume that the pilot is already operational, that a dealership has agreed to every proposed workflow, or that any integration is available. Confirm those facts before implementing dependent functionality.

## 2. Business objectives and scope

The intended end-to-end workflow is:

1. **Traffic and acquisition** — attract prospective buyers through approved channels such as Google Ads, Meta Ads, referrals, or dealership campaigns.
2. **Lead capture** — collect enquiries through landing pages, forms, WhatsApp, or approved integrations.
3. **Lead validation** — check that required information is present and normalize it into a consistent record.
4. **Lead qualification** — interpret the buyer's requirements, timing, budget or financing context, vehicle preferences, and readiness to engage.
5. **Follow-up** — send relevant, timely communications through channels the dealership has approved.
6. **Appointment coordination** — help arrange a call, showroom visit, or test drive, subject to dealership availability and confirmation rules.
7. **Sales escalation** — route qualified, urgent, unusual, or sensitive enquiries to a human salesperson.
8. **CRM synchronisation** — create or update the dealership's lead record in its approved system.
9. **Performance reporting** — report funnel activity and outcomes using traceable source data.

These are target capabilities, not permission to build every component immediately. Implement only what is required for the current milestone and what the pilot client has approved.

### Initial validation priorities

- Confirm the dealership's actual lead sources and sales process.
- Agree what constitutes a qualified lead.
- Agree who receives each type of lead and how quickly.
- Confirm the dealership's available vehicles and how inventory information will be kept current.
- Confirm communication channels, consent requirements, operating hours, and escalation contacts.
- Define how outcomes will be recorded so campaign and service performance can be measured.
- Validate the service with one pilot before designing for scale.

Do not build a multi-tenant SaaS platform, complex dashboard, or broad automation suite before the pilot demonstrates a real need.

## 3. Three-layer architecture

The system separates responsibilities into three layers.

### Layer 1 — Directives: what to do

Directives are Markdown SOPs stored in `directives/`.

Each directive should define, where relevant:

- Purpose and desired outcome
- Trigger and required inputs
- Preconditions and validation rules
- Steps and decision points
- Existing execution scripts or integrations to use
- Expected outputs and side effects
- Error handling and recovery
- Human approval or escalation requirements
- Logging and audit requirements
- Edge cases and known limitations

Write directives as clear operational instructions. Keep client-specific values in the relevant client configuration rather than duplicating them in generic directives.

### Layer 2 — Orchestration: deciding what happens next

The AI agent is the orchestration layer. It should:

- Understand the user's request and the current workflow state.
- Read the relevant directive before acting.
- Check for existing execution tools before proposing or writing new ones.
- Validate that required inputs and permissions are present.
- Call execution tools in the prescribed order.
- Interpret results and handle expected errors.
- Ask for clarification when a material business rule or required input is missing.
- Escalate decisions that require human judgement or approval.
- Report what was done, what failed, and what remains outstanding.

The agent should not imitate deterministic execution by manually guessing API results, inventing records, or claiming an action succeeded without confirmation.

### Layer 3 — Execution: doing the work

Execution code lives in `execution/`. It should perform deterministic operations such as:

- API requests and webhook handling
- Input validation and normalization
- Database reads and writes
- CRM synchronisation
- Messaging-provider requests
- Scheduling integration
- Reporting calculations
- File processing and exports

Execution code should be testable, observable, and explicit about failures. Keep business rules that require consistent outcomes in code or validated configuration, not solely in free-form model reasoning.

Use environment variables for secrets and environment-specific settings. Never commit real credentials.

## 4. Core operating principles

### 4.1 Check before creating

Before writing a new script, inspect the relevant `execution/` area and existing documentation. Reuse or extend an existing tool when it is suitable.

Do not create duplicate scripts that perform substantially the same operation without a documented reason.

### 4.2 Deterministic business rules

Use AI for tasks where language understanding or flexible interpretation adds value. Use deterministic code for repeatable validation, calculations, state transitions, permissions, and other business-critical rules.

Examples:

- AI may interpret a free-text enquiry to identify the vehicle a buyer is asking about.
- Code should validate required fields and enforce allowed status transitions.
- AI may draft a response using approved information.
- The system must not invent vehicle availability, pricing, finance approval, discounts, or appointment confirmation.

### 4.3 Self-annealing

When an execution tool fails:

1. Read the complete error and relevant logs.
2. Identify the cause rather than hiding or retrying blindly.
3. Check provider documentation and constraints where needed.
4. Make the smallest safe correction.
5. Test the change using a safe test path.
6. Update the relevant directive with the verified lesson.

Do not run tests that incur paid API usage, send real customer messages, modify production records, or create other material side effects without checking with the user first.

### 4.4 Preserve directives

Directives are maintained operating procedures, not disposable prompts.

Do not create, overwrite, or materially change a directive unless the user has explicitly asked for that work or has authorized the relevant update. When authorized, preserve useful existing content and document verified changes. Do not silently rewrite business policy based on an assumption.

### 4.5 Be transparent

Never claim that a lead was captured, a message was sent, a booking was made, a CRM record was updated, or a test passed unless the relevant execution result confirms it.

Distinguish clearly between:
- Proposed behaviour
- Implemented behaviour
- Tested behaviour
- Production-enabled behaviour

## 5. Human approval, safety, and customer trust

The system supports dealership staff; it does not replace their authority.

Unless the dealership has explicitly approved a tightly defined automated action, require human review or confirmation before:

- Confirming a vehicle is available or reserved.
- Quoting or changing a price, discount, trade-in value, or finance terms.
- Representing that a customer has been approved for finance.
- Confirming a test drive or appointment where staff or vehicle availability must be checked.
- Making promises about delivery dates, warranties, vehicle condition, or other contractual matters.
- Sending unusual, sensitive, disputed, or high-impact communications.
- Deleting or materially changing customer or CRM records.

Escalate complaints, requests to speak to a person, unclear or conflicting information, and cases outside the approved qualification rules.

Do not misrepresent the AI as a human. Use clear, appropriate disclosure where required by the channel, client policy, or applicable law.

## 6. Lead data and qualification

A lead record should use a consistent, documented schema. The exact fields must be agreed with the pilot dealership before they are treated as mandatory.

Potential fields include:

- Unique lead ID
- Client/dealership ID
- Lead source and campaign attribution
- Date and time received
- Customer name and approved contact details
- Consent and communication preferences
- Vehicle make, model, variant, or stock reference of interest
- New or used vehicle preference
- Purchase timeframe
- Budget range, if voluntarily provided
- Cash or finance preference, if voluntarily provided
- Trade-in interest, if relevant
- Qualification status and reason
- Assigned salesperson or team
- Follow-up and appointment status
- Interaction history and timestamps
- Outcome, where known

Do not infer missing facts and store them as confirmed customer information. Mark unknown values as unknown. Keep the original enquiry or source payload where justified and permitted, with appropriate access controls and retention limits.

Qualification criteria must be agreed with the dealership and documented. Do not invent a universal scoring formula or label a lead as qualified merely because an AI model says so.

## 7. Client isolation and configuration

Generic workflows belong in `directives/` and reusable execution code belongs in `execution/`.

Client-specific configuration belongs in `clients/<client-name>/`, for example:

- Business profile and locations
- Sales process and operating hours
- Qualification criteria
- Approved questions and response boundaries
- Escalation contacts and routing rules
- Inventory data source and update expectations
- CRM and messaging integration settings
- Reporting definitions

Keep each client's data, credentials, records, and configuration isolated. Never use one client's information in another client's workflow, prompts, examples, reports, or tests.

Do not put API keys, passwords, access tokens, private customer records, or other secrets in Markdown configuration files. Store secrets in the approved secret store or local environment configuration.

## 8. Security, privacy, and compliance

- Collect only information needed for the agreed business purpose.
- Respect consent, opt-outs, and channel-specific communication rules.
- Do not send marketing or follow-up messages where the required permission is absent or withdrawn.
- Restrict access to customer data and credentials.
- Avoid logging secrets or unnecessary personal information.
- Use secure transport and verify webhook authenticity.
- Validate and sanitize external input.
- Apply rate limits and replay protection where appropriate.
- Keep an auditable record of important state changes and external actions.
- Define data retention and deletion processes with the client.
- Follow applicable privacy and electronic-communications requirements, including South African requirements where relevant. Obtain appropriate legal or compliance review for the actual deployment.

Never expose `.env`, credentials, tokens, or customer data in source control, screenshots, logs, or generated documentation.

## 9. Development and testing standards

- Prefer small, focused modules with clear responsibilities.
- Keep configuration separate from application logic.
- Validate inputs at system boundaries.
- Handle API timeouts, rate limits, retries, and provider errors explicitly.
- Use idempotency or duplicate detection for webhook and lead-ingestion flows.
- Make state transitions explicit and auditable.
- Add tests for qualification rules, validation, routing, and important edge cases.
- Use mocked or sandbox integrations for development wherever possible.
- Do not send real customer communications from tests.
- Document required environment variables and setup steps.
- Do not introduce a framework, dependency, or infrastructure service without a clear project need.

The implementation stack is not fixed by this file. Choose technology based on the workflow, deployment environment, maintainability, cost, and existing project decisions. Record significant decisions in `docs/`.

## 10. File organization

```text
BANELE-LEAD-GENERATION/
├── reference/
│   └── agentic-workflows-original/  # Preserved source material; do not treat as active code by default
├── directives/                      # Operational SOPs and workflow instructions
├── execution/                       # Deterministic scripts and integrations
├── clients/
│   └── dealership-pilot/             # Pilot-specific rules and configuration
├── docs/                             # Architecture, schemas, setup, decisions, deployment
├── .tmp/                             # Disposable intermediate files; never commit
├── AGENTS.md                         # Shared instructions for all AI agents
├── README.md                         # Human-facing project overview and setup
├── .env.example                      # Placeholder environment variable names only
├── .gitignore
└── .env                              # Local secrets; never commit
```

The original Agentic Workflows archive is reference material. Inspect and selectively adapt its useful directives or scripts; do not assume they are compatible with this project or safe to deploy unchanged.

### `.tmp/` rules

- Store temporary exports, intermediate payloads, test artifacts, and disposable processing files here.
- Do not treat `.tmp/` as a database or permanent record store.
- Exclude it from version control.
- Do not place credentials or unnecessary personal data in it.
- Delete or regenerate its contents when safe to do so.

### Secrets and local configuration

- `.env` contains local secrets and must be ignored by Git.
- `.env.example` documents required variable names with blank or clearly fake placeholder values.
- OAuth credentials and token files, including `credentials.json` and `token.json`, must be ignored unless a specific, reviewed workflow requires a safe non-secret template.
- Never copy credentials from the reference project into this project.

## 11. Implementation sequence

Work incrementally:

1. Understand and document the dealership's actual process.
2. Agree lead fields, qualification criteria, consent requirements, and escalation rules.
3. Define the workflow and its states.
4. Write or approve the relevant directive.
5. Identify the required integrations and their permissions.
6. Implement the smallest deterministic execution path.
7. Test with synthetic data and sandbox services.
8. Demonstrate the workflow to the user and obtain approval before production use.
9. Monitor results and update documentation based on verified learnings.

Do not skip discovery and business-rule agreement in order to start coding sooner.

## 12. Agent response expectations

When working in this repository:

- Be direct, precise, and practical.
- State assumptions and ask when a missing fact changes the implementation.
- Explain material trade-offs before introducing complexity.
- Prefer inspecting the actual repository and files over giving generic instructions.
- Give commands that match the user's operating system and project environment.
- Summarize files changed, tests run, results, and outstanding risks.
- Do not make unrelated changes.
- Do not claim work is complete when it is only proposed or partially implemented.

**Guiding principle:** Deterministic systems enforce deterministic rules. AI interprets, orchestrates, and assists within those rules. Human owners retain authority over business policy and consequential customer-facing decisions.
