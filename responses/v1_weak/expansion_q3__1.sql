SELECT SUM(annual_value)
FROM contracts
WHERE contract_type = 'expansion'
  AND start_date >= '2026-07-01'
  AND start_date <= '2026-09-30'
