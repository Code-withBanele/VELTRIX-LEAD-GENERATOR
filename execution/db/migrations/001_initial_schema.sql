CREATE TABLE IF NOT EXISTS clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  display_name text NOT NULL,
  state text NOT NULL DEFAULT 'active' CHECK (state IN ('active','paused','closed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_issuer text NOT NULL,
  auth_subject text NOT NULL,
  email text,
  display_name text,
  state text NOT NULL DEFAULT 'active' CHECK (state IN ('active','disabled')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (auth_issuer, auth_subject)
);

CREATE TABLE IF NOT EXISTS client_memberships (
  client_id uuid NOT NULL REFERENCES clients(id),
  user_id uuid NOT NULL REFERENCES users(id),
  role text NOT NULL CHECK (role IN ('owner','operator','reviewer','viewer')),
  state text NOT NULL DEFAULT 'active' CHECK (state IN ('active','revoked')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (client_id,user_id)
);

CREATE TABLE IF NOT EXISTS client_config_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  version integer NOT NULL CHECK (version > 0),
  schema_version text NOT NULL,
  config jsonb NOT NULL DEFAULT '{}'::jsonb,
  effective_at timestamptz NOT NULL DEFAULT now(),
  actor_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (client_id,id),
  UNIQUE (client_id,version)
);

CREATE TABLE IF NOT EXISTS integrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  provider text NOT NULL,
  category text NOT NULL CHECK (category IN ('inbound','crm','ai','communication','calendar','inventory')),
  direction text NOT NULL CHECK (direction IN ('inbound','outbound','bidirectional','internal')),
  state text NOT NULL DEFAULT 'configured' CHECK (state IN ('configured','active','paused','disabled')),
  credential_reference text,
  config_version integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (client_id,id)
);

CREATE TABLE IF NOT EXISTS field_mappings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  integration_id uuid NOT NULL,
  version integer NOT NULL CHECK (version > 0),
  direction text NOT NULL CHECK (direction IN ('inbound','outbound')),
  internal_field text NOT NULL,
  external_field text NOT NULL,
  ownership text NOT NULL CHECK (ownership IN ('veltrix','client','shared')),
  transform_key text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,integration_id) REFERENCES integrations(client_id,id),
  UNIQUE (client_id,integration_id,version,direction,internal_field)
);

CREATE TABLE IF NOT EXISTS qualification_workflow_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  version integer NOT NULL CHECK (version > 0),
  state text NOT NULL DEFAULT 'draft' CHECK (state IN ('draft','approved','retired')),
  source text NOT NULL CHECK (source IN ('synthetic_fixture','client_approved')),
  approved_by uuid,
  approved_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (client_id,id),
  UNIQUE (client_id,version),
  CHECK ((state <> 'approved') OR (approved_by IS NOT NULL AND approved_at IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS qualification_questions (
  client_id uuid NOT NULL,
  workflow_version_id uuid NOT NULL,
  question_id text NOT NULL CHECK (length(question_id) BETWEEN 1 AND 100),
  ordinal integer NOT NULL CHECK (ordinal > 0),
  canonical_field text NOT NULL,
  wording text NOT NULL,
  required boolean NOT NULL,
  answer_type text NOT NULL CHECK (answer_type IN ('text','boolean','number','date','single_choice','multi_choice')),
  validation jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (client_id,workflow_version_id,question_id),
  UNIQUE (client_id,workflow_version_id,ordinal),
  FOREIGN KEY (client_id,workflow_version_id) REFERENCES qualification_workflow_versions(client_id,id)
);

CREATE TABLE IF NOT EXISTS lead_sources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  source_type text NOT NULL,
  display_name text NOT NULL,
  state text NOT NULL DEFAULT 'active' CHECK (state IN ('active','paused','disabled')),
  integration_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (client_id,id),
  UNIQUE (client_id,source_type,display_name),
  FOREIGN KEY (client_id,integration_id) REFERENCES integrations(client_id,id)
);

CREATE TABLE IF NOT EXISTS leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_source_id uuid NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  name text,
  email text,
  normalized_email text,
  phone text,
  normalized_phone text,
  enquiry_text text NOT NULL,
  vehicle_interest jsonb NOT NULL DEFAULT '{}'::jsonb,
  purchase_timeframe text,
  budget_min numeric(14,2),
  budget_max numeric(14,2),
  finance_preference text,
  trade_in_interest boolean,
  operational_status text NOT NULL DEFAULT 'NEW' CHECK (operational_status IN ('NEW','CONTACTED','ENGAGED','QUALIFIED','APPOINTMENT_PENDING','APPOINTMENT_BOOKED','NURTURE','ESCALATED','UNQUALIFIED','LOST')),
  retention_until timestamptz,
  UNIQUE (client_id,id),
  FOREIGN KEY (client_id,lead_source_id) REFERENCES lead_sources(client_id,id),
  CHECK (budget_min IS NULL OR budget_min >= 0),
  CHECK (budget_max IS NULL OR budget_max >= 0),
  CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_max >= budget_min)
);
CREATE INDEX IF NOT EXISTS leads_client_created_idx ON leads(client_id,created_at DESC);
CREATE INDEX IF NOT EXISTS leads_client_status_updated_idx ON leads(client_id,operational_status,updated_at DESC);
CREATE INDEX IF NOT EXISTS leads_client_email_idx ON leads(client_id,normalized_email) WHERE normalized_email IS NOT NULL;
CREATE INDEX IF NOT EXISTS leads_client_phone_idx ON leads(client_id,normalized_phone) WHERE normalized_phone IS NOT NULL;

