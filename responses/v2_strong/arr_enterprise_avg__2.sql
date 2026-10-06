SELECT AVG(arr)
FROM fct_arr_daily
JOIN sf_accounts ON fct_arr_daily.account_id = sf_accounts.account_id
WHERE fct_arr_daily.date = '2026-09-30'
  AND sf_accounts.account_status = 'Active'
  AND sf_accounts.segment = 'enterprise';
