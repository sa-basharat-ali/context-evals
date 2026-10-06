SELECT AVG(f.arr)
FROM fct_arr_daily f
JOIN sf_accounts a ON f.account_id = a.account_id
WHERE a.segment = 'Enterprise' AND f.date = '2026-09-30'
