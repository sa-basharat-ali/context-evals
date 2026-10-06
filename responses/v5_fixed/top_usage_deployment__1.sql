SELECT deployment_type
FROM usage_daily
WHERE date >= '2026-09-01' AND date <= '2026-09-30'
GROUP BY deployment_type
ORDER BY AVG(active_users) DESC
LIMIT 1
