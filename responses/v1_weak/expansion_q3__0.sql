SELECT SUM(amount)
FROM opportunities
WHERE close_date >= '2026-07-01'
AND close_date <= '2026-09-30'
AND stage = 'Closed Won'
AND source = 'Expansion'
