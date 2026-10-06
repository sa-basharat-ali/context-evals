SELECT 
  (SELECT SUM(arr) FROM fct_arr_daily WHERE date = '2026-09-30') -
  (SELECT SUM(arr) FROM fct_arr_daily WHERE date = '2026-09-01') AS net_new_arr_september
