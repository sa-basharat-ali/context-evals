WITH q3_start AS (
  SELECT account_id, arr AS arr_start
  FROM fct_arr_daily
  WHERE date = '2026-07-01'
),
q3_end AS (
  SELECT account_id, arr AS arr_end
  FROM fct_arr_daily
  WHERE date = '2026-09-30'
)
SELECT SUM(CASE WHEN (q3_end.arr_end - q3_start.arr_start) > 0 
              THEN (q3_end.arr_end - q3_start.arr_start) 
              ELSE 0 END) as expansion_arr
FROM q3_start
JOIN q3_end ON q3_start.account_id = q3_end.account_id
