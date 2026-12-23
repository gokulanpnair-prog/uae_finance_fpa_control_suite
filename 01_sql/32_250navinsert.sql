INSERT INTO fact_fund_nav (nav_date, fund_id, share_class, aum_aed, nav_per_unit, mgmt_fee_bps, net_subscriptions_aed, top_investor_share_pct)
WITH days AS (
  SELECT d::date AS nav_date, ROW_NUMBER() OVER (ORDER BY d) AS n
  FROM generate_series('2026-01-01'::date, '2026-12-31'::date, '1 day') d
  WHERE EXTRACT(DOW FROM d) NOT IN (0, 6)
),
moves AS (
  SELECT nav_date, n, CASE WHEN n = 100 THEN 0.045 ELSE 0.004 * SIN(n * 1.7) END AS mv
  FROM days
  WHERE n <= 250
),
px AS (
  SELECT nav_date, n, EXP(SUM(LN(1 + mv)) OVER (ORDER BY n)) AS idx
  FROM moves
)
SELECT nav_date, 'FND_01', 'Class_A',
  ROUND((500000000 * idx)::numeric, 2),
  ROUND((100 * idx)::numeric, 4),
  125.00,
  ROUND((1000000 * SIN(n))::numeric, 2),
  ROUND((22 + 6.5 * (SIN(n * 0.5) + 1) / 2)::numeric, 2)
FROM px;