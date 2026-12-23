CREATE OR REPLACE VIEW vw_einvoice_readiness AS
WITH mainland_b2b AS (
    SELECT
        DATE_TRUNC('month', g.posting_date)::DATE AS month_key,
        g.entity_id,
        e.annual_rev_tier,
        g.e_invoice_status,
        COUNT(*) AS invoice_count,
        SUM(g.amount_aed) AS invoice_value_aed
    FROM fact_gl_actuals g
    INNER JOIN dim_entities e ON g.entity_id = e.entity_id
    INNER JOIN dim_accounts a ON g.account_code = a.account_code
    WHERE e.jurisdiction = 'Mainland'
      AND a.category = 'Revenue'
      AND g.e_invoice_status IN ('PINT_XML', 'PDF_LEGACY')
    GROUP BY 1, 2, 3, 4
)
SELECT
    month_key,
    entity_id,
    annual_rev_tier,
    SUM(invoice_count) AS total_b2b_invoices,
    SUM(CASE WHEN e_invoice_status = 'PINT_XML' THEN invoice_count ELSE 0 END) AS pint_compliant_count,
    SUM(CASE WHEN e_invoice_status = 'PDF_LEGACY' THEN invoice_count ELSE 0 END) AS pdf_legacy_count,
    ROUND(
        SUM(CASE WHEN e_invoice_status = 'PINT_XML' THEN invoice_count ELSE 0 END) * 100.0
        / NULLIF(SUM(invoice_count), 0), 2
    ) AS readiness_pct,
    LEAST(5000, SUM(CASE WHEN e_invoice_status = 'PDF_LEGACY' THEN invoice_count ELSE 0 END) * 100) AS monthly_doc_penalty_aed
FROM mainland_b2b
GROUP BY month_key, entity_id, annual_rev_tier;