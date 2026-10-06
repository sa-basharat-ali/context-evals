SELECT COUNT(*) as active_customers
FROM sf_accounts
WHERE churn_date IS NULL AND is_internal = 0;
