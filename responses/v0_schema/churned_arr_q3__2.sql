SELECT SUM(f.arr) as arr_lost_to_churn
FROM sf_accounts a
JOIN fct_arr_daily f ON a.account_id = f.account_id
WHERE a.churn_date >= '2026-07-01' 
  AND a.churn_date <= '2026-09-30'
  AND f.date = (
    SELECT MAX(date) FROM fct_arr_daily 
    WHERE account_id = a.account_id 
    AND date <= a.churn_date
  )
