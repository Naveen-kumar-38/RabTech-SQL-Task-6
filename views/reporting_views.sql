-- Week 6: Database Views and Materialized Views

-- =========================================
-- 1. PROJECT SUMMARY VIEW
-- =========================================

CREATE OR REPLACE VIEW vw_project_summary AS
SELECT
    p.tenant_id,
    p.project_id,
    p.project_name,
    p.project_status,
    COUNT(t.task_id) AS total_tasks,
    COUNT(t.task_id) FILTER (
        WHERE t.task_status = 'COMPLETED'
    ) AS completed_tasks,
    COUNT(t.task_id) FILTER (
        WHERE t.task_status = 'PENDING'
    ) AS pending_tasks
FROM projects p
LEFT JOIN tasks t
    ON p.tenant_id = t.tenant_id
   AND p.project_id = t.project_id
GROUP BY
    p.tenant_id,
    p.project_id,
    p.project_name,
    p.project_status;


-- =========================================
-- 2. USER TASK SUMMARY VIEW
-- =========================================

CREATE OR REPLACE VIEW vw_user_task_summary AS
SELECT
    u.tenant_id,
    u.user_id,
    u.full_name,
    COUNT(t.task_id) AS assigned_tasks,
    COUNT(t.task_id) FILTER (
        WHERE t.task_status = 'COMPLETED'
    ) AS completed_tasks
FROM users u
LEFT JOIN tasks t
    ON u.tenant_id = t.tenant_id
   AND u.user_id = t.assigned_user_id
GROUP BY
    u.tenant_id,
    u.user_id,
    u.full_name;


-- =========================================
-- 3. MATERIALIZED VIEW
-- High-frequency analytical reporting
-- =========================================

CREATE MATERIALIZED VIEW mv_tenant_task_analytics AS
SELECT
    tenant_id,
    COUNT(*) AS total_tasks,
    COUNT(*) FILTER (
        WHERE task_status = 'COMPLETED'
    ) AS completed_tasks,
    COUNT(*) FILTER (
        WHERE task_status = 'IN_PROGRESS'
    ) AS in_progress_tasks,
    COUNT(*) FILTER (
        WHERE task_status = 'PENDING'
    ) AS pending_tasks
FROM tasks
GROUP BY tenant_id;


-- Index for faster tenant-level reporting
CREATE UNIQUE INDEX idx_mv_tenant_analytics
ON mv_tenant_task_analytics (tenant_id);