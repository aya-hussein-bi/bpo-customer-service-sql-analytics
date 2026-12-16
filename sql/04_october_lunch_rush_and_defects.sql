-- ============================================================================
-- 04_october_lunch_rush_and_defects.sql
-- Business Questions 5 & 6: Hourly Abandonment Spike & QA Defect Root Cause
-- ============================================================================

-- Q5: Hourly Abandonment Investigation in October 2026
-- Exposes the 13:00–15:00 lunch-wave staffing gap where abandonment spikes.
SELECT
    call_hour,
    COUNT(call_id)                                          AS total_calls,
    SUM(CASE WHEN status = 'Abandoned' THEN 1 ELSE 0 END)   AS abandoned_calls,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'Abandoned' THEN 1 ELSE 0 END)
        / COUNT(call_id),
        2
    )                                                       AS abandon_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN within_sla = 1 THEN 1 ELSE 0 END)
        / COUNT(call_id),
        2
    )                                                       AS sla_pct
FROM fact_calls
WHERE call_date >= '2026-10-01'
  AND call_date <= '2026-10-31'
GROUP BY call_hour
ORDER BY abandon_rate_pct DESC, call_hour ASC;

-- Q6: Root-Cause Defect Ranking by Team (Failed Audits Only)
-- Identifies Hold Procedure as the #1 QA defect, concentrated in Billing_ES.
WITH defect_counts AS (
    SELECT
        TRIM(a.team_name)   AS team_name,
        q.defect_category,
        COUNT(q.audit_id)   AS failed_audits,
        RANK() OVER (
            PARTITION BY TRIM(a.team_name)
            ORDER BY COUNT(q.audit_id) DESC
        )                   AS defect_rank
    FROM dim_agents a
    INNER JOIN fact_qa_audits q
        ON a.agent_id = q.agent_id
    WHERE q.audit_result = 'Fail'
    GROUP BY TRIM(a.team_name), q.defect_category
)
SELECT
    team_name,
    defect_category,
    failed_audits,
    defect_rank
FROM defect_counts
ORDER BY team_name ASC, defect_rank ASC;
