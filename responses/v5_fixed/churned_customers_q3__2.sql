SELECT COUNT(*)
FROM sf_accounts
WHERE account_status = 'Churned'
  AND churn_date >= '2026-07-01'
  AND churn_date < '2026-10-01'
  AND is_internal = 0
