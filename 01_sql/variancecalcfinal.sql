CREATE VIEW vw_pbi_actuals_vs_budget AS
SELECT
  COALESCE(a.month_key, b.budget_month) AS month_key,
  COALESCE(a.entity_id, b.entity_id) AS entity_id,
  e.entity_name,
  e.jurisdiction,
  COALESCE(a.account_code, b.account_code) AS account_code,
  acc.account_name,
  acc.category,
  COALESCE(a.actual_aed, 0) AS actual_aed,
  COALESCE(b.budget_aed, 0) AS budget_aed,
  COALESCE(b.forecast_v1_aed, 0) AS forecast_v1_aed,
  COALESCE(a.actual_aed, 0) - COALESCE(b.budget_aed, 0) AS raw_variance_aed
FROM vw_monthly_tb a
FULL OUTER JOIN fact_budget b
  ON a.month_key = b.budget_month
  AND a.entity_id = b.entity_id
  AND a.account_code = b.account_code
INNER JOIN dim_entities e ON COALESCE(a.entity_id, b.entity_id) = e.entity_id
INNER JOIN dim_accounts acc ON COALESCE(a.account_code, b.account_code) = acc.account_code;