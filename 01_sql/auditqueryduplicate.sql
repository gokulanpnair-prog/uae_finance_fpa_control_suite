SELECT
  txn_id,
  counterparty_id,
  invoice_no,
  amount_aed,
  COUNT(*) OVER (PARTITION BY counterparty_id, invoice_no, amount_aed) AS dup_count
FROM fact_gl_actuals
ORDER BY dup_count DESC, counterparty_id, invoice_no;
