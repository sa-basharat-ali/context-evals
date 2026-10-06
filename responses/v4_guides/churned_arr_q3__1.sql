SELECT SUM(fct.arr)
FROM sf_accounts a
JOIN fct_arr_daily fct ON a.account_id = fct.account_id
WHERE a.churn_date >= '2026-07-01' 
  AND a.churn_date <= '2026-09-30'
  AND fct.date = DATE(a.churn_date, '-1 day')
