CREATE OR REPLACE VIEW vw_pbi_fund_performance AS
WITH qif_monthly AS (
    SELECT
        DATE_TRUNC('month', nav_date)::DATE AS month_key,
        fund_id,
        share_class,
        MAX(top_investor_share_pct) AS peak_single_investor_pct,
        CASE
            WHEN MAX(top_investor_share_pct) >= 30.00 THEN 'FLAG: >=30% (<10 Investor Rule Review)'
            ELSE 'COMPLIANT (<30%)'
        END AS cd34_2025_status
    FROM fact_fund_nav
    GROUP BY 1, 2, 3
)
SELECT
    f.nav_date,
    'ENT_DIFC'::VARCHAR(20) AS entity_id,
    f.fund_id,
    f.share_class,
    f.aum_aed,
    f.nav_per_unit,
    f.mgmt_fee_bps,
    f.net_subscriptions_aed,
    f.top_investor_share_pct,
    q.peak_single_investor_pct,
    q.cd34_2025_status
FROM fact_fund_nav f
INNER JOIN qif_monthly q
    ON DATE_TRUNC('month', f.nav_date)::DATE = q.month_key
   AND f.fund_id = q.fund_id
   AND f.share_class = q.share_class;