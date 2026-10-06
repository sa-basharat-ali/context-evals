SELECT COUNT(DISTINCT u.account_id)
FROM usage_daily u
JOIN sf_accounts a ON u.account_id = a.account_id
WHERE u.deployment_type = 'self-hosted'
AND a.account_status = 'active'
AND a.is_internal = 0
