SELECT AVG(arr)
FROM fct_arr_daily f
JOIN sf_accounts a ON f.account_id = a.account_id
WHERE f.date = '2026-09-30'
  AND a.account_status = 'Active'
  AND a.segment = 'enterprise'
  AND a.is_internal = 0
