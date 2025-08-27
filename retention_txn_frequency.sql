USE Fam_Analysis;

SELECT
  retained,
  COUNT(*) AS users,

  -- Success-only metrics
  ROUND(AVG((total_txns_success_m1 + total_txns_success_m2 + total_txns_success_m3) / 3), 2) AS avg_success_txns_per_month,
  ROUND(AVG(total_txns_success), 2) AS avg_success_txns_total,

  -- Attempts (success + failed)
  ROUND(AVG((total_txns_attempts_m1 + total_txns_attempts_m2 + total_txns_attempts_m3) / 3), 2) AS avg_attempts_per_month,
  ROUND(AVG(total_txns_success + total_txns_failed), 2) AS avg_attempts_total,

  -- Failures
  ROUND(AVG((total_txns_failed_m1 + total_txns_failed_m2 + total_txns_failed_m3) / 3), 2) AS avg_failed_txns_per_month,
  ROUND(AVG(total_txns_failed), 2) AS avg_failed_txns_total,

  -- Failure rate = failed / attempts
  ROUND(100 * AVG(
    (total_txns_failed_m1 + total_txns_failed_m2 + total_txns_failed_m3) /
    NULLIF(total_txns_attempts_m1 + total_txns_attempts_m2 + total_txns_attempts_m3, 0)
  ), 2) AS avg_failure_rate_pct

FROM user_retention_baseline
GROUP BY retained
ORDER BY retained DESC;
