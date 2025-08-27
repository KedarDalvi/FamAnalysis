SELECT
  activation_month,
  ROUND(100 * AVG(total_txns_success_m1 > 0),2) AS m1_active_pct,
  ROUND(100 * AVG(total_txns_success_m2 > 0),2) AS m2_active_pct,
  ROUND(100 * AVG(total_txns_success_m3 > 0),2) AS m3_active_pct,
  ROUND(100 * AVG(retained='True'),2) AS retained_pct
FROM user_retention_baseline
GROUP BY activation_month
ORDER BY activation_month;
