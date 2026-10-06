SELECT SUM(CASE WHEN date = '2026-09-30' THEN arr ELSE 0 END) - SUM(CASE WHEN date = '2026-08-31' THEN arr ELSE 0 END) as net_new_arr FROM fct_arr_daily WHERE date IN ('2026-09-30', '2026-08-31')
