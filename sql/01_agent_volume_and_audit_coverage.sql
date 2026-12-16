-- ============================================================================
-- 01_agent_volume_and_audit_coverage.sql
-- Business Questions 1 & 2: High-Volume Agents & Unaudited Blind Spots
-- ============================================================================

-- Q1: Which agents handled more than 30 calls? (GROUP BY + HAVING)
SELECT
    a.agent_id,
    a.agent_name,
    TRIM(a.team_name)  AS team_name,
    a.shift,
    COUNT(c.call_id)   AS total_calls
FROM dim_agents a
INNER JOIN fact_calls c
    ON a.agent_id = c.agent_id
GROUP BY a.agent_id, a.agent_name, TRIM(a.team_name), a.shift
HAVING COUNT(c.call_id) > 30
ORDER BY total_calls DESC;

-- Q2: LEFT JOIN Anti-Pattern — Spot agents with 0 QA audits (blind spots)
-- Note: Counting COUNT(q.audit_id) instead of COUNT(*) ensures unaudited
-- agents return 0 instead of 1. Flags AG019 (Mona Lotfy) & AG020 (Ali Mahmoud).
SELECT
    a.agent_id,
    a.agent_name,
    TRIM(a.team_name)   AS team_name,
    a.shift,
    COUNT(q.audit_id)   AS total_audits
FROM dim_agents a
LEFT JOIN fact_qa_audits q
    ON a.agent_id = q.agent_id
GROUP BY a.agent_id, a.agent_name, TRIM(a.team_name), a.shift
ORDER BY total_audits ASC, a.agent_id ASC;
