SELECT 
  CAST(SUM(CASE WHEN stage = 'closed_won' THEN 1 ELSE 0 END) AS FLOAT) / 
  SUM(CASE WHEN stage IN ('closed_won', 'closed_lost') THEN 1 ELSE 0 END)
FROM opportunities
WHERE close_date >= '2026-07-01' 
  AND close_date < '2026-10-01'
