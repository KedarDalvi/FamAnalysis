USE Fam_Analysis;

WITH ranked AS (
  SELECT
    t.user_id,
    t.date_of_transaction,
    ROW_NUMBER() OVER (PARTITION BY t.user_id ORDER BY t.date_of_transaction) AS rn
  FROM Transactions t
  WHERE t.status = 'Completed'
),
first_second AS (
  SELECT
    user_id,
    MIN(CASE WHEN rn = 1 THEN date_of_transaction END) AS first_dt,
    MIN(CASE WHEN rn = 2 THEN date_of_transaction END) AS second_dt
  FROM ranked
  GROUP BY user_id
)
SELECT
  CASE
    WHEN fs.second_dt IS NULL OR DATEDIFF(fs.second_dt, fs.first_dt) > 30
      THEN 'After 30 days or No second txn'
    WHEN DATEDIFF(fs.second_dt, fs.first_dt) <= 7
      THEN 'Within 7 days'
    ELSE 'Within 30 days'
  END AS second_txn_timing,
  COUNT(*) AS users,
  SUM(b.retained = 'True') AS retained_users,
  ROUND(100 * SUM(b.retained = 'True') / COUNT(*), 2) AS retention_rate_pct,
  SUM(b.churned = 'True') AS churned_users,
  ROUND(100 * SUM(b.churned = 'True') / COUNT(*), 2) AS churn_rate_pct
FROM user_retention_baseline b
JOIN first_second fs USING (user_id)
GROUP BY second_txn_timing
ORDER BY FIELD(second_txn_timing,
               'Within 7 days',
               'Within 30 days',
               'After 30 days or No second txn');
