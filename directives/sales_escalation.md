# Directive: Sales Escalation

## 1. Purpose

Route qualified leads and cases requiring human intervention to the correct configured dealership employee or escalation contact with sufficient verified context.

**Status:** Initial working draft. Routing contacts, urgency definitions, response targets, and notification providers require dealership approval.

## 2. Responsibilities

This directive owns:

- Escalation trigger and urgency evaluation.
- Destination and fallback-route resolution.
- Human-handoff context preparation.
- Notification-provider dispatch.
- Escalation acknowledgement and resolution tracking.
- Response-target and missed-response evaluation.
- Internal `ESCALATED` status transitions.

Salesperson identity and operational ownership remain governed through configured CRM routing where supported.

## 3. Escalation Triggers

Escalate when:

- The customer asks to speak to a person.
- The customer is ready for a visit, test drive, or sales conversation and staff action is required.
- The customer raises a complaint or dispute.
- The enquiry concerns discounts, trade-in values, finance decisions, delivery promises, or contractual matters.
- Information is ambiguous or outside approved policy.
- Inventory or appointment information cannot be verified.
- An integration or communication failure requires staff intervention.
- A lead meets a dealership-approved high-priority rule.
- A configured human-approval condition is reached.

## 4. Urgency

Urgency must be determined by approved rules based on customer intent, business impact, time sensitivity, and the need for human intervention.

The directive may use candidate levels, but actual levels and targets must remain configurable:

| Urgency | Typical example | Candidate target |
|---|---|---|
| `CRITICAL` | Serious complaint or immediate human assistance | 5 minutes |
| `HIGH` | Strong purchase intent or time-sensitive requirement | 15 minutes |
| `NORMAL` | Ordinary sales follow-up or nurture engagement | 4 business hours |

Targets must be calculated using configured operating hours and timezone. Urgency is independent of qualification classification.

## 5. Routing

Routing must use configured sales teams, employees, roles, and allocation policies.

Rules:

- Retrieve CRM salespeople and teams where supported.
- CRM is authoritative for operational salesperson identity and ownership under the approved integration.
- Do not assign unconfigured or unavailable personnel.
- Apply configured FIFO or other allocation policies when equally suitable staff are available.
- Preserve internal lead ID and CRM external record ID.
- Escalate to fallback recipients when acknowledgement or routing fails.
- Do not invent salesperson names or availability.

## 6. Procedure

1. Identify the trigger and evaluate urgency using approved rules.
2. Confirm the lead belongs to the active client.
3. Resolve the correct team or recipient.
4. Prepare a concise handoff containing verified facts, customer-stated preferences, interaction history, unresolved questions, and required next action.
5. Clearly label AI interpretations and unknown information.
6. Send the notification through an approved channel.
7. Record escalation creation, recipient, reason, urgency, and notification result.
8. Update internal status and CRM ownership only through approved deterministic transitions.
9. Track acknowledgement and resolution.
10. Follow the configured fallback route if no acknowledgement arrives within the configured target.

## 7. Notifications

Notification providers and recipients must remain configurable. Supported channels may include:

- Email.
- WhatsApp Business.
- Slack or Microsoft Teams.
- CRM notifications.
- Another approved provider.

Notifications must include only context authorized for the recipient:

- Lead reference.
- CRM reference, when available.
- Urgency and reason.
- Relevant verified information and interaction summary.
- Required next action.

Record notification attempt, provider outcome, acknowledgment, reassignment, and resolution.

## 8. Operating Hours

Operating hours must be client-configurable and include:

- Business days.
- Opening and closing times.
- Timezone.
- Public holidays and closures.
- After-hours contacts and procedures.

Outside operating hours:

- Retain the lead internally.
- Continue only permitted AI interaction.
- Use nurture or deferred follow-up where immediate sales intervention is not required.
- Apply approved after-hours escalation for critical cases.
- Never promise a callback or appointment unless confirmed.

## 9. Guardrails

- Do not promise human acceptance or a response time unless confirmed by the process.
- Do not expose one customer's details to an unrelated employee or client.
- Do not silently discard failed notifications.
- Complaints and sensitive matters must not be handled solely autonomously.

## 10. Outputs

- Escalation ID.
- Lead ID.
- Reason and urgency.
- Assigned destination.
- Notification and acknowledgement status.
- Response-target result.
- Resolution outcome.
- Audit event.

## 11. Cross-References

- Qualification: [Lead Qualification](lead_qualification.md)
- CRM ownership: [CRM Synchronisation](crm_sync.md)
- Appointment failure: [Appointment Booking](appointment_booking.md)
- Notification follow-up: [Lead Follow-up and Nurturing](lead_followup.md)

## 12. Open Decisions

- Who receives each escalation type?
- What exact urgency rules apply?
- What are operating-hours and after-hours targets?
- What fallback occurs after no acknowledgement?
