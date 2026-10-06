SELECT deployment_type FROM usage_daily WHERE date LIKE '2026-09-%' GROUP BY deployment_type ORDER BY SUM(traces) / COUNT(DISTINCT account_id) DESC LIMIT 1;
