SELECT SUM(f.arr) 
FROM sf_accounts a
JOIN fct_arr_daily f ON a.account_id = f.account_id
WHERE a.churn_date >= '2026-07-01' 
  AND a.churn_date <= '2026-09-30'
  AND f.date = DATE(a.churn_date, '-1 day')
