SELECT deployment_type
FROM usage_daily
WHERE date >= '2026-09-01' AND date <= '2026-09-30'
GROUP BY deployment_type
ORDER BY SUM(active_users) * 1.0 / COUNT(DISTINCT account_id) DESC
LIMIT 1
