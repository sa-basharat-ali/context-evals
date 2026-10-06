SELECT deployment_type
FROM usage_daily
WHERE date >= '2026-09-01' AND date < '2026-10-01'
GROUP BY deployment_type
ORDER BY SUM(traces) DESC
LIMIT 1
