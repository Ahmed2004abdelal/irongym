-- مرجع للفهم فقط. البرنامج بيعمل الجداول لوحده من lib/core/database/database.dart
-- التواريخ متخزنة كـ Unix time بالثواني (الافتراضي في Drift).

PRAGMA foreign_keys = ON;

CREATE TABLE members (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  card_uid    TEXT    NOT NULL UNIQUE,
  name        TEXT    NOT NULL,
  age         INTEGER NOT NULL,
  phone       TEXT    NOT NULL,
  created_at  INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER))
);

CREATE TABLE subscriptions (
  id                  INTEGER PRIMARY KEY AUTOINCREMENT,
  member_id           INTEGER NOT NULL REFERENCES members (id),
  paid_piasters       INTEGER NOT NULL,
  total_sessions      INTEGER NOT NULL,
  remaining_sessions  INTEGER NOT NULL,
  start_date          INTEGER NOT NULL,
  end_date            INTEGER NOT NULL,
  created_at          INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER)),
  CHECK (remaining_sessions >= 0),
  CHECK (remaining_sessions <= total_sessions)
);

CREATE TABLE attendance (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  member_id        INTEGER NOT NULL REFERENCES members (id),
  subscription_id  INTEGER NOT NULL REFERENCES subscriptions (id),
  attended_at      INTEGER NOT NULL
);

CREATE TABLE single_sessions (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  paid_piasters  INTEGER NOT NULL,
  created_at     INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER))
);

CREATE TABLE prices (
  item      TEXT    NOT NULL PRIMARY KEY,
  piasters  INTEGER NOT NULL
);

CREATE INDEX attendance_member ON attendance (member_id, attended_at);
CREATE INDEX attendance_time ON attendance (attended_at);
CREATE INDEX subscriptions_member ON subscriptions (member_id);

CREATE TABLE attendance_totals (
  day     INTEGER NOT NULL PRIMARY KEY,
  visits  INTEGER NOT NULL
);
