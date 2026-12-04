-- Migration 002: Audit Logging
-- Direction: UP

BEGIN;

CREATE TABLE audit_logs (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_id BIGINT NOT NULL,
    task_id BIGINT,
    operation_type VARCHAR(10) NOT NULL
        CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE')),
    old_data JSONB,
    new_data JSONB,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

CREATE INDEX idx_audit_logs_tenant_date
ON audit_logs(tenant_id, changed_at DESC);

CREATE OR REPLACE FUNCTION log_task_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs
            (tenant_id, task_id, operation_type, new_data)
        VALUES
            (NEW.tenant_id, NEW.task_id, 'INSERT', to_jsonb(NEW));

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs
            (tenant_id, task_id, operation_type, old_data, new_data)
        VALUES
            (NEW.tenant_id, NEW.task_id, 'UPDATE',
             to_jsonb(OLD), to_jsonb(NEW));

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs
            (tenant_id, task_id, operation_type, old_data)
        VALUES
            (OLD.tenant_id, OLD.task_id, 'DELETE', to_jsonb(OLD));

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_task_audit
AFTER INSERT OR UPDATE OR DELETE
ON tasks
FOR EACH ROW
EXECUTE FUNCTION log_task_changes();

COMMIT;