CREATE TABLE IF NOT EXISTS attribution_touches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  observed_at timestamptz NOT NULL DEFAULT now(),
  source text,
  campaign_id text,
  ad_set_id text,
  ad_id text,
  utm jsonb NOT NULL DEFAULT '{}'::jsonb,
  click_ids jsonb NOT NULL DEFAULT '{}'::jsonb,
  provider_reference text,
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS attribution_client_lead_time_idx ON attribution_touches(client_id,lead_id,observed_at);

CREATE TABLE IF NOT EXISTS lead_status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  from_status text,
  to_status text NOT NULL CHECK (to_status IN ('NEW','CONTACTED','ENGAGED','QUALIFIED','APPOINTMENT_PENDING','APPOINTMENT_BOOKED','NURTURE','ESCALATED','UNQUALIFIED','LOST')),
  reason text NOT NULL,
  actor_type text NOT NULL CHECK (actor_type IN ('system','user','ai_proposal','test_fixture')),
  actor_id text,
  correlation_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS status_history_client_lead_time_idx ON lead_status_history(client_id,lead_id,created_at DESC);

CREATE TABLE IF NOT EXISTS qualifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  workflow_version_id uuid,
  classification text NOT NULL CHECK (classification IN ('HIGH INTENT','MEDIUM INTENT','LOW INTENT','UNQUALIFIED','NEEDS HUMAN REVIEW')),
  evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  unknown_fields jsonb NOT NULL DEFAULT '[]'::jsonb,
  rule_version text NOT NULL,
  source_type text NOT NULL CHECK (source_type IN ('synthetic_fixture','client_approved','human_review')),
  human_review_required boolean NOT NULL DEFAULT false,
  human_review_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  FOREIGN KEY (client_id,workflow_version_id) REFERENCES qualification_workflow_versions(client_id,id),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS qualifications_client_lead_time_idx ON qualifications(client_id,lead_id,created_at DESC);

CREATE TABLE IF NOT EXISTS qualification_answers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  workflow_version_id uuid NOT NULL,
  question_id text NOT NULL,
  answer_state text NOT NULL CHECK (answer_state IN ('answered','unknown','ambiguous','declined','not_asked')),
  answer_value jsonb,
  extraction_source text NOT NULL CHECK (extraction_source IN ('customer','ai_extracted','human_entered','test_fixture')),
  evidence_reference text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  FOREIGN KEY (client_id,workflow_version_id,question_id) REFERENCES qualification_questions(client_id,workflow_version_id,question_id),
  UNIQUE (client_id,id),
  CHECK ((answer_state = 'answered') = (answer_value IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS qualification_answers_client_lead_question_idx ON qualification_answers(client_id,lead_id,workflow_version_id,question_id,created_at DESC);

CREATE TABLE IF NOT EXISTS ai_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  task_type text NOT NULL CHECK (task_type IN ('interpretation','qualification_extraction','draft_response')),
  provider text NOT NULL,
  model text,
  prompt_version text NOT NULL,
  input_reference text,
  input_hash text,
  validated_output jsonb,
  outcome text NOT NULL CHECK (outcome IN ('succeeded','invalid_output','failed','human_review')),
  usage_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  latency_ms integer CHECK (latency_ms IS NULL OR latency_ms >= 0),
  error_class text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS ai_runs_client_lead_time_idx ON ai_runs(client_id,lead_id,created_at DESC);

CREATE TABLE IF NOT EXISTS escalations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  reason text NOT NULL,
  state text NOT NULL DEFAULT 'open' CHECK (state IN ('open','acknowledged','resolved','cancelled')),
  urgency text,
  recipient_reference text,
  correlation_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  acknowledged_at timestamptz,
  resolved_at timestamptz,
  resolution text,
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS escalations_client_state_time_idx ON escalations(client_id,state,created_at);

CREATE TABLE IF NOT EXISTS consent_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  channel text NOT NULL,
  purpose text NOT NULL,
  status text NOT NULL CHECK (status IN ('granted','withdrawn','unknown')),
  captured_at timestamptz NOT NULL DEFAULT now(),
  withdrawn_at timestamptz,
  source text,
  evidence_reference text,
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (client_id,id)
);

CREATE TABLE IF NOT EXISTS external_record_mappings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  integration_id uuid NOT NULL,
  lead_id uuid NOT NULL,
  external_type text NOT NULL,
  external_record_id text NOT NULL,
  state text NOT NULL DEFAULT 'active' CHECK (state IN ('active','conflict','disabled')),
  last_synced_at timestamptz,
  FOREIGN KEY (client_id,integration_id) REFERENCES integrations(client_id,id),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (integration_id,external_type,external_record_id),
  UNIQUE (integration_id,lead_id,external_type),
  UNIQUE (client_id,id)
);

