SELECT SUM(amount)
FROM opportunities
WHERE created_date >= '2026-09-21' AND created_date < '2026-09-28'
AND stage NOT IN ('closed_won', 'closed_lost')
