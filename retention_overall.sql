DROP TABLE IF EXISTS retention_overall;
CREATE TABLE retention_overall AS
SELECT
  COUNT(*) AS total_users,
  SUM(total_txns_success > 0) AS activated_users,
  ROUND(100 * SUM(total_txns_success > 0) / COUNT(*), 2) AS activated_pct,

  SUM(retained = 'True') AS retained_users,
  ROUND(100 * SUM(retained = 'True') / COUNT(*), 2) AS retention_rate_overall_pct,
  ROUND(100 * SUM(retained = 'True') / NULLIF(SUM(total_txns_success > 0), 0), 2) AS retention_rate_among_activated_pct,

  SUM(churned = 'True') AS churned_users,
  ROUND(100 * SUM(churned = 'True') / COUNT(*), 2) AS churn_pct_overall,
  ROUND(100 * SUM(churned = 'True') / NULLIF(SUM(total_txns_success > 0), 0), 2) AS churn_pct_among_activated,

  SUM(never_active = 'True') AS never_active_users,
  ROUND(100 * SUM(never_active = 'True') / COUNT(*), 2) AS never_active_pct
FROM user_retention_baseline;

SELECT * FROM retention_overall;