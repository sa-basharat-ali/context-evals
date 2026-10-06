SELECT SUM(fct_arr_daily.arr)
FROM sf_accounts
JOIN fct_arr_daily ON sf_accounts.account_id = fct_arr_daily.account_id
WHERE sf_accounts.account_status = 'Churned'
  AND sf_accounts.churn_date >= '2026-07-01'
  AND sf_accounts.churn_date <= '2026-09-30'
  AND fct_arr_daily.date = DATE(sf_accounts.churn_date, '-1 day')
