INSERT INTO fact_budget (budget_month, entity_id, account_code, budget_aed, forecast_v1_aed)
SELECT
  t.month_key,
  t.entity_id,
  t.account_code,
  ROUND(t.actual_aed * (1 + d.driver_pct / 100), 2),
  ROUND(t.actual_aed * (1 + d.driver_pct / 100), 2)
FROM vw_monthly_tb t
JOIN dim_budget_assumptions d ON t.account_code = d.account_code;