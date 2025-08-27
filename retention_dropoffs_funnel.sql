USE Fam_Analysis;

SELECT
  COUNT(*) AS total_users,

  -- Month 1 activation
  SUM(total_txns_success_m1 > 0) AS active_m1,
  ROUND(100 * SUM(total_txns_success_m1 > 0) / COUNT(*), 2) AS activation_rate_m1_pct,

  -- From M1 -> M2 (only among users active in M1)
  SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0) AS retained_after_m1,
  ROUND(
    100 * SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0)
      / NULLIF(SUM(total_txns_success_m1 > 0), 0),
    2
  ) AS pct_retained_m2_from_m1,
  ROUND(
    100 - (
      100 * SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0)
        / NULLIF(SUM(total_txns_success_m1 > 0), 0)
    ),
    2
  ) AS pct_drop_after_m1,

  -- From M2 -> M3 (only among users active in both M1 and M2)
  SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0 AND total_txns_success_m3 > 0) AS retained_after_m2,
  ROUND(
    100 * SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0 AND total_txns_success_m3 > 0)
      / NULLIF(SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0), 0),
    2
  ) AS pct_retained_m3_from_m2,
  ROUND(
    100 - (
      100 * SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0 AND total_txns_success_m3 > 0)
        / NULLIF(SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0), 0)
    ),
    2
  ) AS pct_drop_after_m2,

  -- Cumulative to M3 
  ROUND(
    100 * SUM(total_txns_success_m1 > 0 AND total_txns_success_m2 > 0 AND total_txns_success_m3 > 0)
      / COUNT(*),
    2
  ) AS pct_retained_to_m3_overall
FROM user_retention_baseline;
