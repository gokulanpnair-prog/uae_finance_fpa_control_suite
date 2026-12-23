WITH p AS (
  SELECT nav_date,
         nav_per_unit,
         LAG(nav_per_unit) OVER (ORDER BY nav_date) AS prev_price
  FROM fact_fund_nav
  WHERE fund_id = 'FND_01' AND share_class = 'Class_A'
)
SELECT nav_date,
       prev_price,
       nav_per_unit,
       ROUND(((nav_per_unit / prev_price) - 1) * 100, 2) AS move_pct
FROM p
WHERE prev_price IS NOT NULL
  AND ABS((nav_per_unit / prev_price) - 1) > 0.02
ORDER BY nav_date;