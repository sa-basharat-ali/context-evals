SELECT COUNT(*) FROM sf_accounts WHERE account_status = 'Churned' AND is_internal = 0 AND churn_date >= '2026-07-01' AND churn_date <= '2026-09-30'
