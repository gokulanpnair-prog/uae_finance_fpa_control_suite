SELECT
  txn_id,
  posting_date,
  TRIM(TO_CHAR(posting_date, 'Day')) AS day_name,
  amount_aed
FROM fact_gl_actuals
WHERE EXTRACT(DOW FROM posting_date) IN (0, 6)
ORDER BY posting_date;