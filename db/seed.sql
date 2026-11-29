-- Seed data for local development and testing.
-- Dates are relative to CURRENT_DATE so streak and completion queries always
-- have realistic data. Re-run this file each day you work with the queries.
-- Rule kept in every case: a habit never has logs before its created_at.

-- Clean previous data so the seed can be re-run safely
TRUNCATE habit_logs, habits, users;

-- Users (password_hash values are fake placeholders, not real hashes)
INSERT INTO users (id, email, password_hash, created_at) VALUES
  ('11111111-1111-1111-1111-111111111111', 'ana@example.com',  'fake-hash-ana',  now() - interval '60 days'),
  ('22222222-2222-2222-2222-222222222222', 'marc@example.com', 'fake-hash-marc', now() - interval '60 days');

-- Habits (created_at set explicitly so the data is consistent with the logs)
INSERT INTO habits (id, user_id, name, description, type, archived_at, created_at) VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Make the bed', 'First thing in the morning',  'boolean', NULL,                       now() - interval '30 days'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'Read',         '20 minutes before sleeping', 'boolean', NULL,                       now() - interval '30 days'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222222', 'Exercise',     NULL,                         'boolean', NULL,                       now() - interval '30 days'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', '11111111-1111-1111-1111-111111111111', 'Cold shower',  'Tried it, did not stick',    'boolean', now() - interval '10 days', now() - interval '30 days'),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', '11111111-1111-1111-1111-111111111111', 'Meditate',     'Recent habit, created 3 days ago', 'boolean', NULL,                 now() - interval '3 days');

-- Logs
-- "Make the bed": 6 consecutive days up to and including today (live streak)
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 1),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 2),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 3),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 4),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 5);

-- "Read": not done today, done yesterday and the day before,
-- gap on day -3, then 3 more days (-4, -5, -6)
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', CURRENT_DATE - 1),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', CURRENT_DATE - 2),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', CURRENT_DATE - 4),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', CURRENT_DATE - 5),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', CURRENT_DATE - 6);

-- "Exercise" (other user): every other day, so no streak longer than 1
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', CURRENT_DATE),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', CURRENT_DATE - 2),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', CURRENT_DATE - 4),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', CURRENT_DATE - 6);

-- "Cold shower" (archived 10 days ago): old history that must be preserved
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 18),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 17),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 16);

-- "Meditate": created 3 days ago, done on its first 3 days, not yet today.
-- Edge case for the completion rate: only 4 days of existence, not 7.
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', CURRENT_DATE - 3),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', CURRENT_DATE - 2),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', CURRENT_DATE - 1);