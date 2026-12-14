SELECT coalesce(json_agg(t ORDER BY job_id DESC),'[]') result FROM velo.tickets t
