CREATE OR REPLACE VIEW vw_pbi_actuals_vs_budget AS
SELECT
  COALESCE(a.month_key, b.budget_month) AS month_key,
  COALESCE(a.entity_id, b.entity_id) AS entity_id,
  COALESCE(a.account_code, b.account_code) AS account_code,
  COALESCE(a.actual_aed, 0) AS actual_aed,
  COALESCE(b.budget_aed, 0) AS budget_aed,
  COALESCE(a.actual_aed, 0) - COALESCE(b.budget_aed, 0) AS raw_variance_aed
FROM vw_monthly_tb a
FULL OUTER JOIN fact_budget b
  ON a.month_key = b.budget_month
  AND a.entity_id = b.entity_id
  AND a.account_code = b.account_code
ORDER BY month_key, entity_id, account_code;