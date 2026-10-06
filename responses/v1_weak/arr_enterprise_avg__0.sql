SELECT AVG(arr)
FROM fct_arr_daily
JOIN sf_accounts USING (account_id)
WHERE sf_accounts.segment = 'enterprise'
  AND sf_accounts.is_internal = 0
  AND fct_arr_daily.date = '2026-09-30'
  AND (sf_accounts.churn_date IS NULL OR sf_accounts.churn_date > '2026-09-30')
