-- ============================================================================
-- 03_qa_coaching_cte.sql
-- Business Question 4: Identify Underperforming Agents (< 80% QA Pass Rate)
-- ============================================================================

-- Step 1 (CTE): Compute total audits, passed audits, pass rate %, and avg score per agent.
-- Step 2: Filter below 80% threshold to build a targeted QA coaching list.
WITH agent_qa AS (
    SELECT
        a.agent_id,
        a.agent_name,
        TRIM(a.team_name)                                       AS team_name,
        a.shift,
        COUNT(q.audit_id)                                       AS total_audits,
        SUM(CASE WHEN q.audit_result = 'Pass' THEN 1 ELSE 0 END) AS passed_audits,
        ROUND(
            100.0 * SUM(CASE WHEN q.audit_result = 'Pass' THEN 1 ELSE 0 END)
            / COUNT(q.audit_id),
            2
        )                                                       AS qa_pass_rate_pct,
        ROUND(AVG(q.audit_score), 2)                            AS avg_audit_score
    FROM dim_agents a
    INNER JOIN fact_qa_audits q
        ON a.agent_id = q.agent_id
    GROUP BY a.agent_id, a.agent_name, TRIM(a.team_name), a.shift
)
SELECT
    agent_id,
    agent_name,
    team_name,
    shift,
    total_audits,
    passed_audits,
    qa_pass_rate_pct,
    avg_audit_score
FROM agent_qa
WHERE qa_pass_rate_pct < 80.0
ORDER BY qa_pass_rate_pct ASC, total_audits DESC;
