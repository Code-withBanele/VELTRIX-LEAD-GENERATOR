# Directive: Lead Follow-up and Nurturing

## 1. Purpose

Coordinate timely, permission-based follow-up and nurture genuine prospects who are interested but not yet ready for immediate sales progression.

**Status:** Initial working draft. The pilot dealership has not approved channels, sending accounts, templates, cadence, or consent language.

## 2. Responsibilities

This directive owns:

- Nurture eligibility and exit evaluation.
- Consent, suppression, and contact-window enforcement.
- Follow-up cadence and maximum-attempt checks.
- Approved-template selection and verified personalization.
- Follow-up task creation and replay prevention.
- Communication attempt and delivery-status audit.
- Re-evaluation of purchase intent after subsequent interaction.

Nurturing is a lifecycle stage, not a substitute for qualification. Qualification remains governed by [Lead Qualification](lead_qualification.md).

## 3. Nurture Eligibility

A lead may enter `NURTURE` when the prospect has a genuine interest but is not ready to proceed, such as when they:

- Need more time or are comparing options.
- Have a longer purchase timeline.
- Request follow-up at a later date.
- Need additional information before an appointment or sales conversation.
- Do not meet the configured threshold for immediate sales escalation.

A prospect must not be marked `UNQUALIFIED` solely because purchase readiness is delayed.

## 4. Follow-up Procedure

1. Load the lead, interaction history, client policy, consent state, and approved template.
2. Confirm client ownership and that the channel is configured and permitted.
3. Check suppression, opt-out, and do-not-contact status immediately before sending.
4. Check operating hours, timezone, contact window, cadence, and maximum attempts.
5. Personalize only with verified lead, interaction, and inventory information.
6. Ensure the approved template does not make an unverified commercial or availability claim.
7. Create an idempotent follow-up task and send only where the workflow is authorized.
8. Record the provider response, template/version, timestamp, and delivery status when available.
9. Schedule or stop the next task according to the approved policy.
10. Re-evaluate qualification after a material response.

## 5. Communication Channels

Channels must remain client-configurable and may include:

- Email.
- WhatsApp or other approved messaging.
- Voice, if enabled and authorized.
- Other provider integrations approved for the client.

Channel credentials and business rules must not be hardcoded in this directive or the core application.

## 6. Nurture Exit Conditions

Move a lead out of `NURTURE` when:

- The prospect becomes `QUALIFIED` under approved deterministic rules.
- The prospect requests an appointment or direct salesperson engagement.
- The prospect opts out or requests no further contact.
- The prospect is determined `UNQUALIFIED`.
- A configured nurture period or communication limit is reached.
- Human intervention is required.
- A configured status or ownership rule requires automation to pause.

For exit transitions, record the reason and timestamp.

## 7. Stop Conditions

Stop automated follow-up when:

- Consent is missing, withdrawn, or uncertain.
- The customer opts out or requests no further contact.
- The customer requests a human or raises a complaint.
- The lead becomes converted, closed, disqualified, or otherwise suppressed.
- The maximum approved attempts are reached.
- The contact detail is invalid or a permanent provider failure occurs.
- A salesperson takes ownership and the approved policy pauses automation.

## 8. Guardrails

- Never invent vehicle availability, prices, discounts, financing terms, or appointment availability.
- Never send outside approved channels or contact windows.
- Never bypass an opt-out or suppression.
- Never send duplicate messages due to task replay or webhook retry.
- Use only approved templates or approved AI assistance within template boundaries.
- Provider acceptance is not the same as confirmed delivery or customer receipt.

## 9. Outputs

- Message or task status.
- Channel and template identifier.
- Provider message ID and delivery status, if available.
- Nurture entry date and reason.
- Next follow-up date or stop reason.
- Communication attempt count.
- Nurture exit reason and outcome.
- Audit event.

## 10. Cross-References

- Lead capture and consent: [Lead Capture](lead_capture.md)
- Qualification and classification: [Lead Qualification](lead_qualification.md)
- Appointment coordination: [Appointment Booking](appointment_booking.md)
- Human handoff: [Sales Escalation](sales_escalation.md)
- CRM nurture and status synchronization: [CRM Synchronisation](crm_sync.md)

## 11. Open Decisions

- Which channels and sending accounts are in scope?
- What exact consent evidence is required?
- What cadence and maximum attempts are approved?
- Which templates and languages are approved?
- Which timezone and contact windows apply?
- When does salesperson ownership pause automation?
