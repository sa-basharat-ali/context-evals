SELECT 
  SUM(CASE WHEN date = '2026-09-30' THEN arr WHEN date = '2026-09-01' THEN -arr END)
FROM fct_arr_daily
WHERE date IN ('2026-09-01', '2026-09-30')
