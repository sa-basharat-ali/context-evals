SELECT SUM(fd.arr)
FROM sf_accounts sa
JOIN fct_arr_daily fd ON sa.account_id = fd.account_id
WHERE sa.account_status = 'Churned'
  AND sa.churn_date >= '2026-07-01'
  AND sa.churn_date <= '2026-09-30'
  AND sa.is_internal = 0
  AND fd.date = DATE(sa.churn_date, '-1 day')
