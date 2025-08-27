USE Fam_Analysis;

SELECT
  CASE
    WHEN total_txns_success_m1 > 0 AND total_txns_success_m2 > 0 AND total_txns_success_m3 > 0
      THEN 'M1 → M2 → M3 (3-month streak)'
    WHEN total_txns_success_m1 > 0 AND total_txns_success_m2 > 0
      THEN 'M1 → M2 only'
    WHEN total_txns_success_m2 > 0 AND total_txns_success_m3 > 0
      THEN 'M2 → M3 only'
    ELSE 'No consecutive streak'
  END AS streak_category,
  
  COUNT(*) AS users

FROM user_retention_baseline
WHERE total_txns_success > 0   -- exclude never active
GROUP BY streak_category
ORDER BY users DESC;
