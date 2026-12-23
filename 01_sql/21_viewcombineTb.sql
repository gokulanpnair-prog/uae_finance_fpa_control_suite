CREATE OR REPLACE VIEW vw_monthly_tb AS
SELECT
  DATE_TRUNC('month', g.posting_date)::DATE AS month_key,
  g.entity_id,
  e.entity_name,
  g.account_code,
  a.account_name,
  SUM(g.amount_aed) AS actual_aed
FROM fact_gl_actuals g
INNER JOIN dim_entities e ON g.entity_id = e.entity_id
INNER JOIN dim_accounts a ON g.account_code = a.account_code
GROUP BY DATE_TRUNC('month', g.posting_date)::DATE, g.entity_id, e.entity_name, g.account_code, a.account_name
ORDER BY month_key, g.entity_id, g.account_code;