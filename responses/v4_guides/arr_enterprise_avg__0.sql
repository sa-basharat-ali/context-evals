SELECT AVG(fct.arr)
FROM fct_arr_daily fct
JOIN sf_accounts acc ON fct.account_id = acc.account_id
WHERE fct.date = '2026-09-30'
  AND acc.account_status = 'Active'
  AND acc.segment = 'enterprise'
  AND acc.is_internal = 0;
