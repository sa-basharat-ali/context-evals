SELECT AVG(arr) FROM fct_arr_daily f JOIN sf_accounts s ON f.account_id = s.account_id WHERE f.date = '2026-09-30' AND s.account_status = 'Active' AND s.segment = 'enterprise' AND s.is_internal = 0
