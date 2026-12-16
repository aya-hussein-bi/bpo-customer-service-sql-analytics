# VoxServe Global CX — BPO Customer Service & Quality Analytics (SQL + Power BI)

![Power BI Dashboard Cover](assets/dashboard_cover.png)

> **End-to-End Customer Operations, SLA & QA Coaching Case Study**  
> Built by **Aya Hussein** • Data & BI Reporting Analyst  
> [LinkedIn Video Walkthrough](https://lnkd.in/p/edzqHxsF) | [LinkedIn Profile](https://www.linkedin.com/in/aya-hussein-460985418/)

---

## Executive Summary

Customer service operations often track headline metrics (Total Calls, SLA %, Avg CSAT) without pinpointing *why* SLAs drop or *which* agents have blind spots in Quality Assurance (QA) coverage.

Using SQL (MySQL/PostgreSQL-compatible) and a 3-page Dark Glassmorphic Power BI dashboard across **600 customer calls**, **240 QA audits**, and **20 bilingual & English agents** (`Aug – Oct 2026`), this project uncovers three immediate operational fixes:

1. **Lunch-Wave Abandonment Spike (`13:00–15:00`):** October call abandonment surges to **19%–23%** between 1:00 PM and 3:00 PM (vs. 3%–8% during off-peak hours), driving overall SLA down from **79% (August)** to **64% (October)**.
2. **#1 QA Defect (`Hold Procedure`):** **Hold Procedure** caused **14 failed audits**, concentrated in the `Billing_ES` Evening shift.
3. **QA Audit Blind Spots:** A `LEFT JOIN` audit coverage check revealed **2 agents (`AG019` Mona Lotfy & `AG020` Ali Mahmoud)** had **0 QA audits** over the entire 3-month window.

---

## Dataset & Star Schema

| File | Grain | Rows | Notes |
| :--- | :--- | :---: | :--- |
| `data/dim_agents.csv` | 1 row per agent (`AG001`–`AG020`) | 20 | 4 Queues (`Billing_ES`, `TechSupport_EN`, `Retention_VIP`, `General_EN`), 2 Shifts (`Morning`, `Evening`). Contains 2 trailing-space rows cleaned via `TRIM()`. |
| `data/fact_calls.csv` | 1 row per customer interaction | 600 | Phone / Chat / Email, `within_sla` (`1`/`0`), `status` (`Answered`/`Abandoned`), and `csat_score` (`NULL` preserved for non-respondents). |
| `data/fact_qa_audits.csv` | 1 row per QA evaluation | 240 | `audit_score`, `audit_result` (`Pass`/`Fail`), and `defect_category`. |

---

## SQL Case Study Index (`sql/`)

| Script | SQL Techniques Used | Business Question Answered |
| :--- | :--- | :--- |
| [`00_schema_and_cleaning.sql`](sql/00_schema_and_cleaning.sql) | `CREATE TABLE`, `LENGTH()`, `TRIM()`, `UPDATE`, `COUNT()` | Build relational schema, detect & clean trailing whitespace, and validate `NULL` CSAT preservation. |
| [`01_agent_volume_and_audit_coverage.sql`](sql/01_agent_volume_and_audit_coverage.sql) | `INNER JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING` | Find high-volume agents (`> 30` calls) and flag agents with **`0` QA audits**. |
| [`02_team_shift_kpis_case_when.sql`](sql/02_team_shift_kpis_case_when.sql) | `SUM(CASE WHEN ...)`, `ROUND()`, `AVG()` | Compute `abandon_rate_pct`, `sla_pct`, and `avg_csat` across every Queue × Shift. |
| [`03_qa_coaching_cte.sql`](sql/03_qa_coaching_cte.sql) | CTE (`WITH`), Conditional Aggregation | Flag agents below the **80% QA Pass Rate** threshold for targeted coaching. |
| [`04_october_lunch_rush_and_defects.sql`](sql/04_october_lunch_rush_and_defects.sql) | Date Filtering, CTE + `RANK() OVER (PARTITION BY ...)` | Diagnose the `13:00–15:00` October abandonment spike and rank QA defects per team. |

---

## Recommendations for Operations & WFM

- **Stagger Lunch Breaks:** Split midday break waves across `11:30–14:30` and add 2–3 cross-trained agents during `13:00–15:00` to recover October SLA from `64%` back toward `80%+`.
- **Targeted Hold-Procedure Coaching:** Run a mandatory 30-minute refresher on hold-time check-ins for the `Billing_ES` Evening shift.
- **Automated Audit Sampling Guardrail:** Add a weekly SQL check (`LEFT JOIN ... HAVING COUNT(audit_id) = 0`) so no active agent goes un-audited.
