# Directive: Lead Capture

## 1. Purpose

Receive and validate approved dealership enquiries, create or match the internal lead record, preserve advertising attribution and original source evidence, and emit a traceable capture outcome.

**Status:** Initial working draft. The pilot dealer has not yet approved the in-scope channels, required fields, consent requirements, or duplicate policy.

## 2. Responsibilities

This directive owns:

- Approved-source verification.
- Payload validation and normalization.
- Preservation of received timestamps and original source attribution.
- Consent and opt-out checks required before outbound communication.
- Internal lead creation or matching.
- Capture-level validation and deduplication outcomes.
- Audit events for capture and persistence.

This directive does not:

- Qualify the buyer's purchasing intent.
- Send customer communications.
- Create or update CRM records.
- Confirm appointments or vehicle availability.
- Route leads to salespeople.
- Produce performance reports.

## 3. Trigger

Run when a new or updated enquiry arrives through an approved source, including a configured form, webhook, WhatsApp integration, phone or voice integration, referral process, or other explicitly approved channel.

Do not connect an unapproved form, ad account, mailbox, messaging account, CRM, or other integration.

## 4. Inputs

Capture the permitted original source payload plus:

- Client or dealership identifier.
- Source and campaign identifiers when available.
- Advertising click identifiers and UTM parameters when available.
- Original received timestamp.
- Customer-provided name and contact details.
- Enquiry text.
- Vehicle or general-interest information provided by the customer.
- Consent status and evidence where applicable.

Optional fields must remain optional unless the pilot dealership approves them as mandatory.

## 5. Procedure

1. Verify that the integration and source are configured for the active client.
2. Verify webhook signatures or equivalent authentication where supported.
3. Validate payload structure, size, content type, and required fields.
4. Normalize values without changing the meaning of customer-provided information.
5. Preserve the original received timestamp, source payload where permitted, and attribution identifiers.
6. Represent missing values as unknown or null; never infer confirmed facts.
7. Check consent and opt-out state where the result affects inbound or subsequent outbound processing.
8. Check for an existing internal lead using the approved duplicate-matching policy.
9. Create or update the internal lead record and assign `NEW` only when no prior workflow state exists.
10. Record capture, validation, deduplication, and persistence audit events.
11. Return the internal lead ID and capture outcome to the calling integration.

## 6. Internal Lead Record

The internal database is authoritative for:

- Captured lead identity.
- Advertising and campaign attribution.
- Customer-provided and normalized lead fields.
- AI qualification results and evidence.
- Conversation and interaction history.
- Internal lead status and status history.

The dealership CRM is the operational system for dealership-managed sales activities and salesperson ownership. CRM synchronization is defined in [CRM Synchronisation](crm_sync.md).

## 7. Duplicate Matching

Duplicate matching must use a configurable, deterministic policy. Candidate identifiers may include:

- Normalized phone number, including country code.
- Normalized email address, using case-insensitive comparison.
- Customer name.

Rules:

- A name-only match must never cause an automatic merge.
- Conflicting identifiers or multiple possible matches require human review.
- Preserve existing customer and interaction history.
- Distinguish an existing customer from a separate enquiry or sales opportunity.
- Replayed webhooks must not create duplicate leads.
- Record the matching decision and evidence.

CRM duplicate matching and external-record matching are separate from internal lead deduplication. See [CRM Synchronisation](crm_sync.md).

## 8. Data and Consent Handling

- Retain only information approved for the business purpose.
- Preserve the original enquiry text only where retention is permitted.
- Apply client isolation to every lookup and write.
- Never place customer payloads or credentials in permanent `.tmp/` files.
- Never send outbound communication from this directive.
- Store consent evidence and communication preferences when required by the approved consent model.

## 9. Failure Handling

- Invalid or unauthenticated requests: reject without creating a lead.
- Missing required fields: return a validation error and record a safe diagnostic.
- Duplicate detected: follow the approved duplicate policy and return the existing or matched lead outcome.
- Database unavailable: retain no unconfirmed success claim and use the approved bounded retry behavior.
- Unknown failures: return a correlation ID and safe error details for investigation.
- External CRM failure does not invalidate a successfully captured internal lead.

## 10. Outputs

- Internal lead ID or existing matched lead ID.
- Capture status.
- Source and campaign attribution.
- Validation and deduplication outcome.
- Internal status.
- Audit or correlation ID.

## 11. Acceptance Criteria

- One valid request creates or matches exactly one internal lead.
- Replaying the same webhook does not create unintended duplicates.
- Invalid or unauthenticated requests are rejected.
- Original received timestamp and available attribution are retained.
- No outbound message is sent.
- Internal lead qualification is not performed here.
- Client isolation is enforced for every read and write.

## 12. Cross-References

- Qualification: [Lead Qualification](lead_qualification.md)
- CRM mapping and external duplicate matching: [CRM Synchronisation](crm_sync.md)
- Follow-up eligibility: [Lead Follow-up and Nurturing](lead_followup.md)
- Reporting: [Performance Reporting](performance_reporting.md)

## 13. Open Decisions

- Which channels are in scope for the pilot?
- Which fields are mandatory?
- What consent evidence must be stored?
- What is the exact internal duplicate-matching policy?
- What retention period applies?
- Which source and campaign fields must be captured?
