WITH d AS (SELECT $1::jsonb j)
UPDATE velo.jobs SET state=j->>'next',
 finished=CASE WHEN state='progress' THEN current_date END
FROM d WHERE job_id=(j->>'id')::int AND
 ((state='held' AND j->>'next' IN ('progress','void')) OR (state='progress' AND j->>'next'='closed'))
RETURNING to_json(job_id) result
