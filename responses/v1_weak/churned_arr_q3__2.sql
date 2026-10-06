SELECT SUM(fad.arr)
FROM sf_accounts sa
JOIN fct_arr_daily fad ON sa.account_id = fad.account_id
WHERE sa.churn_date IS NOT NULL
AND sa.churn_date BETWEEN '2026-07-01' AND '2026-09-30'
AND fad.date = (
  SELECT MAX(date)
  FROM fct_arr_daily
  WHERE account_id = sa.account_id
  AND date <= sa.churn_date
)
