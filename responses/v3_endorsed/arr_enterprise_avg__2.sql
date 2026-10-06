SELECT AVG(fad.arr)
FROM fct_arr_daily fad
JOIN sf_accounts sa ON fad.account_id = sa.account_id
WHERE fad.date = '2026-09-30'
  AND sa.segment = 'enterprise'
  AND sa.account_status = 'Active'
  AND sa.is_internal = 0
