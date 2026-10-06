SELECT SUM(arr)
FROM (
  SELECT (SELECT arr FROM fct_arr_daily 
          WHERE account_id = a.account_id 
          AND date <= a.churn_date 
          ORDER BY date DESC LIMIT 1) as arr
  FROM sf_accounts a
  WHERE a.churn_date >= '2026-07-01' 
    AND a.churn_date <= '2026-09-30'
) t
WHERE t.arr IS NOT NULL
