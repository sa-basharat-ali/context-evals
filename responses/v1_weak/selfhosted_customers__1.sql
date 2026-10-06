SELECT COUNT(DISTINCT u.account_id)
FROM usage_daily u
WHERE u.deployment_type = 'self-hosted'
AND u.account_id IN (
  SELECT a.account_id
  FROM sf_accounts a
  WHERE a.churn_date IS NULL
)
