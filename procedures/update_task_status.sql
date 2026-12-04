-- Stored Procedure: Update Task Status
-- Automatically invokes the audit trigger.

CREATE OR REPLACE PROCEDURE update_task_status(
    p_tenant_id BIGINT,
    p_task_id BIGINT,
    p_new_status VARCHAR(20)
)
LANGUAGE plpgsql
AS $$
DECLARE
    affected_rows INTEGER;
BEGIN
    -- Validate the requested status
    IF p_new_status IS NULL OR
       p_new_status NOT IN ('PENDING', 'IN_PROGRESS', 'COMPLETED') THEN
        RAISE EXCEPTION 'Invalid task status: %', p_new_status;
    END IF;

    -- Update the task
    UPDATE tasks
    SET task_status = p_new_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE tenant_id = p_tenant_id
      AND task_id = p_task_id;

    GET DIAGNOSTICS affected_rows = ROW_COUNT;

    -- Ensure the task exists
    IF affected_rows = 0 THEN
        RAISE EXCEPTION 'Task not found for tenant % and task %',
            p_tenant_id, p_task_id;
    END IF;
END;
$$;