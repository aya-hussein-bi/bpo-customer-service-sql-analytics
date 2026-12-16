-- ============================================================================
-- 02_team_shift_kpis_case_when.sql
-- Business Question 3: Queue & Shift Performance Scorecard (SUM + CASE WHEN)
-- ============================================================================

-- Calculate Total Calls, Abandon Rate %, SLA %, and True Avg CSAT
-- broken down by cleaned queue (team_name) and shift.
SELECT
    TRIM(a.team_name)                                                       AS team_name,
    a.shift,
    COUNT(c.call_id)                                                        AS total_calls,
    SUM(CASE WHEN c.status = 'Abandoned' THEN 1 ELSE 0 END)                 AS abandoned_calls,
    ROUND(
        100.0 * SUM(CASE WHEN c.status = 'Abandoned' THEN 1 ELSE 0 END)
        / COUNT(c.call_id),
        2
    )                                                                       AS abandon_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN c.within_sla = 1 THEN 1 ELSE 0 END)
        / COUNT(c.call_id),
        2
    )                                                                       AS sla_pct,
    ROUND(AVG(c.csat_score), 2)                                             AS avg_csat
FROM dim_agents a
INNER JOIN fact_calls c
    ON a.agent_id = c.agent_id
GROUP BY TRIM(a.team_name), a.shift
ORDER BY sla_pct ASC, abandon_rate_pct DESC;
