SELECT COUNT(DISTINCT a.account_id)
FROM sf_accounts a
INNER JOIN usage_daily u ON a.account_id = u.account_id
WHERE u.deployment_type = 'self-hosted'
  AND a.account_status = 'active'
  AND (a.churn_date IS NULL OR a.churn_date > '2026-09-30')
