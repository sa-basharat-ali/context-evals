SELECT AVG(arr) as average_arr_per_enterprise_customer
FROM fct_arr_daily f
JOIN sf_accounts a ON f.account_id = a.account_id
WHERE f.date = '2026-09-30'
  AND a.account_status = 'Active'
  AND a.is_internal = 0
  AND a.segment = 'enterprise'
