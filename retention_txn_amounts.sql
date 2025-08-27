USE Fam_Analysis;

WITH per_user AS (
  SELECT
    t.user_id,
    SUM(CASE WHEN t.status = 'Completed' THEN t.amount ELSE 0 END)  AS gmv_completed,
    SUM(CASE WHEN t.status = 'Completed' THEN 1 ELSE 0 END)         AS completed_txn_cnt
  FROM Transactions t
  GROUP BY t.user_id
)
SELECT
  b.retained,                         -- 'True' / 'False'
  COUNT(*)                           AS users,                       -- user count (not txns)

  -- Average ticket size across the group = total GMV / total completed txns
  ROUND(
    SUM(p.gmv_completed) / NULLIF(SUM(p.completed_txn_cnt), 0),
    2
  ) AS avg_txn_amount,

  -- Average GMV per user across the group
  ROUND(AVG(p.gmv_completed), 2) AS avg_gmv_per_user

FROM user_retention_baseline b
LEFT JOIN per_user p ON p.user_id = b.user_id
GROUP BY b.retained
ORDER BY b.retained DESC;
