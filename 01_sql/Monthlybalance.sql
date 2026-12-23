SELECT
  DATE_TRUNC('month', posting_date)::DATE AS month_key,
  entity_id,
  account_code,
  SUM(amount_aed) AS actual_aed
FROM fact_gl_actuals
GROUP BY DATE_TRUNC('month', posting_date)::DATE, entity_id, account_code
ORDER BY month_key, entity_id, account_code;