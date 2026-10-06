SELECT COUNT(DISTINCT ss.account_id)
FROM stripe_subscriptions ss
JOIN sf_accounts sa ON ss.account_id = sa.account_id
WHERE (ss.status = 'active' OR ss.status = 'past_due')
AND sa.is_internal = 0
