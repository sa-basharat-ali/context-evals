SELECT COUNT(DISTINCT account_id) FROM stripe_subscriptions WHERE status = 'active' AND mrr > 0;
