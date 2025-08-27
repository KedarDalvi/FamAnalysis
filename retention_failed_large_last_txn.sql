USE Fam_Analysis;

WITH tx_ranked AS (
  SELECT
    t.*,
    ROW_NUMBER() OVER (
      PARTITION BY t.user_id
      ORDER BY t.date_of_transaction DESC, t.txn_id DESC
    ) AS rn_last
  FROM Transactions t
),
amt_quartiles AS (
  SELECT
    user_id,
    txn_id,
    amount,
    NTILE(4) OVER (ORDER BY amount) AS amt_quartile
  FROM Transactions
  -- include both Completed and Failed to set a global "large amount" yardstick
),
last_tx AS (
  SELECT
    r.user_id,
    r.txn_id,
    r.status AS last_status,
    q.amt_quartile
  FROM tx_ranked r
  LEFT JOIN amt_quartiles q
    ON q.user_id = r.user_id AND q.txn_id = r.txn_id
  WHERE r.rn_last = 1
)
SELECT
  CASE
    WHEN last_status = 'Failed' AND amt_quartile = 4 THEN 'Failed large last txn'
    ELSE 'Other'
  END AS last_txn_outcome,
  COUNT(*) AS users,
  SUM(b.retained = 'True') AS retained_users,
  ROUND(100 * SUM(b.retained = 'True')/COUNT(*), 2) AS retention_rate_pct,
  SUM(b.churned = 'True') AS churned_users,
  ROUND(100 * SUM(b.churned = 'True')/COUNT(*), 2) AS churn_rate_pct,
  SUM(b.never_active = 'True') AS never_active_users,
  ROUND(100 * SUM(b.never_active = 'True')/COUNT(*), 2) AS never_active_pct
FROM user_retention_baseline b
JOIN last_tx l USING (user_id)
GROUP BY last_txn_outcome
ORDER BY last_txn_outcome DESC;
