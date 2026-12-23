SELECT
  g.txn_id,
  g.posting_date,
  g.account_code,
  g.amount_aed,
  g.approver_id
FROM fact_gl_actuals g
INNER JOIN dim_accounts a ON g.account_code = a.account_code
WHERE a.category IN ('Direct_Cost', 'Opex')
  AND g.amount_aed > 50000
  AND (g.approver_id IS NULL OR TRIM(g.approver_id) = '')
ORDER BY g.posting_date;