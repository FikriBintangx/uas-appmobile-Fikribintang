-- Run once after schema_chat_features.sql. Additive; no existing rows removed.
USE kampus_notif;
ALTER TABLE conversation_members ADD COLUMN is_group_admin BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE conversations ADD COLUMN disbanded_at DATETIME NULL;
-- created_by remains the immutable group owner; existing groups need no backfill.
