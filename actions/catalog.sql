SELECT json_build_object(
 'bike',(SELECT json_agg(json_build_array(bike_id,tag||' · '||model||' / '||name,card||' · '||name||' · '||kind) ORDER BY bike_id)
 FROM velo.bikes JOIN velo.riders USING(rider_id) WHERE bike_id NOT IN (SELECT bike_id FROM velo.jobs WHERE state IN ('held','progress'))),
 'agent',(SELECT json_agg(json_build_array(agent_id,name) ORDER BY agent_id) FROM velo.agents),
 'service',(SELECT json_agg(json_build_array(service_id,title||' · '||fee::int||' ₽',fee) ORDER BY service_id) FROM velo.services)
) result
