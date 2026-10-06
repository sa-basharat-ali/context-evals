SELECT COALESCE(SUM(c.annual_value), 0)
FROM contracts c
WHERE c.start_date >= '2026-07-01' 
  AND c.start_date <= '2026-09-30'
  AND c.account_id IN (
    SELECT account_id FROM sf_accounts 
    WHERE created_date < '2026-07-01'
  )
