WITH first_tx AS (
  SELECT 
    t.user_id,
    MIN(t.date_of_transaction) AS first_txn_dt
  FROM Transactions t
  WHERE t.status = 'Completed'
  GROUP BY t.user_id
),
typed AS (
  SELECT 
    t.user_id,
    t.type_of_transaction
  FROM Transactions t
  JOIN first_tx f
    ON t.user_id = f.user_id
   AND t.date_of_transaction = f.first_txn_dt
   AND t.status = 'Completed'
)
SELECT
  typed.type_of_transaction AS first_txn_type,
  b.retained,
  COUNT(*) AS users
FROM user_retention_baseline b
JOIN typed ON b.user_id = typed.user_id
GROUP BY typed.type_of_transaction, b.retained
ORDER BY typed.type_of_transaction, b.retained;
