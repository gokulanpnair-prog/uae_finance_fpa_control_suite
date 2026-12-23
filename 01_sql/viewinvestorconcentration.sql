SELECT month_key, peak_single_investor_pct, cd34_2025_status
FROM (SELECT DISTINCT DATE_TRUNC('month', nav_date)::DATE AS month_key, peak_single_investor_pct, cd34_2025_status FROM vw_pbi_fund_performance) x
ORDER BY month_key;