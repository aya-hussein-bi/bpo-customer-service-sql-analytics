-- ============================================================================
-- 00_schema_and_cleaning.sql
-- VoxServe Global CX — BPO Customer Service Operations & QA Analytics
-- Database DDL & Data Quality Validation (MySQL 8+ / PostgreSQL compatible)
-- ============================================================================

CREATE TABLE dim_agents (
    agent_id   VARCHAR(10) PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL,
    team_name  VARCHAR(50)  NOT NULL,
    shift      VARCHAR(20)  NOT NULL,
    hire_date  DATE         NOT NULL
);

CREATE TABLE fact_calls (
    call_id      VARCHAR(12) PRIMARY KEY,
    agent_id     VARCHAR(10) NOT NULL,
    call_date    DATE        NOT NULL,
    call_hour    INT         NOT NULL,
    channel      VARCHAR(20) NOT NULL,
    status       VARCHAR(20) NOT NULL, -- 'Answered' | 'Abandoned'
    talk_seconds INT         NOT NULL,
    within_sla   TINYINT     NOT NULL, -- 1 = Within SLA, 0 = Breached
    csat_score   INT         NULL,     -- NULL when customer skipped survey
    FOREIGN KEY (agent_id) REFERENCES dim_agents(agent_id)
);

CREATE TABLE fact_qa_audits (
    audit_id        VARCHAR(12) PRIMARY KEY,
    agent_id        VARCHAR(10) NOT NULL,
    audit_date      DATE        NOT NULL,
    audit_score     INT         NOT NULL,
    audit_result    VARCHAR(10) NOT NULL, -- 'Pass' | 'Fail'
    defect_category VARCHAR(50) NOT NULL, -- 'None' | 'Hold Procedure' | 'Verification' | 'Tone' | 'Wrong Info'
    FOREIGN KEY (agent_id) REFERENCES dim_agents(agent_id)
);

-- ----------------------------------------------------------------------------
-- Data Cleaning & Integrity Checks
-- ----------------------------------------------------------------------------

-- 1) Detect trailing spaces in team_name (found 2 dirty rows in raw CSV)
SELECT
    agent_id,
    agent_name,
    team_name,
    LENGTH(team_name)       AS raw_len,
    LENGTH(TRIM(team_name)) AS clean_len
FROM dim_agents
WHERE LENGTH(team_name) <> LENGTH(TRIM(team_name));

-- Clean trailing whitespace in place
UPDATE dim_agents
SET team_name = TRIM(team_name);

-- 2) Verify CSAT non-response rate is preserved as NULL (never coerce to 0)
SELECT
    COUNT(*)                                                AS total_calls,
    COUNT(csat_score)                                       AS surveyed_calls,
    SUM(CASE WHEN csat_score IS NULL THEN 1 ELSE 0 END)     AS null_csat_calls,
    ROUND(AVG(csat_score), 2)                               AS true_avg_csat
FROM fact_calls;
