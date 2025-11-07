SET maintenance_work_mem = '1GB';
SET work_mem = '256MB';
ALTER TABLE tasks
    SET (autovacuum_enabled = false);

DO
$$
    DECLARE
        project_uuids UUID[] := ARRAY(
                SELECT gen_random_uuid()
                FROM generate_series(1, 100)
                                );
    BEGIN
        INSERT INTO tasks (id,
                           project_id,
                           status,
                           title,
                           description,
                           priority,
                           tags,
                           metadata,
                           due_date,
                           created_at,
                           updated_at,
                           is_active)
        SELECT gen_random_uuid()                                                                                                       AS id,
               project_uuids[1 + floor(random() * 100)::int]                                                                           AS project_id,
               (ARRAY ['pending', 'in_progress', 'awaiting_review', 'complete', 'blocked'])[1 + floor(random() * 5)::int]::task_status AS status,
               (ARRAY [
                   'Implement feature',
                   'Fix bug',
                   'Update documentation',
                   'Code review',
                   'Refactor module',
                   'Design system',
                   'Write tests',
                   'Deploy service',
                   'Security audit',
                   'Performance optimization',
                   'Database migration',
                   'API integration',
                   'UI enhancement',
                   'Backend service',
                   'Data analysis'
                   ])[1 + floor(random() * 15)::int] || ' #' ||
               gs                                                                                                                      AS title,
               CASE
                   WHEN random() > 0.3 THEN
                       (ARRAY [
                           'High priority task requiring immediate attention',
                           'Regular maintenance work',
                           'Critical bug affecting production',
                           'Enhancement requested by client',
                           'Technical debt cleanup',
                           'New feature implementation'
                           ])[1 + floor(random() * 6)::int]
                   ELSE NULL
                   END                                                                                                                 AS description,
               floor(random() * 6)::smallint                                                                                           AS priority,
               (SELECT ARRAY(
                               SELECT unnest(ARRAY ['backend', 'frontend', 'database', 'api', 'ui', 'security', 'performance', 'bug', 'feature', 'urgent', 'maintenance'])
                               ORDER BY random()
                               LIMIT floor(random() * 5)::int
                       ))                                                                                                              AS tags,
               CASE
                   WHEN random() > 0.3 THEN
                       jsonb_build_object(
                               'assigned_to', 'user_' || floor(random() * 50 + 1)::int,
                               'story_points', floor(random() * 13 + 1)::int
                       )
                   ELSE NULL
                   END                                                                                                                 AS metadata,
               CASE
                   WHEN random() > 0.4 THEN
                       CURRENT_TIMESTAMP + (random() * 120 - 30) * interval '1 day'
                   ELSE NULL
                   END                                                                                                                 AS due_date,
               CURRENT_TIMESTAMP - (random() * 90) * interval '1 day'                                                                  AS created_at,
               CURRENT_TIMESTAMP - (random() * 30) * interval '1 day'                                                                  AS updated_at,
               CASE WHEN random() > 0.25 THEN true ELSE false END                                                                      AS is_active
        FROM generate_series(1, 1000000) AS gs;

        RAISE NOTICE 'Successfully inserted 1,000,000 records';
    END
$$;

ALTER TABLE tasks
    SET (autovacuum_enabled = true);


ANALYZE tasks;


SELECT COUNT(*)                                       as total_records,
       COUNT(DISTINCT project_id)                     as unique_projects,
       COUNT(*) FILTER (WHERE status = 'pending')     as pending,
       COUNT(*) FILTER (WHERE status = 'in_progress') as in_progress,
       COUNT(*) FILTER (WHERE status = 'complete')    as complete,
       COUNT(*) FILTER (WHERE is_active = true)       as active_tasks,
       COUNT(*) FILTER (WHERE due_date IS NOT NULL)   as tasks_with_due_date
FROM tasks;