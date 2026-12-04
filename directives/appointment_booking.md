# Directive: Appointment Booking

## 1. Purpose

Coordinate a requested call, showroom visit, or test drive without promising a time, vehicle, or staff member until availability is confirmed by an approved source or authorized employee.

**Status:** Initial working draft. Appointment types, booking provider, availability sources, operating hours, and confirmation authority require dealership approval.

## 2. Responsibilities

This directive owns:

- Appointment identity and requested type.
- Loading configured timezone, location, duration, and booking policy.
- Retrieving availability from the configured authoritative calendar.
- Recording requested, selected, provisional, confirmed, cancelled, rescheduled, and no-show states.
- Recording booking references and confirmation evidence.
- Escalating conflicts or failures.

This directive does not:

- Infer qualification from appointment intent.
- Confirm CRM or sales-state changes outside [CRM Synchronisation](crm_sync.md).
- Verify vehicle availability unless the configured inventory source is explicitly consulted.
- Send unapproved outbound confirmations.
- Invent staff or vehicle availability.

## 3. Trigger

Run when a customer requests an appointment or an authorized salesperson asks the system to coordinate one.

## 4. Inputs

- Internal lead ID.
- Appointment type.
- Customer-selected preference or requested time.
- Client timezone and location.
- Configured appointment duration and buffer.
- Authoritative calendar integration.
- Configured test-drive and approval policy, if applicable.

## 5. Procedure

1. Confirm the internal lead belongs to the active client.
2. Validate the requested appointment type and required information.
3. Load dealership timezone, location, operating hours, and appointment policy.
4. Retrieve only slots marked available by the configured authoritative calendar.
5. If no live availability integration exists, request confirmation from authorized dealership staff.
6. Offer the prospect only verified or explicitly returned available choices.
7. Obtain the customer's selection.
8. Create a provisional booking only if the integration and dealership policy permit it.
9. Confirm the appointment only after authoritative booking confirmation or authorized staff confirmation.
10. Store the booking reference, confirmed time, timezone, location, and salesperson where applicable.
11. Send the approved confirmation only after confirmation success.
12. Record cancellation, rescheduling, attendance, or no-show outcomes.

## 6. Test-Drive-Specific Checks

Before confirming a test drive, follow dealership-configured policy for:

- Vehicle availability and location.
- Staff availability.
- Required customer eligibility checks.
- Insurance, licence, or safety requirements.
- Required human approval.

Do not collect or retain identity-document data unless the dealership has approved a lawful, secure process.

## 7. State and CRM Interaction

The internal appointment state must remain distinct from CRM appointment status:

- Internal status may be `APPOINTMENT_PENDING` or `APPOINTMENT_BOOKED`.
- CRM status labels are configured by [CRM Synchronisation](crm_sync.md).
- A suggested slot is not a booked appointment.
- A CRM booking reference or external calendar confirmation is required before sending confirmation, unless an explicitly approved authorized staff process provides an equivalent confirmation.

## 8. Guardrails

- Never claim vehicle or staff availability without authoritative confirmation.
- Never create bookings in a staff calendar without authorization.
- Never misrepresent a preferred time as a confirmed time.
- Never bypass test-drive, safety, or human-approval requirements.
- Escalate conflicting availability or special requests.

## 9. Outputs

- Appointment request status.
- Appointment type.
- Selected time, timezone, and location.
- Booking reference and confirmation status.
- Assigned employee, if confirmed and configured.
- Outstanding staff action.
- Audit event.

## 10. Cross-References

- Qualification: [Lead Qualification](lead_qualification.md)
- CRM mapping: [CRM Synchronisation](crm_sync.md)
- Human intervention: [Sales Escalation](sales_escalation.md)
- Follow-up: [Lead Follow-up and Nurturing](lead_followup.md)

## 11. Open Decisions

- Which appointment types are in scope?
- Which calendar or booking platform is authoritative?
- Who can confirm a test drive or other special appointment?
- What are the duration, buffer, cancellation, and reminder rules?
