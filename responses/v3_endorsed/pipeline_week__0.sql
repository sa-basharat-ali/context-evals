SELECT SUM(o.amount) FROM opportunities o JOIN sf_accounts a ON o.account_id = a.account_id WHERE o.created_date >= '2026-09-21' AND o.created_date < '2026-09-28' AND a.is_internal = 0;
