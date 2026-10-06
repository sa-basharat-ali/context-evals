SELECT COUNT(DISTINCT s.account_id)
FROM stripe_subscriptions s
JOIN sf_accounts a ON s.account_id = a.account_id
WHERE s.status IN ('active', 'past_due')
AND a.is_internal = 0
