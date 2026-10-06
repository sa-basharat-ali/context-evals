SELECT CAST(SUM(CASE WHEN stage LIKE '%Won%' THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) FROM opportunities WHERE close_date >= '2026-07-01' AND close_date < '2026-10-01' AND close_date IS NOT NULL;
