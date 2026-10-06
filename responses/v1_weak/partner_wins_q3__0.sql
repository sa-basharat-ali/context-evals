SELECT COUNT(*) FROM opportunities 
WHERE source = 'partners' 
AND stage = 'Closed Won'
AND close_date >= '2026-07-01' 
AND close_date <= '2026-09-30'
