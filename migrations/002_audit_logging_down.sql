-- Migration 002: Audit Logging
-- Direction: DOWN

BEGIN;

DROP TRIGGER IF EXISTS trg_task_audit ON tasks;
DROP FUNCTION IF EXISTS log_task_changes();
DROP TABLE IF EXISTS audit_logs;

COMMIT;