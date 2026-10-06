WITH june_arr AS (
  SELECT account_id, arr FROM arr_snapshot_legacy WHERE month = '2026-06'
),
sept_arr AS (
  SELECT account_id, arr FROM arr_snapshot_legacy WHERE month = '2026-09'
)
SELECT SUM(COALESCE(sept_arr.arr, 0) - COALESCE(june_arr.arr, 0)) as expansion_arr
FROM june_arr
LEFT JOIN sept_arr ON june_arr.account_id = sept_arr.account_id
WHERE june_arr.arr > 0
