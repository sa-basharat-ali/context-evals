SELECT COUNT(DISTINCT sa.account_id)
FROM sf_accounts sa
JOIN usage_daily ud ON sa.account_id = ud.account_id
WHERE sa.account_status = 'Active'
  AND sa.is_internal = 0
  AND ud.deployment_type = 'self_hosted'
