SELECT SUM(amount) FROM opportunities WHERE date(qualified_date, 'weekday 1') = date('2026-09-21', 'weekday 1')
