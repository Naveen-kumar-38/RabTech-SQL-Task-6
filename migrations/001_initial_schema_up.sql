-- Migration 001: Initial Database Schema
-- Direction: UP
-- Project: Production Project Management Database

BEGIN;

CREATE TABLE tenants (
    tenant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tenant_name VARCHAR(100) NOT NULL,
    tenant_slug VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
    tenant_id BIGINT NOT NULL,
    user_id BIGINT GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (tenant_id, user_id),
    UNIQUE (tenant_id, email),

    FOREIGN KEY (tenant_id)
        REFERENCES tenants(tenant_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE projects (
    tenant_id BIGINT NOT NULL,
    project_id BIGINT GENERATED ALWAYS AS IDENTITY,
    project_name VARCHAR(150) NOT NULL,
    project_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (project_status IN ('ACTIVE', 'COMPLETED', 'ON_HOLD')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (tenant_id, project_id),

    FOREIGN KEY (tenant_id)
        REFERENCES tenants(tenant_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE tasks (
    tenant_id BIGINT NOT NULL,
    task_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL,
    assigned_user_id BIGINT,
    task_title VARCHAR(200) NOT NULL,
    task_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (task_status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (tenant_id, project_id)
        REFERENCES projects(tenant_id, project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (tenant_id, assigned_user_id)
        REFERENCES users(tenant_id, user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL (assigned_user_id)
);

CREATE INDEX idx_users_tenant
ON users(tenant_id);

CREATE INDEX idx_projects_tenant_status
ON projects(tenant_id, project_status);

CREATE INDEX idx_tasks_project_status
ON tasks(tenant_id, project_id, task_status);

CREATE INDEX idx_tasks_assigned_user
ON tasks(tenant_id, assigned_user_id);

COMMIT;