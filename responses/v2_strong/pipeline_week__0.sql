SELECT SUM(o.amount) FROM opportunities o
INNER JOIN sf_accounts a ON o.account_id = a.account_id
WHERE o.qualified_date >= '2026-09-21' AND o.qualified_date <= '2026-09-27'
AND a.is_internal = 0
