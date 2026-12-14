WITH d AS (SELECT $1::jsonb j), booking AS (
 INSERT INTO velo.jobs(bike_id,agent_id,due)
 SELECT (j->>'bike')::int,(j->>'agent')::int,nullif(j->>'due','')::date FROM d
 RETURNING job_id
)
INSERT INTO velo.lines SELECT job_id,(j->>'service')::int,(j->>'qty')::int,
 (SELECT fee FROM velo.services WHERE service_id=(j->>'service')::int) FROM booking,d
RETURNING to_json(job_id) result
