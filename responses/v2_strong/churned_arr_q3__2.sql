SELECT SUM(arr)
FROM fct_arr_daily
WHERE account_id IN (
  SELECT account_id 
  FROM sf_accounts 
  WHERE account_status = 'Churned' 
    AND churn_date BETWEEN '2026-07-01' AND '2026-09-30'
)
AND date = (
  SELECT MAX(date)
  FROM fct_arr_daily f2
  WHERE f2.account_id = fct_arr_daily.account_id
)
