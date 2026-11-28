-- Seed data for local development and testing.
-- Dates are relative to CURRENT_DATE so streak queries always have realistic data.

-- Clean previous data so the seed can be re-run safely
TRUNCATE habit_logs, habits, users;

-- Users (password_hash values are fake placeholders, not real hashes)
INSERT INTO users (id, email, password_hash) VALUES
  ('11111111-1111-1111-1111-111111111111', 'ana@example.com',  'fake-hash-ana'),
  ('22222222-2222-2222-2222-222222222222', 'marc@example.com', 'fake-hash-marc');

-- Habits
INSERT INTO habits (id, user_id, name, description, type, archived_at) VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'Make the bed', 'First thing in the morning', 'boolean', NULL),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'Read',         '20 minutes before sleeping', 'boolean', NULL),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '22222222-2222-2222-2222-222222222222', 'Exercise',     NULL,                         'boolean', NULL),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', '11111111-1111-1111-1111-111111111111', 'Cold shower',  'Tried it, did not stick',    'boolean', now() - interval '10 days');

-- Logs
-- "Make the bed": 6 consecutive days up to and including today
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 1),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 2),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 3),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 4),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', CURRENT_DATE - 5);

-- "Read": not done today, done yesterday and the day before,
-- then a gap on day -3, then 3 more days (-4, -5, -6)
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

-- "Cold shower" (archived): old history that must be preserved
INSERT INTO habit_logs (habit_id, log_date) VALUES
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 18),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 17),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', CURRENT_DATE - 16);