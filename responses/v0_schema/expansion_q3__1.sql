WITH existing_customers AS (
  SELECT account_id FROM sf_accounts WHERE created_date < '2026-07-01'
),
q3_start AS (
  SELECT account_id, arr FROM fct_arr_daily WHERE date = '2026-07-01'
),
q3_end AS (
  SELECT account_id, arr FROM fct_arr_daily WHERE date = '2026-09-30'
)
SELECT SUM(CASE WHEN q3_end.arr - COALESCE(q3_start.arr, 0) > 0 
                THEN q3_end.arr - COALESCE(q3_start.arr, 0) 
                ELSE 0 END)
FROM q3_end
LEFT JOIN q3_start ON q3_end.account_id = q3_start.account_id
WHERE q3_end.account_id IN (SELECT account_id FROM existing_customers)
