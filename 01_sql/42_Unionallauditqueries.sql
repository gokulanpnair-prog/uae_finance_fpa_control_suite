CREATE OR REPLACE VIEW vw_pbi_control_exceptions AS
WITH dup_check AS (
    SELECT
        txn_id,
        posting_date,
        entity_id,
        counterparty_id,
        invoice_no,
        amount_aed,
        COUNT(*) OVER (PARTITION BY counterparty_id, invoice_no, amount_aed) AS dup_count
    FROM fact_gl_actuals
)
SELECT
    'DUP_INVOICE' AS control_code,
    'High' AS severity,
    txn_id AS record_ref,
    posting_date AS event_date,
    entity_id,
    amount_aed AS exposure_aed,
    'Duplicate invoice ' || invoice_no || ' for ' || counterparty_id || ' (' || dup_count || 'x)' AS exception_detail
FROM dup_check
WHERE dup_count > 1
UNION ALL
SELECT
    'UNAPPROVED_GT_50K' AS control_code,
    'High' AS severity,
    g.txn_id AS record_ref,
    g.posting_date AS event_date,
    g.entity_id,
    g.amount_aed AS exposure_aed,
    'Expense > AED 50,000 missing approver_id on account ' || g.account_code AS exception_detail
FROM fact_gl_actuals g
INNER JOIN dim_accounts a ON g.account_code = a.account_code
WHERE a.category IN ('Direct_Cost', 'Opex')
  AND g.amount_aed > 50000
  AND (g.approver_id IS NULL OR TRIM(g.approver_id) = '')
UNION ALL
SELECT
    'WEEKEND_POSTING' AS control_code,
    'Medium' AS severity,
    txn_id AS record_ref,
    posting_date AS event_date,
    entity_id,
    amount_aed AS exposure_aed,
    'Journal posted on UAE weekend (' || TRIM(TO_CHAR(posting_date, 'Day')) || ')' AS exception_detail
FROM fact_gl_actuals
WHERE EXTRACT(DOW FROM posting_date) IN (0, 6)
UNION ALL
SELECT
    'NAV_SPIKE_GT_3PCT' AS control_code,
    'High' AS severity,
    fund_id || '_' || share_class AS record_ref,
    nav_date AS event_date,
    'ENT_DIFC' AS entity_id,
    aum_aed AS exposure_aed,
    'Daily NAV/Unit moved ' || ROUND((nav_per_unit - prev_nav) * 100.0 / NULLIF(prev_nav, 0), 2) || '%' AS exception_detail
FROM (
    SELECT
        nav_date,
        fund_id,
        share_class,
        aum_aed,
        nav_per_unit,
        LAG(nav_per_unit) OVER (PARTITION BY fund_id, share_class ORDER BY nav_date) AS prev_nav
    FROM fact_fund_nav
) n
WHERE prev_nav IS NOT NULL
  AND ABS((nav_per_unit - prev_nav) / NULLIF(prev_nav, 0)) > 0.03;