SELECT 'bikes', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.bikes x;
SELECT 'agents', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.agents x;
SELECT 'riders', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.riders x;
SELECT 'jobs', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.jobs x;
SELECT 'services', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.services x;
SELECT 'lines', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.lines x;
SELECT 'tickets', count(*),md5(string_agg(x::text, '|' ORDER BY x::text)) FROM velo.tickets x;
-- structure
SELECT conname,pg_get_constraintdef(oid) FROM pg_constraint
WHERE connamespace='velo'::regnamespace ORDER BY conname;
SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='velo' ORDER BY indexname;
