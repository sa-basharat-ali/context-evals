SELECT 
  CAST(SUM(CASE WHEN stage = 'Won' THEN 1 ELSE 0 END) AS REAL) / 
  COUNT(*) as win_rate
FROM opportunities
WHERE close_date BETWEEN '2026-07-01' AND '2026-09-30';
