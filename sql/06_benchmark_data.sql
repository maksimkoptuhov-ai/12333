SET search_path=velo,public;
WITH archive AS (
 INSERT INTO jobs(bike_id,agent_id,opened,state,finished)
 SELECT 1+i%55,1+i%5,t,'closed',t+1
 FROM generate_series(1,30000) i,
 LATERAL (SELECT date '2021-01-01'+i/20 t) z RETURNING job_id)
INSERT INTO lines SELECT job_id,service_id,1,fee
FROM archive JOIN services ON service_id=1+job_id%10;
ANALYZE jobs;
