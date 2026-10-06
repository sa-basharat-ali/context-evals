SELECT COUNT(DISTINCT ss.account_id)
FROM stripe_subscriptions ss
INNER JOIN sf_accounts a ON ss.account_id = a.account_id
WHERE ss.status = 'active'
  AND a.is_internal = 0
  AND a.churn_date IS NULL
