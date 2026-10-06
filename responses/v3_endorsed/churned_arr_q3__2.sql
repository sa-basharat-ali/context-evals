SELECT SUM(f.arr)
FROM sf_accounts a
JOIN fct_arr_daily f ON a.account_id = f.account_id
WHERE a.account_status = 'Churned'
  AND a.is_internal = 0
  AND a.churn_date BETWEEN '2026-07-01' AND '2026-09-30'
  AND f.date = DATE(a.churn_date, '-1 day')
