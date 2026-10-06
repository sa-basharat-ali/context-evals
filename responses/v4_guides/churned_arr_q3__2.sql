SELECT SUM(fct.arr)
FROM sf_accounts sa
JOIN fct_arr_daily fct ON sa.account_id = fct.account_id
WHERE sa.account_status = 'Churned'
  AND sa.churn_date >= '2026-07-01'
  AND sa.churn_date < '2026-10-01'
  AND fct.date = DATE(sa.churn_date, '-1 day')
