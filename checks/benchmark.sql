EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM velo.jobs
 WHERE opened >= '2026-11-01' AND opened < '2026-12-01'
 AND state IN ('held','progress') ORDER BY opened,job_id;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM velo.jobs
 WHERE bike_id=3 ORDER BY opened DESC,job_id DESC LIMIT 10;
