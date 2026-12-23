CREATE OR REPLACE VIEW vw_uae_ct_monitor AS
WITH entity_pnl AS (
    SELECT
        g.entity_id,
        e.entity_name,
        e.jurisdiction,
        SUM(CASE WHEN a.category = 'Revenue' THEN g.amount_aed ELSE 0 END) AS total_revenue_aed,
        SUM(CASE WHEN a.category = 'Revenue' AND a.is_qualifying_qfzp = FALSE THEN g.amount_aed ELSE 0 END) AS non_qual_revenue_aed,
        SUM(CASE WHEN a.category IN ('Direct_Cost', 'Opex') THEN g.amount_aed ELSE 0 END) AS total_cost_aed
    FROM fact_gl_actuals g
    INNER JOIN dim_entities e ON g.entity_id = e.entity_id
    INNER JOIN dim_accounts a ON g.account_code = a.account_code
    GROUP BY 1, 2, 3
)
SELECT
    entity_id,
    entity_name,
    jurisdiction,
    total_revenue_aed,
    non_qual_revenue_aed,
    (total_revenue_aed - total_cost_aed) AS accounting_profit_aed,
    ROUND(non_qual_revenue_aed * 100.0 / NULLIF(total_revenue_aed, 0), 2) AS non_qual_rev_pct,
    CASE
        WHEN jurisdiction = 'DIFC_QFZP'
         AND non_qual_revenue_aed <= LEAST(total_revenue_aed * 0.05, 5000000)
        THEN 'PASS (Within 5% & AED 5M De Minimis)'
        WHEN jurisdiction = 'DIFC_QFZP'
        THEN 'BREACH (4-Year QFZP Loss Risk)'
        ELSE 'N/A (Mainland Entity)'
    END AS qfzp_status,
    CASE
        WHEN jurisdiction = 'Mainland'
        THEN ROUND(GREATEST(0, (total_revenue_aed - total_cost_aed) - 375000) * 0.09, 2)
        WHEN jurisdiction = 'DIFC_QFZP'
         AND non_qual_revenue_aed <= LEAST(total_revenue_aed * 0.05, 5000000)
        THEN ROUND(GREATEST(0, non_qual_revenue_aed - (total_cost_aed * (non_qual_revenue_aed / NULLIF(total_revenue_aed, 0)))) * 0.09, 2)
        ELSE ROUND(GREATEST(0, total_revenue_aed - total_cost_aed) * 0.09, 2)
    END AS estimated_uae_ct_aed
FROM entity_pnl;