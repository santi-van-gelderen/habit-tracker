# Habit Tracker: MVP definition

A small full-stack web app to create daily habits and track whether they are completed each day.

This document defines the scope of the first version and the initial data model. It will evolve as the project progresses; significant changes are recorded in `docs/decisions/`.

## Goals

- Build a complete, small, deployed application end to end.
- Practice a modern full-stack workflow: Next.js, TypeScript, PostgreSQL, authentication, testing, Docker and deployment.
- Keep the scope small enough to finish.

## MVP scope

A user can:

1. Create an account and sign in (email and password).
2. Create a boolean habit (name and optional description).
3. See today's habits and mark them as done or undo it.
4. Edit and archive a habit (archive instead of delete, so history is preserved).
5. Review the history of recent days.
6. See basic statistics: completion rate and current streak.

In the MVP, all habits are **daily** and of **boolean** type (done / not done).

## Out of scope for the MVP

- Habit types other than boolean (quantity, repetitions, duration).
- Weekly scheduling (habits only on selected days). **Planned as the second iteration.**
- Password recovery, social login and notifications.
- Advanced charts, dark mode and app translation.

## Planned iterations

1. **MVP:** the scope above.
2. **Scheduling:** habits that apply only to selected days of the week. Affects "today's habits" and streak calculation.
3. **Additional habit types:** quantity, repetitions and duration. Requires a schema migration.

## Data model (initial draft)

```sql
CREATE TABLE users (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email         TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE habits (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES users(id),
  name        TEXT NOT NULL,
  description TEXT,
  type        TEXT NOT NULL DEFAULT 'boolean',
  archived_at TIMESTAMPTZ,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE habit_logs (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  habit_id   UUID NOT NULL REFERENCES habits(id),
  log_date   DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (habit_id, log_date)
);
```

### Design decisions

- **Completion is represented by the existence of a row.** Marking a habit as done inserts a row in `habit_logs`; undoing it deletes the row. This keeps queries simple (counting days with a row) and the model minimal. Adding value-based habit types later will require a migration.
- **`UNIQUE (habit_id, log_date)`** prevents marking the same habit twice on the same day, enforced at the database level.
- **`type` column on `habits`.** Only `boolean` is used for now, but it avoids reshaping the table when more types are added.
- **`archived_at` instead of deletion**, so past history remains intact.
- **`log_date` is a `DATE`**, not a timestamp: what matters is which day, not the time.

### Open questions

- UUID or auto-incrementing integers for identifiers.
- Custom authentication or an authentication library (may change the `users` table).
- Whether `type` should be constrained with a `CHECK`.
- How to handle time zones when determining "today" for each user.