USE Fam_Analysis;

SELECT
  CASE
    WHEN age BETWEEN 18 AND 19 THEN '18-19'
    ELSE '20+'
  END AS age_group,
  COUNT(*) AS users,

  -- Retained
  SUM(retained = 'True') AS retained_users,
  ROUND(100 * SUM(retained = 'True') / COUNT(*), 2) AS retention_rate_pct,

  -- Churned
  SUM(churned = 'True') AS churned_users,
  ROUND(100 * SUM(churned = 'True') / COUNT(*), 2) AS churn_rate_pct,

  -- Never Active
  SUM(never_active = 'True') AS never_active_users,
  ROUND(100 * SUM(never_active = 'True') / COUNT(*), 2) AS never_active_pct

FROM user_retention_baseline u
JOIN user_details d ON u.user_id = d.user_id
GROUP BY age_group
ORDER BY age_group;
