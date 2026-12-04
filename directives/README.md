# Directives

This directory contains the operational SOPs for Banele Lead Generation.

## Status

These are **initial working drafts** for discovery and pilot design. They are not proof that an integration exists, a dealership has approved a workflow, or that an action is enabled in production.

Before production use, review each directive with the pilot dealership and complete all `TBD` items. Do not invent missing business rules.

## Directive index

| Directive | Purpose |
|---|---|
| `lead_capture.md` | Receive, validate, deduplicate, and record incoming enquiries |
| `lead_qualification.md` | Assess buyer intent using dealership-approved criteria |
| `lead_followup.md` | Manage approved follow-up and nurture lifecycle communications |
| `appointment_booking.md` | Coordinate calls, showroom visits, and test drives |
| `sales_escalation.md` | Route leads and exceptions to dealership staff |
| `crm_sync.md` | Create and update CRM records safely |
| `performance_reporting.md` | Report funnel activity and outcomes |

## Implementation order

1. Confirm the dealership's process, permissions, and data requirements.
2. Finalize `lead_capture.md` and the lead data schema.
3. Agree qualification criteria and finalize `lead_qualification.md`.
4. Agree communication consent, templates, channels, and timing.
5. Configure escalation, booking, and CRM rules.
6. Define reporting metrics and source-of-truth systems.
7. Implement execution scripts only after the relevant workflow and acceptance criteria are approved.

## Conventions

- `TBD` means the dealership or project owner must supply a decision.
- `MUST`, `MUST NOT`, `SHOULD`, and `MAY` express requirement strength.
- Generic workflow rules belong here; client-specific values belong in `clients/<client-name>/`.
- Secrets and customer records do not belong in directives.
- Update a directive only when authorized, and record verified operational learnings.