CREATE TABLE IF NOT EXISTS sync_operations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  integration_id uuid NOT NULL,
  lead_id uuid,
  operation text NOT NULL CHECK (operation IN ('create','update')),
  state text NOT NULL CHECK (state IN ('queued','running','succeeded','retryable_failure','permanent_failure','conflict','quarantined')),
  idempotency_key text NOT NULL,
  correlation_id text,
  available_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  error_class text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (client_id,integration_id) REFERENCES integrations(client_id,id),
  FOREIGN KEY (client_id,lead_id) REFERENCES leads(client_id,id),
  UNIQUE (integration_id,idempotency_key),
  UNIQUE (client_id,id)
);
CREATE INDEX IF NOT EXISTS sync_operations_client_state_idx ON sync_operations(client_id,state,available_at);

CREATE TABLE IF NOT EXISTS sync_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL,
  sync_operation_id uuid NOT NULL,
  attempt_number integer NOT NULL CHECK (attempt_number > 0),
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  outcome text NOT NULL CHECK (outcome IN ('succeeded','transient_failure','permanent_failure','conflict')),
  provider_status text,
  error_class text,
  safe_detail text,
  FOREIGN KEY (client_id,sync_operation_id) REFERENCES sync_operations(client_id,id),
  UNIQUE (sync_operation_id,attempt_number),
  UNIQUE (client_id,id)
);

CREATE TABLE IF NOT EXISTS idempotency_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  scope text NOT NULL,
  key text NOT NULL,
  request_hash text NOT NULL,
  response_status integer,
  response_reference text,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  UNIQUE (client_id,scope,key),
  CHECK (expires_at > created_at)
);
CREATE INDEX IF NOT EXISTS idempotency_expiry_idx ON idempotency_records(expires_at);

CREATE TABLE IF NOT EXISTS outbox_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  aggregate_type text NOT NULL,
  aggregate_id uuid NOT NULL,
  event_type text NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  published_at timestamptz,
  next_attempt_at timestamptz NOT NULL DEFAULT now(),
  attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
  lease_owner text,
  lease_until timestamptz
);
CREATE INDEX IF NOT EXISTS outbox_due_idx ON outbox_events(next_attempt_at,created_at) WHERE published_at IS NULL;
CREATE INDEX IF NOT EXISTS outbox_aggregate_idx ON outbox_events(client_id,aggregate_type,aggregate_id,created_at);

CREATE TABLE IF NOT EXISTS audit_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES clients(id),
  actor_type text NOT NULL CHECK (actor_type IN ('system','user','ai_proposal','test_fixture')),
  actor_id text,
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id text NOT NULL,
  correlation_id text,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  safe_metadata jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX IF NOT EXISTS audit_client_time_idx ON audit_events(client_id,occurred_at DESC);
CREATE INDEX IF NOT EXISTS audit_entity_time_idx ON audit_events(client_id,entity_type,entity_id,occurred_at);

-- The non-login role must be created and assigned to the application's login
-- role before this migration runs. It must never have BYPASSRLS.
GRANT USAGE ON SCHEMA public TO veltrix_app;
GRANT SELECT ON clients TO veltrix_app;
GRANT SELECT ON client_memberships, client_config_versions, integrations,
  field_mappings, qualification_workflow_versions, qualification_questions,
  lead_sources TO veltrix_app;
GRANT SELECT,INSERT,UPDATE ON leads, escalations, external_record_mappings,
  sync_operations, idempotency_records, outbox_events TO veltrix_app;
GRANT SELECT,INSERT ON attribution_touches, lead_status_history, qualifications,
  qualification_answers, ai_runs, consent_records, sync_attempts, audit_events
TO veltrix_app;

ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON clients
  USING (id = nullif(current_setting('app.client_id', true), '')::uuid)
  WITH CHECK (id = nullif(current_setting('app.client_id', true), '')::uuid);

DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY[
    'client_memberships','client_config_versions','integrations','field_mappings',
    'qualification_workflow_versions','qualification_questions','lead_sources','leads',
    'attribution_touches','lead_status_history','qualifications','qualification_answers',
    'ai_runs','escalations','consent_records','external_record_mappings','sync_operations',
    'sync_attempts','idempotency_records','outbox_events','audit_events'
  ] LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', table_name);
    EXECUTE format('ALTER TABLE %I FORCE ROW LEVEL SECURITY', table_name);
    EXECUTE format(
      'CREATE POLICY tenant_scope ON %I USING (client_id = nullif(current_setting(''app.client_id'', true), '''')::uuid) WITH CHECK (client_id = nullif(current_setting(''app.client_id'', true), '''')::uuid)',
      table_name
    );
  END LOOP;
END $$;

