SELECT COUNT(DISTINCT a.account_id)
FROM sf_accounts a
INNER JOIN usage_daily u ON a.account_id = u.account_id
WHERE a.account_status = 'Active'
  AND a.is_internal = 0
  AND u.deployment_type = 'self_hosted';
