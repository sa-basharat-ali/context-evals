SELECT 
  (SELECT COALESCE(SUM(arr), 0) FROM fct_arr_daily WHERE date = '2026-09-30') -
  (SELECT COALESCE(SUM(arr), 0) FROM fct_arr_daily WHERE date = '2026-08-31') as net_new_arr;
