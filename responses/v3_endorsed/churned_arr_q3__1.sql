SELECT SUM(fct.arr)
FROM fct_arr_daily fct
INNER JOIN (
  SELECT account_id, MAX(date) as last_date
  FROM fct_arr_daily
  WHERE account_id IN (
    SELECT account_id
    FROM sf_accounts
    WHERE account_status = 'Churned'
      AND churn_date >= '2026-07-01'
      AND churn_date <= '2026-09-30'
      AND is_internal = 0
  )
  GROUP BY account_id
) churned 
  ON fct.account_id = churned.account_id 
  AND fct.date = churned.last_date
