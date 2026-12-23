SELECT
  t.month_key,
  t.entity_id,
  t.account_code,
  t.actual_aed,
  d.driver_pct,
  ROUND(t.actual_aed * (1 + d.driver_pct / 100), 2) AS budget_aed
FROM vw_monthly_tb t
JOIN dim_budget_assumptions d ON t.account_code = d.account_code
ORDER BY t.month_key, t.entity_id, t.account_code;