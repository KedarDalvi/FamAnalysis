WITH tx AS (
  SELECT 
    t.user_id,
    t.type_of_transaction,
    t.status,
    TIMESTAMPDIFF(MONTH, u.activation_date, t.date_of_transaction) AS m_offset
  FROM Transactions t
  JOIN user_details u USING (user_id)
)
, m1_flags AS (
  SELECT
    user_id,
    MAX(type_of_transaction='Debit to merchant account' AND status='Completed' AND m_offset=0) AS used_merchant_m1,
    MAX(type_of_transaction='Card transaction' AND status='Completed' AND m_offset=0) AS used_card_m1
  FROM tx
  GROUP BY user_id
)
SELECT
  m1_flags.used_merchant_m1,
  m1_flags.used_card_m1,
  b.retained,
  COUNT(*) AS users
FROM user_retention_baseline b
JOIN m1_flags ON b.user_id = m1_flags.user_id
GROUP BY m1_flags.used_merchant_m1, m1_flags.used_card_m1, b.retained
ORDER BY m1_flags.used_merchant_m1 DESC, m1_flags.used_card_m1 DESC, b.retained DESC;
