-- Your SQL goes here
CREATE TYPE task_status AS ENUM (
    'pending',
    'in_progress',
    'awaiting_review',
    'complete',
    'blocked'
);

CREATE TABLE tasks
(
    id          UUID PRIMARY KEY      DEFAULT gen_random_uuid(),
    project_id  UUID         NOT NULL,
    status      task_status  NOT NULL DEFAULT 'pending',
    title       VARCHAR(255) NOT NULL,
    description TEXT,
    priority    SMALLINT     NOT NULL DEFAULT 0,
    CHECK (priority >= 0 AND priority <= 5), -- Priority 0 (low) to 5 (critical)
    tags        TEXT[] NOT NULL DEFAULT '{}',
    metadata    JSONB,
    due_date    TIMESTAMPTZ,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_project_tasks_metadata ON tasks USING GIN (metadata);

SELECT diesel_manage_updated_at('tasks');