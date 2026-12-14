CREATE ROLE velo_reader LOGIN;
CREATE ROLE velo_operator LOGIN;
REVOKE ALL ON SCHEMA velo FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA velo FROM PUBLIC;
GRANT USAGE ON SCHEMA velo TO velo_reader,velo_operator;
GRANT SELECT ON ALL TABLES IN SCHEMA velo TO velo_reader,velo_operator;
GRANT INSERT,UPDATE ON velo.jobs,velo.lines TO velo_operator;
GRANT USAGE ON SEQUENCE velo.jobs_job_id_seq TO velo_operator;
