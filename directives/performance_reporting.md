# Directive: Performance Reporting

## 1. Purpose

Produce traceable reports on lead acquisition, qualification, follow-up, appointments, CRM progression, and verified sales outcomes using approved source data.

**Status:** Initial working draft. Metric definitions, reporting cadence, source integrations, timezone, and recipients require dealership approval.

## 2. Responsibilities

This directive owns:

- Loading approved reporting configuration and metric definitions.
- Reading only data belonging to the selected client.
- Validating source coverage and data quality.
- Calculating approved metrics deterministically.
- Separating observed facts, estimates, and missing data.
- Recording report scope, source coverage, and metric-definition versions.
- Restricting report delivery to authorized recipients.

AI may interpret trends but must not invent explanations, missing values, or confirmed outcomes.

## 3. Reporting Period

The reporting configuration must define:

- Daily, weekly, monthly, or another approved reporting period.
- Reporting timezone.
- Reporting boundaries and calendar rules.
- Recipient and delivery method.

The pilot's candidate reporting timezone is `Africa/Johannesburg`, but the final client configuration must approve the timezone. It must not be silently assumed by the core implementation.

Reports must preserve separate dates for:

- Lead creation.
- Qualification.
- Appointment requested and confirmed.
- Appointment attendance.
- Verified sale.

A lead captured in one reporting period may convert in another and must retain original attribution.

## 4. Source Systems

All source integrations must remain client-specific and configurable:

| Source | Information |
|---|---|
| Advertising platforms | Spend, impressions, clicks, campaigns, and generated leads |
| Internal lead database | Capture, attribution, qualification, conversations, and status history |
| Dealership CRM | Operational lead progression, appointments, ownership, and sales activity |
| Sales system | Verified sales, transaction dates, vehicles, and revenue, where available |

The CRM is not automatically authoritative for advertising attribution or AI qualification. The internal database retains those values unless a separately approved data-ownership rule says otherwise.

## 5. Metric Definitions

Use only metrics approved by the dealership and supported by available data.

### Lead acquisition

- Leads captured.
- Unique leads after deduplication.
- Duplicate leads.
- Leads by source and campaign.

### Qualification

- Leads by internal qualification classification.
- Leads by internal operational status.
- Qualified-lead count.
- Qualification rate, with explicit numerator and denominator.

### Appointment

- Requested appointments.
- Confirmed appointments.
- Attended appointments.
- Cancellations.
- No-shows.
- Attendance rate and appointment conversion rate.

### Sales

- Verified converted leads.
- Vehicles sold with reliable lead attribution.
- Lead-to-sale conversion rate.
- Revenue and return on advertising spend only when reliable source data and attribution exist.
- Sales by representative.

### Acquisition cost

- Advertising spend.
- Cost per lead.
- Cost per qualified lead.
- Cost per acquisition.

No metric may be calculated when its required source data or a denominator is unavailable. Report the metric as unavailable or incomplete rather than inventing a value.

## 6. Attribution

Preserve:

- Original identifiable source.
- Campaign, ad set, and advertisement identifiers.
- UTM parameters and advertising click identifiers.
- Lead continuity through CRM and sales systems.
- Deduplication results.
- Verified sales relationships.

Candidate attribution is first-touch unless a client-approved alternative is configured.

Do not assign campaign or advertising credit to a sale without a reliable relationship and approved attribution rule.

## 7. Data Validation

Before generation, validate:

- Client isolation.
- Duplicate handling.
- Missing identifiers.
- Missing attribution.
- Timestamp completeness.
- Status mapping coverage.
- Appointments without confirmed booking records.
- Sales records that cannot be linked to a lead.
- Missing or inconsistent sales outcomes.
- Source-system freshness and availability.

Incomplete information must be disclosed.

## 8. Procedure

1. Load the approved reporting configuration and date range.
2. Retrieve data only for the selected client.
3. Validate source completeness and timestamps.
4. Apply documented metric and attribution definitions.
5. Calculate metrics with deterministic processes.
6. Compare periods only when definitions and coverage are compatible.
7. Separate observed facts from estimates or unavailable data.
8. Generate the approved report and deliver only to authorized recipients.
9. Record report period, source coverage, metric/version, and delivery status.

## 9. Alerts

Performance alerts must use approved thresholds. Examples include:

- Sudden acquisition decline.
- High unqualified or duplicate lead volume.
- Increasing cancellations or no-shows.
- Declining conversion.
- Missing or delayed CRM synchronization.
- Advertising or CRM source unavailability.
- Acquisition-cost increases.

An alert must include affected metric, period, observed issue, and configured investigation action. AI may suggest explanations but may not present them as confirmed causes.

## 10. Guardrails

- Every reported metric needs a definition and traceable source.
- A qualified lead is not a sale.
- A booked appointment is not an attended appointment.
- Do not report revenue or ROAS without reliable sales and spend data.
- Do not expose personal customer details in aggregate reports unless authorized.
- Do not attribute sales without an approved attribution relationship.
- Do not silently estimate missing source data.

## 11. Outputs

- Report file or dashboard reference.
- Reporting period and timezone.
- Metric-definition and attribution versions.
- Source coverage and known limitations.
- Generation timestamp.
- Delivery and audit status.

## 12. Cross-References

- Capture and attribution: [Lead Capture](lead_capture.md)
- Qualification and status: [Lead Qualification](lead_qualification.md)
- CRM outcomes: [CRM Synchronisation](crm_sync.md)
- Appointment outcomes: [Appointment Booking](appointment_booking.md)

## 13. Open Decisions

- Which metrics are required for the pilot?
- Which system records confirmed sales and test-drive outcomes?
- What attribution method is approved?
- Who receives reports and how often?
