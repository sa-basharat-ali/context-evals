SELECT COUNT(*)
FROM sf_accounts
WHERE account_status = 'Active' AND is_internal = 0;
