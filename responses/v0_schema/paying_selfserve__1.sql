SELECT COUNT(DISTINCT ss.account_id)
FROM stripe_subscriptions ss
JOIN sf_accounts sa ON ss.account_id = sa.account_id
WHERE ss.status = 'active' 
  AND ss.mrr > 0 
  AND sa.account_status = 'active'
  AND sa.is_internal = 0;
