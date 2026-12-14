CREATE INDEX by_opened ON velo.jobs(opened);
CREATE INDEX bike_history ON velo.jobs(bike_id,opened DESC,job_id DESC);
CREATE INDEX by_service ON velo.lines(service_id);
ANALYZE velo.jobs;
ANALYZE velo.lines;
