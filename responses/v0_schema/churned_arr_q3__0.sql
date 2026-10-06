SELECT SUM(arr) as arr_lost_to_churn
FROM (
  SELECT a.account_id, f.arr,
         ROW_NUMBER() OVER (PARTITION BY a.account_id ORDER BY f.date DESC) as rn
  FROM sf_accounts a
  INNER JOIN fct_arr_daily f ON a.account_id = f.account_id AND f.date <= a.churn_date
  WHERE a.churn_date >= '2026-07-01' AND a.churn_date < '2026-10-01'
)
WHERE rn = 1
