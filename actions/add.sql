WITH d AS (SELECT $1::jsonb j)
, active AS (SELECT job_id FROM velo.jobs,d
 WHERE job_id=(j->>'id')::int AND state IN ('held','progress') FOR UPDATE)
 INSERT INTO velo.lines AS x SELECT job_id,service_id,1,fee
 FROM active,velo.services,d WHERE service_id=(j->>'service')::int
 ON CONFLICT(job_id,service_id) DO UPDATE SET qty=x.qty+1
 RETURNING to_json(job_id) result
