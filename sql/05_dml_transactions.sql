-- Выполняется в psql одним сеансом; \gset сохраняет фактически выданный ключ.
SET search_path TO velo;
-- D01. Заказ и две позиции фиксируются вместе.
BEGIN;
INSERT INTO jobs (bike_id,agent_id) VALUES (55,1) RETURNING job_id AS demo_id
\gset
INSERT INTO lines(job_id,service_id,qty,price)
SELECT :demo_id,service_id,1,fee FROM services WHERE service_id IN (1,2);
COMMIT;
SELECT job_id,state,count(service_id) AS positions FROM jobs JOIN lines USING(job_id)
WHERE job_id=:demo_id GROUP BY jobs.job_id,state;
-- D02. Обе связанные величины меняются одновременно.
UPDATE jobs SET state='closed',finished=CURRENT_DATE WHERE job_id=:demo_id
RETURNING job_id,state,finished;
-- D04. Проверяем состояние до, внутри и после отмены операции.
SELECT 'before' AS phase,state FROM jobs WHERE job_id=:demo_id;
BEGIN;
UPDATE jobs SET state='progress',finished=NULL WHERE job_id=:demo_id RETURNING 'inside' AS phase,state;
ROLLBACK;
SELECT 'after' AS phase,state,finished FROM jobs WHERE job_id=:demo_id;
-- D03. Каскадное удаление затрагивает позиции только тестового заказа.
DELETE FROM jobs WHERE job_id=:demo_id RETURNING job_id;
SELECT (SELECT count(*) FROM jobs WHERE job_id=:demo_id) AS test_jobs_left,
       (SELECT count(*) FROM lines WHERE job_id=:demo_id) AS test_items_left;
