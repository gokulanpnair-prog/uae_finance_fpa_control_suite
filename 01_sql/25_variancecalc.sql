SELECT
  a.month_key,
  a.entity_id,
  a.account_code,
  a.actual_aed,
  b.budget_aed,
  a.actual_aed - b.budget_aed AS raw_variance_aed
FROM vw_monthly_tb a
JOIN fact_budget b
  ON a.month_key = b.budget_month
  AND a.entity_id = b.entity_id
  AND a.account_code = b.account_code
ORDER BY a.month_key, a.entity_id, a.account_code;