# Directive: CRM Synchronisation

## 1. Purpose

Safely create and maintain dealership CRM records from the internal lead platform while preserving client isolation, field ownership, external identifiers, retry state, and audit evidence.

**Status:** Initial working draft. CRM vendor, credentials, field mappings, status mappings, synchronization direction, and conflict rules require approval.

## 2. Responsibilities

This directive owns:

- Loading client-specific CRM integration configuration.
- Mapping internal fields and status labels to CRM fields and values.
- Matching or creating external CRM records.
- Preventing CRM duplicate creation during retries.
- Recording external CRM identifiers and synchronization state.
- Retrying temporary failures according to provider and client policy.
- Reconciliation and conflict visibility.

This directive does not:

- Change captured lead attribution or AI qualification ownership.
- Replace internal lead state with CRM-specific labels.
- Delete CRM records unless a separate approved process explicitly authorizes it.
- Silently overwrite salesperson-owned or manually managed fields.
- Determine capture, qualification, follow-up, or appointment availability rules.

## 3. Authority and Data Ownership

The internal database is authoritative for:

- Captured lead identity.
- Advertising attribution.
- AI qualification and qualification evidence.
- Conversation history.
- Internal status and status history.

The dealership CRM is authoritative for dealership-managed sales operations and salesperson ownership when the approved field policy says so.

Field ownership must remain configurable per client and field. Ownership categories include:

- Internal-system-owned.
- CRM-owned.
- Shared with explicit conflict rules.

Do not silently overwrite important attribution, qualification, customer, or salesperson information.

## 4. Trigger

Run after an approved lead creation or update event, a salesperson-approved change, or a scheduled reconciliation task.

## 5. CRM Interface

The core workflow must use an integration interface independent of any CRM provider. Client configuration must define:

- Provider or adapter.
- Credentials reference.
- API and permission settings.
- Field mappings.
- Internal-to-CRM status mappings.
- CRM-to-internal status mappings, where synchronization is bidirectional.
- Duplicate matching policy.
- Field ownership.
- Sync direction.
- Retry limits and intervals.
- Reconciliation schedule.

CRM credentials must remain outside source code and directives.

## 6. Duplicate Matching

Before create or update:

1. Normalize candidate identifiers.
2. Evaluate customer name, normalized phone, and normalized email together.
3. Preserve strong evidence from multiple identifiers.
4. Do not merge on name alone.
5. Do not merge on a single identifier unless the configured policy explicitly approves that evidence.
6. Flag conflicting identifiers or multiple possible matches for human review.
7. Preserve external customer records and interaction history.
8. Distinguish an existing customer from a separate sales opportunity.
9. Record the matching decision and external record selected.

This CRM matching policy supplements internal duplicate matching from [Lead Capture](lead_capture.md).

## 7. Status Mapping

Maintain the canonical internal lead taxonomy in [Lead Qualification](lead_qualification.md). CRM labels are not internal state definitions.

For every client:

- Validate mapped CRM statuses before use.
- Map internal status changes to only configured CRM labels.
- Map approved CRM labels back to internal status where bidirectional synchronization is enabled.
- Quarantine unsupported mappings.
- Record mapping failures as sync conflicts or configuration errors.

## 8. Synchronisation Procedure

1. Load the lead and client CRM configuration.
2. Verify client ownership and integration authorization.
3. Validate required fields and mapping versions.
4. Check for an existing CRM record using the approved matching policy.
5. Update only fields authorized for automation.
6. Preserve salesperson-owned fields unless a field-level rule allows updates.
7. Use idempotency keys or stable internal/external identifiers.
8. Store the external CRM record ID and sync state.
9. Record operation, correlation ID, timestamp, and result.
10. Surface conflicts for human resolution rather than overwriting them silently.

## 9. Retry Policy

- Retain all leads in the internal database regardless of CRM availability.
- Record each attempt, timestamp, and failure reason.
- Retry only configured temporary failures.
- Stop retrying authentication or permission failures that require configuration correction.
- Use bounded progressive intervals.
- Use idempotency controls and existing external IDs to prevent duplicate records.
- Quarantine validation, mapping, and configuration errors.
- Escalate records that exceed the configured retry limit.
- Provide pending, successful, failed, and quarantined visibility.

## 10. Reconciliation Policy

Periodically or event-triggeredly:

- Compare relevant internal and CRM records.
- Identify missing external records, inconsistent fields, and status discrepancies.
- Apply only predefined field-ownership and conflict-resolution rules.
- Automatically resolve discrepancies only where ownership and intended action are unambiguous.
- Flag ambiguous changes for human review.
- Preserve discrepancy and resolution audit history.
- Record reconciliation timestamps and coverage.
- Never overwrite internal advertising attribution or qualification results based on CRM assumptions.

## 11. Failure Handling

- Authentication or permission failure: stop and alert; do not repeatedly retry invalid credentials.
- Temporary provider or rate-limit failure: use bounded backoff.
- Validation or mapping failure: quarantine the operation and report the invalid field.
- Conflict: preserve source data and request human resolution.
- Partial failure: record exactly which operations succeeded and failed.

## 12. Guardrails

- Never synchronize one client's lead to another client's CRM.
- Never delete CRM records without separate approval.
- Never overwrite salesperson notes or manually managed fields by default.
- Never claim success until the CRM confirms the operation.
- Never expose credentials in source code or directives.

## 13. Outputs

- Internal lead ID.
- External CRM record ID.
- Operation and synchronization status.
- Field-level errors or conflicts.
- Retry and reconciliation status.
- Audit event.

## 14. Cross-References

- Capture and internal deduplication: [Lead Capture](lead_capture.md)
- Internal qualification and status: [Lead Qualification](lead_qualification.md)
- Appointment confirmation: [Appointment Booking](appointment_booking.md)
- Sales ownership and escalation: [Sales Escalation](sales_escalation.md)
- Reporting source coverage: [Performance Reporting](performance_reporting.md)

## 15. Open Decisions

- Which CRM is used by the pilot dealership?
- Which system owns each synchronised field?
- Which fields may automation update?
- What duplicate and conflict rules apply?
- What retry limits and reconciliation interval apply?
