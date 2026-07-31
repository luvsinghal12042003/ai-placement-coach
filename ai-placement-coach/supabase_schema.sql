-- ============================================================
-- AI Placement Coach — Supabase Schema
-- Run in Supabase SQL Editor or via psql
-- ============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- SESSIONS TABLE
-- Tracks each user session and its lifecycle
-- ============================================================
CREATE TABLE IF NOT EXISTS sessions (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id        TEXT NOT NULL UNIQUE,        -- e.g. "TG_12345678_1706789012"
  telegram_user_id  TEXT NOT NULL,
  telegram_chat_id  TEXT NOT NULL,
  telegram_username TEXT,
  status            TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active', 'processing', 'complete', 'error', 'expired')),
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at      TIMESTAMPTZ,
  expires_at        TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '24 hours'),
  metadata          JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_sessions_telegram_user ON sessions(telegram_user_id);
CREATE INDEX idx_sessions_status ON sessions(status);
CREATE INDEX idx_sessions_created_at ON sessions(created_at);

-- ============================================================
-- DOCUMENTS TABLE
-- Stores raw uploaded documents and extracted text
-- ============================================================
CREATE TABLE IF NOT EXISTS documents (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  doc_type        TEXT NOT NULL CHECK (doc_type IN ('resume', 'job_description', 'unknown')),
  file_type       TEXT NOT NULL CHECK (file_type IN ('pdf', 'docx', 'txt', 'image', 'text')),
  original_text   TEXT,
  extracted_text  TEXT,
  file_name       TEXT,
  file_size_bytes BIGINT,
  telegram_file_id TEXT,
  ocr_used        BOOLEAN DEFAULT FALSE,
  extraction_confidence DECIMAL(3,2),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  metadata        JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_documents_session ON documents(session_id);
CREATE INDEX idx_documents_type ON documents(doc_type);

-- ============================================================
-- JD_ANALYSES TABLE
-- Stores structured JD analysis output
-- ============================================================
CREATE TABLE IF NOT EXISTS jd_analyses (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  document_id     UUID REFERENCES documents(id),
  company_name    TEXT,
  role_title      TEXT,
  simplified_jd   TEXT,
  role_summary    JSONB,
  responsibilities JSONB,
  required_skills JSONB,
  hidden_expectations JSONB,
  technical_topics JSONB,
  behavioral_skills JSONB,
  difficulty_level JSONB,
  required_experience JSONB,
  ats_keywords    JSONB,
  seven_day_plan  JSONB,
  full_analysis   JSONB,
  model_used      TEXT DEFAULT 'gpt-4o',
  tokens_used     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_jd_analyses_session ON jd_analyses(session_id);

-- ============================================================
-- COMPANY_RESEARCH TABLE
-- Stores Tavily-powered company intelligence
-- ============================================================
CREATE TABLE IF NOT EXISTS company_research (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  company_name    TEXT NOT NULL,
  overview        JSONB,
  business_model  JSONB,
  products        JSONB,
  industry        JSONB,
  competitors     JSONB,
  financials      JSONB,
  recent_news     JSONB,
  swot            JSONB,
  culture         JSONB,
  leadership      JSONB,
  hiring_trends   JSONB,
  full_research   JSONB,
  search_queries  JSONB,
  sources_used    JSONB,
  model_used      TEXT DEFAULT 'gpt-4o',
  tokens_used     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_company_research_session ON company_research(session_id);
CREATE INDEX idx_company_research_name ON company_research(company_name);

-- ============================================================
-- RESUME_ANALYSES TABLE
-- Stores resume vs JD comparison results
-- ============================================================
CREATE TABLE IF NOT EXISTS resume_analyses (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id          TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  resume_document_id  UUID REFERENCES documents(id),
  jd_analysis_id      UUID REFERENCES jd_analyses(id),
  ats_score           INTEGER CHECK (ats_score BETWEEN 0 AND 100),
  match_score         INTEGER CHECK (match_score BETWEEN 0 AND 100),
  ats_grade           TEXT,
  missing_skills      JSONB,
  missing_keywords    JSONB,
  missing_projects    JSONB,
  weak_bullets        JSONB,
  improved_bullets    JSONB,
  star_stories        JSONB,
  certifications      JSONB,
  resume_rewrite      JSONB,
  keyword_analysis    JSONB,
  full_analysis       JSONB,
  model_used          TEXT DEFAULT 'gpt-4o',
  tokens_used         INTEGER,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_resume_analyses_session ON resume_analyses(session_id);

-- ============================================================
-- INTERVIEW_PREPS TABLE
-- Stores generated interview questions and answers
-- ============================================================
CREATE TABLE IF NOT EXISTS interview_preps (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id          TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  hr_questions        JSONB,
  technical_questions JSONB,
  company_questions   JSONB,
  resume_cross_qs     JSONB,
  case_questions      JSONB,
  guesstimates        JSONB,
  interview_strategy  JSONB,
  full_prep           JSONB,
  model_used          TEXT DEFAULT 'gpt-4o',
  tokens_used         INTEGER,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_interview_preps_session ON interview_preps(session_id);

-- ============================================================
-- STUDY_PLANS TABLE
-- Stores multi-timeline study plans
-- ============================================================
CREATE TABLE IF NOT EXISTS study_plans (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  priority_matrix JSONB,
  three_day_plan  JSONB,
  seven_day_plan  JSONB,
  fourteen_day_plan JSONB,
  thirty_day_plan JSONB,
  full_plan       JSONB,
  model_used      TEXT DEFAULT 'gpt-4o',
  tokens_used     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_study_plans_session ON study_plans(session_id);

-- ============================================================
-- RESOURCES TABLE
-- Stores recommended learning resources
-- ============================================================
CREATE TABLE IF NOT EXISTS resources (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  youtube         JSONB,
  courses         JSONB,
  books           JSONB,
  blogs           JSONB,
  github_repos    JSONB,
  cheat_sheets    JSONB,
  practice_platforms JSONB,
  communities     JSONB,
  full_resources  JSONB,
  model_used      TEXT DEFAULT 'gpt-4o',
  tokens_used     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_resources_session ON resources(session_id);

-- ============================================================
-- COVER_LETTERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS cover_letters (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  full_letter     TEXT,
  email_subject   TEXT,
  email_version   TEXT,
  structured_data JSONB,
  model_used      TEXT DEFAULT 'gpt-4o',
  tokens_used     INTEGER,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cover_letters_session ON cover_letters(session_id);

-- ============================================================
-- LINKEDIN_MESSAGES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS linkedin_messages (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id          TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  connection_notes    JSONB,
  follow_up_sequence  JSONB,
  inmail_message      JSONB,
  thank_you_notes     JSONB,
  structured_data     JSONB,
  model_used          TEXT DEFAULT 'gpt-4o',
  tokens_used         INTEGER,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_linkedin_messages_session ON linkedin_messages(session_id);

-- ============================================================
-- FINAL_REPORTS TABLE
-- Stores assembled final placement report
-- ============================================================
CREATE TABLE IF NOT EXISTS final_reports (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id        TEXT NOT NULL REFERENCES sessions(session_id) ON DELETE CASCADE,
  report_json       JSONB,
  report_markdown   TEXT,
  pdf_url           TEXT,
  markdown_url      TEXT,
  json_url          TEXT,
  telegram_sent     BOOLEAN DEFAULT FALSE,
  telegram_sent_at  TIMESTAMPTZ,
  total_tokens_used INTEGER,
  total_cost_usd    DECIMAL(10,6),
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_final_reports_session ON final_reports(session_id);

-- ============================================================
-- AUDIT_LOGS TABLE
-- Tracks every step execution for debugging and monitoring
-- ============================================================
CREATE TABLE IF NOT EXISTS audit_logs (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT REFERENCES sessions(session_id) ON DELETE SET NULL,
  step            TEXT NOT NULL,
  status          TEXT NOT NULL CHECK (status IN ('started', 'success', 'error', 'retry', 'skipped')),
  message         TEXT,
  error_details   JSONB,
  duration_ms     INTEGER,
  retry_count     INTEGER DEFAULT 0,
  tokens_used     INTEGER,
  metadata        JSONB DEFAULT '{}'::jsonb,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_session ON audit_logs(session_id);
CREATE INDEX idx_audit_logs_step ON audit_logs(step);
CREATE INDEX idx_audit_logs_status ON audit_logs(status);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- ============================================================
-- ERROR_LOGS TABLE
-- Dedicated error tracking
-- ============================================================
CREATE TABLE IF NOT EXISTS error_logs (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id      TEXT,
  workflow_node   TEXT,
  error_type      TEXT,
  error_message   TEXT,
  stack_trace     TEXT,
  input_data      JSONB,
  retry_count     INTEGER DEFAULT 0,
  resolved        BOOLEAN DEFAULT FALSE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_error_logs_session ON error_logs(session_id);
CREATE INDEX idx_error_logs_resolved ON error_logs(resolved);

-- ============================================================
-- UPDATED_AT TRIGGER FUNCTION
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_sessions_updated_at
  BEFORE UPDATE ON sessions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- Enable RLS for multi-tenant safety
-- ============================================================
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE jd_analyses ENABLE ROW LEVEL SECURITY;
ALTER TABLE company_research ENABLE ROW LEVEL SECURITY;
ALTER TABLE resume_analyses ENABLE ROW LEVEL SECURITY;
ALTER TABLE interview_preps ENABLE ROW LEVEL SECURITY;
ALTER TABLE study_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE resources ENABLE ROW LEVEL SECURITY;
ALTER TABLE cover_letters ENABLE ROW LEVEL SECURITY;
ALTER TABLE linkedin_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE final_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE error_logs ENABLE ROW LEVEL SECURITY;

-- Service role bypass (n8n uses service role key)
-- These policies allow full access via service_role key
CREATE POLICY "service_role_all" ON sessions FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON documents FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON jd_analyses FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON company_research FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON resume_analyses FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON interview_preps FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON study_plans FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON resources FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON cover_letters FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON linkedin_messages FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON final_reports FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON audit_logs FOR ALL TO service_role USING (true);
CREATE POLICY "service_role_all" ON error_logs FOR ALL TO service_role USING (true);

-- ============================================================
-- USEFUL VIEWS
-- ============================================================

-- Session Dashboard View
CREATE OR REPLACE VIEW session_dashboard AS
SELECT
  s.session_id,
  s.telegram_username,
  s.status,
  s.created_at,
  s.completed_at,
  d_jd.doc_type AS jd_uploaded,
  d_res.doc_type AS resume_uploaded,
  ra.ats_score,
  ra.match_score,
  fr.pdf_url,
  fr.telegram_sent,
  s.metadata->>'company_name' AS company_name
FROM sessions s
LEFT JOIN documents d_jd ON d_jd.session_id = s.session_id AND d_jd.doc_type = 'job_description'
LEFT JOIN documents d_res ON d_res.session_id = s.session_id AND d_res.doc_type = 'resume'
LEFT JOIN resume_analyses ra ON ra.session_id = s.session_id
LEFT JOIN final_reports fr ON fr.session_id = s.session_id
ORDER BY s.created_at DESC;

-- Token Usage Summary
CREATE OR REPLACE VIEW token_usage_summary AS
SELECT
  session_id,
  SUM(tokens_used) AS total_tokens,
  COUNT(*) AS steps_completed,
  MIN(created_at) AS first_step,
  MAX(created_at) AS last_step
FROM (
  SELECT session_id, tokens_used, created_at FROM jd_analyses
  UNION ALL SELECT session_id, tokens_used, created_at FROM company_research
  UNION ALL SELECT session_id, tokens_used, created_at FROM resume_analyses
  UNION ALL SELECT session_id, tokens_used, created_at FROM interview_preps
  UNION ALL SELECT session_id, tokens_used, created_at FROM study_plans
  UNION ALL SELECT session_id, tokens_used, created_at FROM resources
  UNION ALL SELECT session_id, tokens_used, created_at FROM cover_letters
  UNION ALL SELECT session_id, tokens_used, created_at FROM linkedin_messages
) all_steps
GROUP BY session_id;
