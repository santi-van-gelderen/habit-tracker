-- Reference queries for the Habit Tracker MVP.
--
-- Run db/seed.sql first: dates in the seed are relative to CURRENT_DATE,
-- so re-run it each day you work with these queries.
--
-- The user id used below belongs to the seed user "Ana". In the app it will
-- be a query parameter, never text concatenated into the SQL.
--
-- Note: CURRENT_DATE uses the database server's time zone, not the user's.
-- Handling the user's time zone is an open decision (see docs/mvp.md).


-- 1. Today's habits
-- Active (non-archived) habits of a user, and whether each one has been
-- completed today. A habit with no log for today still appears (LEFT JOIN),
-- and the date condition sits in the ON clause so such habits are not
-- filtered out. UNIQUE (habit_id, log_date) guarantees at most one log per
-- habit and day, so the join never duplicates habits.

SELECT
  h.id,
  h.name,
  hl.id IS NOT NULL AS done_today
FROM habits h
LEFT JOIN habit_logs hl
  ON h.id = hl.habit_id
  AND hl.log_date = CURRENT_DATE
WHERE h.user_id = '11111111-1111-1111-1111-111111111111'
  AND h.archived_at IS NULL
ORDER BY h.created_at, h.name;


-- 2. Completion rate over the last 7 days
-- Window: today and the 6 previous days (7 days, both ends included).
-- If a habit is less than 7 days old, the denominator is the number of days
-- it has existed (today counts as one), so new habits are not penalised.
-- COUNT(hl.habit_id) counts real logs only: COUNT(*) would count the empty
-- row that the LEFT JOIN produces for habits without logs.
-- Assumes no habit has logs dated before its creation.

SELECT
  h.name,
  COUNT(hl.habit_id) AS days_done,
  LEAST(7, CURRENT_DATE - DATE(h.created_at) + 1) AS days_total,
  ROUND(
    100.00 * COUNT(hl.habit_id)
    / LEAST(7, CURRENT_DATE - DATE(h.created_at) + 1),
    2
  ) AS completion_pct
FROM habits h
LEFT JOIN habit_logs hl
  ON h.id = hl.habit_id
  AND hl.log_date >= CURRENT_DATE - 6
WHERE h.archived_at IS NULL
  AND h.user_id = '11111111-1111-1111-1111-111111111111'
GROUP BY h.id
ORDER BY h.created_at, h.name;


-- 3. Current streak
-- Consecutive days completed, for each active habit of a user.
-- Rule: a streak stays alive if the habit was completed today or yesterday,
-- because the user still has the rest of today to complete it. Otherwise
-- the current streak is 0.
--
-- Technique (consecutive groups):
--   1. Number each habit's logs from the most recent one (ROW_NUMBER, DESC).
--   2. log_date + row_number - 1 is constant for consecutive days, and
--      changes after a gap. That value identifies each run of days. For the
--      most recent run it equals the run's last date.
--   3. Count the days of each run, keep the most recent run per habit
--      (DISTINCT ON), and apply the "today or yesterday" rule.
-- Habits with no logs get streak 0 (COUNT over a NULL date counts nothing).
-- Window functions are computed after GROUP BY, which is why the numbering
-- and the grouping live in separate CTE stages.

WITH dates AS (
  SELECT
    h.id,
    h.name,
    hl.log_date
      + (ROW_NUMBER() OVER (PARTITION BY h.id ORDER BY hl.log_date DESC))::int
      - 1 AS run_key
  FROM habits h
  LEFT JOIN habit_logs hl
    ON h.id = hl.habit_id
  WHERE h.user_id = '11111111-1111-1111-1111-111111111111'
    AND h.archived_at IS NULL
),
runs AS (
  SELECT
    id,
    name,
    run_key,
    COUNT(run_key) AS run_length
  FROM dates
  GROUP BY id, name, run_key
),
streaks AS (
  SELECT DISTINCT ON (id)
    id,
    name,
    CASE
      WHEN run_key >= CURRENT_DATE - 1 THEN run_length
      ELSE 0
    END AS streak
  FROM runs
  ORDER BY id, run_key DESC
)
SELECT
  name,
  streak
FROM streaks
ORDER BY name;