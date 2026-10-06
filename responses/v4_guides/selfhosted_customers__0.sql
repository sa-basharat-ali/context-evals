SELECT COUNT(DISTINCT u.account_id)
FROM usage_daily u
JOIN sf_accounts a ON u.account_id = a.account_id
WHERE a.account_status = 'Active' 
  AND a.is_internal = 0
  AND u.deployment_type = 'self_hosted'
