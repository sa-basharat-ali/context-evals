SELECT COALESCE(SUM(CASE WHEN date = '2026-09-30' THEN arr ELSE -arr END), 0) AS net_new_arr FROM fct_arr_daily WHERE date IN ('2026-09-01', '2026-09-30')
