SELECT SUM(fad.arr)
FROM sf_accounts sa
JOIN fct_arr_daily fad ON sa.account_id = fad.account_id
WHERE sa.account_status = 'Churned'
  AND sa.churn_date >= '2026-07-01'
  AND sa.churn_date <= '2026-09-30'
  AND fad.date = date(sa.churn_date, '-1 day')
