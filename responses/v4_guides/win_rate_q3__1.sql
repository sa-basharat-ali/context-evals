SELECT CAST(SUM(CASE WHEN stage = 'closed_won' THEN 1 ELSE 0 END) AS REAL) / COUNT(*)
FROM opportunities
WHERE stage IN ('closed_won', 'closed_lost')
  AND close_date >= '2026-07-01'
  AND close_date <= '2026-09-30'
