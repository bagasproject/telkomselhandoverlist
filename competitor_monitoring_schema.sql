-- Competitor Monitoring n8n - PostgreSQL schema
-- Target: PostgreSQL 15+ with pgvector extension available.
-- Run once using a database role allowed to create extensions, tables, indexes and functions.

CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS cm_executions (
  execution_id text PRIMARY KEY,
  ingestion_mode text NOT NULL,
  status text NOT NULL DEFAULT 'RUNNING',
  period_start timestamptz,
  period_end timestamptz,
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  accepted_complaints integer DEFAULT 0,
  report_archived boolean DEFAULT false,
  error_detail text
);

CREATE TABLE IF NOT EXISTS cm_raw_posts (
  post_key text PRIMARY KEY,
  platform text NOT NULL,
  post_id text,
  post_url text,
  creator text,
  post_date timestamptz,
  post_content text NOT NULL,
  brand_hint text,
  likes bigint DEFAULT 0,
  replies bigint DEFAULT 0,
  reposts bigint DEFAULT 0,
  shares bigint DEFAULT 0,
  quotes bigint DEFAULT 0,
  views bigint DEFAULT 0,
  followers bigint DEFAULT 0,
  raw_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  execution_id text,
  classification_status text DEFAULT 'RAW_INGESTED',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_posts (
  post_key text PRIMARY KEY REFERENCES cm_raw_posts(post_key) ON DELETE CASCADE,
  execution_id text NOT NULL,
  platform text NOT NULL,
  post_id text,
  post_url text,
  creator text,
  post_date timestamptz NOT NULL,
  post_content text NOT NULL,
  competitor_brand text NOT NULL,
  category text NOT NULL,
  specific_issue text NOT NULL,
  normalized_issue_key text NOT NULL,
  complaint_summary text,
  customer_impact text,
  customer_pain_point text,
  competitor_weakness text,
  impact_level text,
  classification_confidence numeric(5,4),
  service_stage text,
  evidence_excerpt text,
  likes bigint DEFAULT 0,
  replies bigint DEFAULT 0,
  reposts bigint DEFAULT 0,
  shares bigint DEFAULT 0,
  quotes bigint DEFAULT 0,
  views bigint DEFAULT 0,
  followers bigint DEFAULT 0,
  total_interactions bigint DEFAULT 0,
  engagement_rate_pct numeric(10,4),
  engagement_band text,
  embedding vector(1536),
  group_id bigint,
  raw_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_issue_groups (
  group_id bigserial PRIMARY KEY,
  competitor_brand text NOT NULL,
  category text NOT NULL,
  normalized_issue_key text NOT NULL,
  group_label text NOT NULL,
  centroid_embedding vector(1536) NOT NULL,
  complaint_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_issue_group_members (
  post_key text PRIMARY KEY REFERENCES cm_posts(post_key) ON DELETE CASCADE,
  group_id bigint NOT NULL REFERENCES cm_issue_groups(group_id) ON DELETE CASCADE,
  similarity_distance double precision,
  assigned_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_exclusions (
  exclusion_id bigserial PRIMARY KEY,
  execution_id text,
  post_key text,
  exclusion_stage text,
  exclusion_reason text,
  post_payload jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(execution_id, post_key, exclusion_stage)
);

CREATE TABLE IF NOT EXISTS cm_data_quality_events (
  event_id bigserial PRIMARY KEY,
  execution_id text,
  post_key text,
  source_platform text,
  validation_error text,
  raw_payload jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_manual_review_queue (
  post_key text PRIMARY KEY REFERENCES cm_raw_posts(post_key) ON DELETE CASCADE,
  execution_id text,
  confidence numeric(5,4),
  review_reason text,
  status text NOT NULL DEFAULT 'PENDING',
  candidate_payload jsonb,
  reviewer text,
  reviewer_notes text,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_recommendations (
  recommendation_id bigserial PRIMARY KEY,
  execution_id text NOT NULL,
  group_id bigint NOT NULL REFERENCES cm_issue_groups(group_id),
  competitor_brand text,
  category text,
  opportunity_score integer,
  opportunity_statement text,
  recommended_action_type text,
  recommended_action text,
  target_own_brand text,
  rationale text,
  implementation_horizon text,
  priority text,
  trend_label text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(execution_id, group_id)
);

CREATE TABLE IF NOT EXISTS cm_report_archive (
  execution_id text PRIMARY KEY REFERENCES cm_executions(execution_id) ON DELETE CASCADE,
  period_start timestamptz,
  period_end timestamptz,
  report_json jsonb NOT NULL,
  report_text text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_delivery_logs (
  delivery_id bigserial PRIMARY KEY,
  execution_id text,
  part_index integer,
  part_count integer,
  provider_message_id text UNIQUE,
  recipient text,
  api_status text,
  delivery_status text,
  provider_timestamp timestamptz,
  provider_error jsonb,
  error_detail text,
  message_body text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cm_workflow_errors (
  error_id bigserial PRIMARY KEY,
  workflow_id text,
  workflow_name text,
  execution_id text,
  last_node text,
  error_message text,
  error_stack text,
  failed_at timestamptz
);

CREATE INDEX IF NOT EXISTS idx_cm_posts_date_brand ON cm_posts(post_date DESC, competitor_brand);
CREATE INDEX IF NOT EXISTS idx_cm_posts_group_date ON cm_posts(group_id, post_date DESC);
CREATE INDEX IF NOT EXISTS idx_cm_posts_category_date ON cm_posts(category, post_date DESC);
CREATE INDEX IF NOT EXISTS idx_cm_raw_posts_platform_date ON cm_raw_posts(platform, post_date DESC);
CREATE INDEX IF NOT EXISTS idx_cm_groups_brand_category ON cm_issue_groups(competitor_brand, category);
CREATE INDEX IF NOT EXISTS idx_cm_groups_embedding ON cm_issue_groups USING hnsw (centroid_embedding vector_cosine_ops);
CREATE INDEX IF NOT EXISTS idx_cm_manual_review_status ON cm_manual_review_queue(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_cm_delivery_status ON cm_delivery_logs(delivery_status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_cm_raw_content_trgm ON cm_raw_posts USING gin (post_content gin_trgm_ops);

CREATE OR REPLACE FUNCTION cm_assign_issue_group(
  p_post_key text,
  p_brand text,
  p_category text,
  p_issue_key text,
  p_specific_issue text,
  p_embedding vector(1536)
)
RETURNS TABLE(group_id bigint, similarity_distance double precision, created_new boolean)
LANGUAGE plpgsql
AS $$
DECLARE
  v_group_id bigint;
  v_distance double precision;
  v_created_new boolean := false;
  v_inserted_post_key text;
BEGIN
  -- Serialize assignment per brand/category to avoid duplicate group creation under concurrent runs.
  PERFORM pg_advisory_xact_lock(hashtext(p_brand || '|' || p_category));

  SELECT g.group_id, (g.centroid_embedding <=> p_embedding)
    INTO v_group_id, v_distance
  FROM cm_issue_groups g
  WHERE g.competitor_brand = p_brand AND g.category = p_category
  ORDER BY g.centroid_embedding <=> p_embedding
  LIMIT 1;

  -- Cosine distance 0 = identical direction; lower is more similar.
  IF v_group_id IS NULL OR v_distance > 0.22 THEN
    INSERT INTO cm_issue_groups (competitor_brand, category, normalized_issue_key, group_label, centroid_embedding, complaint_count)
    VALUES (p_brand, p_category, p_issue_key, p_specific_issue, p_embedding, 0)
    RETURNING cm_issue_groups.group_id INTO v_group_id;
    v_distance := 0;
    v_created_new := true;
  END IF;

  INSERT INTO cm_issue_group_members (post_key, group_id, similarity_distance)
  VALUES (p_post_key, v_group_id, v_distance)
  ON CONFLICT (post_key) DO NOTHING
  RETURNING post_key INTO v_inserted_post_key;

  IF v_inserted_post_key IS NOT NULL THEN
    UPDATE cm_issue_groups g
       SET centroid_embedding = (SELECT AVG(p.embedding) FROM cm_issue_group_members m JOIN cm_posts p ON p.post_key=m.post_key WHERE m.group_id=v_group_id),
           complaint_count = (SELECT COUNT(*)::int FROM cm_issue_group_members m WHERE m.group_id=v_group_id),
           updated_at = now()
     WHERE g.group_id = v_group_id;
  ELSE
    SELECT m.group_id, m.similarity_distance INTO v_group_id, v_distance
    FROM cm_issue_group_members m WHERE m.post_key = p_post_key;
  END IF;

  UPDATE cm_posts SET group_id = v_group_id, updated_at = now() WHERE post_key = p_post_key;
  RETURN QUERY SELECT v_group_id, v_distance, v_created_new;
END;
$$;
