SELECT 
  COALESCE((SELECT SUM(arr) FROM fct_arr_daily WHERE date = '2026-09-30'), 0) -
  COALESCE((SELECT SUM(arr) FROM fct_arr_daily WHERE date = '2026-09-01'), 0) as net_new_arr
