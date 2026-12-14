SET search_path=velo,public;
INSERT INTO riders(name,card)
SELECT (ARRAY['Ирина','Лев','Софья','Марат','Нина','Глеб','Анна','Денис','Алёна','Пётр'])[1+(i-1)%10]
 ||' '||(ARRAY['К.','Р.','Т.','М.'])[1+(i-1)/10], 'V'||lpad(i::text,4,'0')
FROM generate_series(1,40) i;
INSERT INTO agents(name) VALUES ('Вера'),('Ян'),('Ольга'),('Роман'),('Алла');

INSERT INTO bikes(tag,model,rider_id,kind)
SELECT 'BK-'||(100+i),(ARRAY['City Flow','Nord Trail','Trek Urban','Lime Fold','Ridge Pro'])[1+(i-1)%5],
 1+(i-1)%40,(ARRAY['Городской','Горный','Городской','Складной','Горный'])[1+(i-1)%5]
 FROM generate_series(1,55) i;
INSERT INTO services(title,fee) VALUES ('Диагностика',400),('Замена камеры',350),
 ('Правка обода',650),('Смазка цепи',250),('Сборка колеса',1200),('Мойка',550),
 ('Замена троса',450),('Настройка тормоза',500),('Замена педалей',300),('Переборка вилки',1800);
INSERT INTO jobs(bike_id,agent_id,opened,due,state,finished)
SELECT 1+(i-1)%36,1+i%4,t,t+3,CASE WHEN i%11=0 THEN 'void' ELSE 'closed' END,
 CASE WHEN i%11<>0 THEN t+1 END
FROM generate_series(1,60) i,
LATERAL (SELECT date '2026-11-01'+(i-1)/2 t) z ORDER BY i;
INSERT INTO jobs(bike_id,agent_id,state,opened,due)
SELECT i,1+i%4,CASE WHEN i%2=0 THEN 'held' ELSE 'progress' END,
 date '2026-11-30',date '2026-12-01'+i
FROM generate_series(1,6) i ORDER BY i;
INSERT INTO lines SELECT job_id,service_id,1,fee FROM jobs JOIN services ON service_id=1+(job_id-1)%10;
INSERT INTO lines SELECT job_id,service_id,1+job_id%2,fee FROM jobs JOIN services ON service_id=1+job_id%10;
