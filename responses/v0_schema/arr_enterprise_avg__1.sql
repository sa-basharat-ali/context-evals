SELECT AVG(arr)
FROM fct_arr_daily
WHERE date = '2026-09-30'
  AND account_id IN (
    SELECT account_id
    FROM sf_accounts
    WHERE segment = 'Enterprise'
      AND account_status = 'Active'
  )
