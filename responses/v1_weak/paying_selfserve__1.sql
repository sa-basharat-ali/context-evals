SELECT COUNT(DISTINCT ss.account_id)
FROM stripe_subscriptions ss
JOIN sf_accounts sa ON ss.account_id = sa.account_id
WHERE ss.status = 'active'
AND sa.is_internal = 0
AND (sa.churn_date IS NULL OR sa.churn_date > '2026-09-30')
