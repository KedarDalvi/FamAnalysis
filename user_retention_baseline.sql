USE Fam_Analysis;

DROP TABLE IF EXISTS user_retention_baseline;

CREATE TABLE user_retention_baseline AS
WITH tx AS (
  SELECT
    t.user_id,
    t.txn_id,
    t.type_of_transaction,
    t.date_of_transaction,
    t.status,
    t.amount,
    TIMESTAMPDIFF(MONTH, u.activation_date, t.date_of_transaction) AS m_offset
  FROM user_details u
  LEFT JOIN Transactions t   -- 👈 use the actual table name you see in SHOW TABLES
    ON u.user_id = t.user_id
)
SELECT
  u.user_id,
  u.activation_date,
  DATE_FORMAT(u.activation_date, '%Y-%m') AS activation_month,

  -- Attempts by month
  SUM(CASE WHEN tx.m_offset = 0 THEN 1 ELSE 0 END) AS total_txns_attempts_m1,
  SUM(CASE WHEN tx.m_offset = 1 THEN 1 ELSE 0 END) AS total_txns_attempts_m2,
  SUM(CASE WHEN tx.m_offset = 2 THEN 1 ELSE 0 END) AS total_txns_attempts_m3,

  -- Success by month
  SUM(CASE WHEN tx.m_offset = 0 AND tx.status='Completed' THEN 1 ELSE 0 END) AS total_txns_success_m1,
  SUM(CASE WHEN tx.m_offset = 1 AND tx.status='Completed' THEN 1 ELSE 0 END) AS total_txns_success_m2,
  SUM(CASE WHEN tx.m_offset = 2 AND tx.status='Completed' THEN 1 ELSE 0 END) AS total_txns_success_m3,

  -- Failed by month
  SUM(CASE WHEN tx.m_offset = 0 AND tx.status='Failed' THEN 1 ELSE 0 END) AS total_txns_failed_m1,
  SUM(CASE WHEN tx.m_offset = 1 AND tx.status='Failed' THEN 1 ELSE 0 END) AS total_txns_failed_m2,
  SUM(CASE WHEN tx.m_offset = 2 AND tx.status='Failed' THEN 1 ELSE 0 END) AS total_txns_failed_m3,

  -- Lifetime totals
  SUM(CASE WHEN tx.status='Completed' THEN 1 ELSE 0 END) AS total_txns_success,
  SUM(CASE WHEN tx.status='Failed' THEN 1 ELSE 0 END) AS total_txns_failed,

  -- Flags
  CASE WHEN SUM(CASE WHEN tx.status='Completed' THEN 1 ELSE 0 END) = 0 THEN 'True' ELSE 'False' END AS never_active,
  CASE
    WHEN SUM(CASE WHEN tx.status='Completed' THEN 1 ELSE 0 END) > 0
     AND SUM(CASE WHEN tx.m_offset=0 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0
     AND SUM(CASE WHEN tx.m_offset=1 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0
     AND SUM(CASE WHEN tx.m_offset=2 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0
    THEN 'True' ELSE 'False'
  END AS retained,
  CASE
    WHEN SUM(CASE WHEN tx.status='Completed' THEN 1 ELSE 0 END) > 0
     AND (
       SUM(CASE WHEN tx.m_offset=0 AND tx.status='Completed' THEN 1 ELSE 0 END) = 0 OR
       SUM(CASE WHEN tx.m_offset=1 AND tx.status='Completed' THEN 1 ELSE 0 END) = 0 OR
       SUM(CASE WHEN tx.m_offset=2 AND tx.status='Completed' THEN 1 ELSE 0 END) = 0
     )
    THEN 'True' ELSE 'False'
  END AS churned,

  -- Segment
  CASE
    WHEN SUM(CASE WHEN tx.status='Completed' THEN 1 ELSE 0 END) = 0 THEN 'Never Active'
    WHEN (  (SUM(CASE WHEN tx.m_offset=0 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0)
         + (SUM(CASE WHEN tx.m_offset=1 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0)
         + (SUM(CASE WHEN tx.m_offset=2 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0) ) = 3
      THEN 'Retained'
    WHEN (  (SUM(CASE WHEN tx.m_offset=0 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0)
         + (SUM(CASE WHEN tx.m_offset=1 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0)
         + (SUM(CASE WHEN tx.m_offset=2 AND tx.status='Completed' THEN 1 ELSE 0 END) > 0) ) = 2
      THEN 'Missed One Month'
    ELSE 'Only Active One Month'
  END AS user_segment
FROM user_details u
LEFT JOIN tx ON u.user_id = tx.user_id
GROUP BY u.user_id, u.activation_date, activation_month
ORDER BY u.user_id;
