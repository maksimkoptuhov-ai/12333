SET search_path TO velo;
-- Q01. Активные заказы, принятые в ноябре. Правая граница исключена.
SELECT job_id, opened, state FROM jobs
WHERE state IN ('held','progress')
  AND opened >= DATE '2026-11-01' AND opened < DATE '2026-12-01'
ORDER BY opened, job_id;

-- Q02. Поиск по фрагменту модели без учёта регистра.
SELECT bike_id, model, tag FROM bikes
WHERE model ILIKE '%trail%' ORDER BY bike_id;

-- Q03. Карточка заказа с владельцем, устройством и исполнителем.
SELECT o.job_id, c.name AS client, d.model, d.tag, s.name AS technician
FROM jobs o JOIN bikes d USING (bike_id) JOIN riders c USING (rider_id)
JOIN agents s USING (agent_id) ORDER BY o.job_id;

-- Q04. Количество заказов каждого клиента, включая нулевые значения.
SELECT c.rider_id, c.name, count(o.job_id) AS jobs_count
FROM riders c LEFT JOIN bikes d USING (rider_id) LEFT JOIN jobs o USING (bike_id)
GROUP BY c.rider_id ORDER BY jobs_count DESC, c.rider_id;

-- Q05. Стоимость по зафиксированной цене каждой позиции, в рублях.
SELECT o.job_id, coalesce(sum(i.qty*i.price),0) AS total
FROM jobs o LEFT JOIN lines i USING (job_id)
GROUP BY o.job_id ORDER BY o.job_id;

-- Q06. Мастера, завершившие хотя бы три заказа.
SELECT s.agent_id,s.name,count(*) AS finished
FROM agents s JOIN jobs o USING (agent_id) WHERE o.state='closed'
GROUP BY s.agent_id HAVING count(*)>=3 ORDER BY finished DESC,s.agent_id;

-- Q07. Заказы дороже среднего среди заказов с позициями.
WITH totals AS (
    SELECT job_id,sum(qty*price) AS total FROM lines GROUP BY job_id
)
SELECT job_id,total FROM totals WHERE total>(SELECT avg(total) FROM totals)
ORDER BY total DESC,job_id;

-- Q08. Активные заказы с истёкшим сроком на 13.12.2026.
SELECT job_id,state,due FROM jobs
WHERE state IN ('held','progress') AND due<DATE '2026-12-13'
ORDER BY due,job_id;

-- Q09. Пять востребованных услуг по количеству заказанных единиц. Отмены исключены.
SELECT s.service_id,s.title,sum(i.qty) AS units
FROM services s JOIN lines i USING (service_id) JOIN jobs o USING (job_id)
WHERE o.state<>'void' GROUP BY s.service_id
ORDER BY units DESC,s.service_id LIMIT 5;

-- Q10. Заказы по месяцу приёма: разбивка по статусам и стоимость завершённых.
WITH per_order AS (
    SELECT o.job_id,o.state,coalesce(sum(i.qty*i.price),0) AS total
    FROM jobs o LEFT JOIN lines i USING (job_id)
    WHERE o.opened>=DATE '2026-11-01' AND o.opened<DATE '2026-12-01'
    GROUP BY o.job_id
)
SELECT count(*) AS all_jobs, count(*) FILTER (WHERE state='held') AS held,
       count(*) FILTER (WHERE state='progress') AS progress,
       count(*) FILTER (WHERE state='closed') AS closed,
       count(*) FILTER (WHERE state='void') AS void,
       coalesce(sum(total) FILTER (WHERE state='closed'),0) AS closed_total FROM per_order;
