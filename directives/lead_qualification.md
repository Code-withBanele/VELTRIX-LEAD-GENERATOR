# Directive: Lead Qualification

## 1. Purpose

Interpret an incoming vehicle enquiry and assess it consistently against dealership-approved criteria, while keeping AI interpretation separate from deterministic state and routing decisions.

**Status:** Initial working draft. Qualification rules, required fields, and thresholds require pilot-dealership approval.

## 2. Responsibilities

This directive owns:

- Loading the approved, versioned qualification rules for the active client.
- Reviewing captured facts and prior interaction history.
- Asking only approved questions, when customer interaction is authorized.
- Distinguishing customer-stated facts, AI interpretations, and unknown values.
- Applying deterministic qualification rules.
- Recording qualification evidence and rule version.
- Recommending a nurture, sales, human-review, or follow-up action.

This directive does not:

- Create or update external CRM records.
- Confirm vehicle availability or pricing.
- Confirm or create appointments.
- Send outbound communications.
- Assign a CRM salesperson.
- Replace [Sales Escalation](sales_escalation.md).

## 3. Trigger

Run after a lead has been captured and validated, or when an authorized user requests requalification after material new information.

## 4. Inputs

- Internal lead record and interaction history.
- Customer-stated vehicle requirements.
- Dealership-approved qualification configuration.
- Current inventory verification result, if relevant and available.
- Consent and communication preferences.
- Configuration rule and policy versions.

## 5. Candidate Qualification Dimensions

Use only dimensions approved by the dealership:

- Vehicle make, model, variant, category, or stock reference.
- Purchase timeframe.
- Budget range, if voluntarily provided.
- Cash or finance preference, if voluntarily provided.
- Trade-in interest, if relevant.
- Preferred contact method and suitable contact time.
- Readiness for a call, showroom visit, or test drive.

Do not infer income, creditworthiness, finance approval, or ability to pay.

## 6. Qualification Classification

Classification describes buying intent and is separate from the operational lead status.

| Classification | Meaning |
|---|---|
| `HIGH INTENT` | Strong, evidenced purchasing readiness and willingness to engage or proceed |
| `MEDIUM INTENT` | Genuine interest with uncertainty, comparison, or a longer decision process |
| `LOW INTENT` | Limited engagement or a general enquiry without demonstrated purchasing readiness |
| `UNQUALIFIED` | Invalid, irrelevant, or outside the agreed service criteria |
| `NEEDS HUMAN REVIEW` | Requirements or circumstances require human assessment |

Dealership-specific thresholds and definitions must be configured. The system must not use the LLM summary alone as qualification evidence.

## 7. Canonical Operational Lead Status

Internal status describes workflow position, not intent:

| Status | Meaning |
|---|---|
| `NEW` | Captured and not yet engaged |
| `CONTACTED` | Initial communication attempted or established |
| `ENGAGED` | Prospect has responded and is interacting |
| `QUALIFIED` | Approved criteria identify a genuine sales opportunity |
| `APPOINTMENT_PENDING` | Appointment requested but not confirmed |
| `APPOINTMENT_BOOKED` | Confirmed by the configured authoritative calendar or authorized staff process |
| `NURTURE` | Lifecycle follow-up is active for a prospect not ready to proceed |
| `ESCALATED` | Human intervention or salesperson handling is required |
| `UNQUALIFIED` | Enquiry does not meet approved qualification criteria |
| `LOST` | Withdrawn, purchased elsewhere, declined, or otherwise closed |

CRM status labels are CRM-specific and must be mapped from this internal taxonomy by client configuration.

## 8. Procedure

1. Confirm the lead belongs to the active client.
2. Load the relevant client qualification configuration and version.
3. Review information already supplied and do not ask the prospect to repeat it.
4. Identify only missing information required by approved rules.
5. Ask approved questions conversationally when customer interaction is authorized.
6. Obtain vehicle availability from the configured authoritative inventory source where relevant.
7. Apply deterministic validation and dealership-approved qualification logic.
8. Assign only an approved classification and status transition.
9. Record facts, AI interpretations, unknown values, evidence, and rule version separately.
10. Route policy-sensitive, ambiguous, or capability-exceeding cases to human review.
11. Save the result and audit event.

## 9. Human Review and Escalation

Human review is required for configured cases, including:

- Customer requests a human.
- A discount, exception, trade-in, finance, delivery, warranty, or contractual question is raised.
- Vehicle, pricing, or specifications cannot be verified.
- Appointment booking fails or requires manual intervention.
- Requirements are unusual or outside approved policy.
- A complaint or dispute is raised.

Use [Sales Escalation](sales_escalation.md) for routing and notification.

## 10. Guardrails

- Never treat an LLM-generated summary as customer fact or finance evidence.
- Never claim inventory availability or appointment confirmation without authoritative confirmation.
- Never promise price, discount, finance approval, delivery, warranty, or vehicle condition.
- Never infer a customer is qualified merely because an interaction appears positive.
- Do not mark `APPOINTMENT_BOOKED` without successful confirmation.
- Do not contact a customer where consent is absent, withdrawn, or uncertain.

## 11. Outputs

- Qualification classification.
- Current internal lead status.
- Structured customer facts and unknown fields.
- Evidence supporting the outcome.
- Outstanding questions.
- Recommended next action.
- Human-review flag and reason.
- Qualification rule and configuration version.
- Timestamp and audit event.

## 12. Open Decisions

- What exact evidence constitutes each classification?
- Which fields are mandatory versus optional?
- What exact status transitions are allowed?
- Who approves qualification-rule changes?
- Which cases require mandatory human review?
- Which inventory source is authoritative for the pilot?
