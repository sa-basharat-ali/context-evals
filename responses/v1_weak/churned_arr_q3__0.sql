SELECT SUM(f.arr) as arr_lost_to_churn
FROM sf_accounts s
JOIN fct_arr_daily f ON s.account_id = f.account_id
WHERE s.churn_date >= '2026-07-01' 
  AND s.churn_date <= '2026-09-30'
  AND f.date = (
    SELECT MAX(date) 
    FROM fct_arr_daily 
    WHERE account_id = s.account_id 
    AND date <= s.churn_date
  )
