SELECT COUNT(DISTINCT ud.account_id)
FROM usage_daily ud
JOIN sf_accounts sa ON ud.account_id = sa.account_id
WHERE ud.deployment_type = 'self-hosted'
AND sa.account_status = 'active'
