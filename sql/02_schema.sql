CREATE SCHEMA velo;
SET search_path=velo,public;
CREATE TABLE riders(
 rider_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name text NOT NULL CHECK(btrim(name)<>''),
 card text UNIQUE NOT NULL CHECK(card ~ '^V[0-9]{4}$')
);
CREATE TABLE agents(
 agent_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name text NOT NULL CHECK(btrim(name)<>'')
);
CREATE TABLE bikes(
 bike_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 tag text UNIQUE NOT NULL, model text NOT NULL,

 rider_id int NOT NULL REFERENCES riders,
 kind text NOT NULL CHECK(kind IN ('Городской','Горный','Складной'))
);
CREATE TABLE services(
 service_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 title text UNIQUE NOT NULL, fee numeric(9,2) NOT NULL CHECK(fee>0)
);
CREATE TABLE jobs(
 job_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 bike_id int NOT NULL REFERENCES bikes,
 agent_id int NOT NULL REFERENCES agents,
 opened date NOT NULL DEFAULT current_date,
 due date, finished date,
 state text NOT NULL DEFAULT 'held' CHECK(state IN ('held','progress','closed','void')),
 CHECK ((finished IS NOT NULL) = (state='closed')),
 CHECK (due>=opened AND finished>=opened)
);
CREATE UNIQUE INDEX one_active ON jobs(bike_id) WHERE state IN ('held','progress');
CREATE TABLE lines(
 job_id int REFERENCES jobs ON DELETE CASCADE,
 service_id int REFERENCES services,
 qty int NOT NULL CHECK(qty BETWEEN 1 AND 10),
 price numeric(9,2) NOT NULL CHECK(price>0),
 PRIMARY KEY(job_id,service_id)
);
CREATE VIEW tickets AS
SELECT j.*,b.tag,b.model,b.kind,c.name rider,c.card,a.name agent,
 coalesce(x.cost,0) total,x.items
FROM jobs j JOIN bikes b USING(bike_id)
JOIN riders c USING(rider_id) JOIN agents a USING(agent_id)
LEFT JOIN (SELECT job_id,sum(qty*price) cost,
 string_agg(title||' × '||qty, ', ' ORDER BY service_id) items
 FROM lines JOIN services USING(service_id) GROUP BY job_id) x USING(job_id);
