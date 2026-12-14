# Словарь данных — схема velo

Поле | Тип | NULL разрешён | Генерация | По умолчанию
---|---|---|---|---
agents.agent_id | int4 | NO | IDENTITY | —
agents.name | text | NO | — | —
bikes.bike_id | int4 | NO | IDENTITY | —
bikes.tag | text | NO | — | —
bikes.model | text | NO | — | —
bikes.rider_id | int4 | NO | — | —
bikes.kind | text | NO | — | —
jobs.job_id | int4 | NO | IDENTITY | —
jobs.bike_id | int4 | NO | — | —
jobs.agent_id | int4 | NO | — | —
jobs.opened | date | NO | — | CURRENT_DATE
jobs.due | date | YES | — | —
jobs.finished | date | YES | — | —
jobs.state | text | NO | — | 'held'::text
lines.job_id | int4 | NO | — | —
lines.service_id | int4 | NO | — | —
lines.qty | int4 | NO | — | —
lines.price | numeric(9,2) | NO | — | —
riders.rider_id | int4 | NO | IDENTITY | —
riders.name | text | NO | — | —
riders.card | text | NO | — | —
services.service_id | int4 | NO | IDENTITY | —
services.title | text | NO | — | —
services.fee | numeric(9,2) | NO | — | —

## Назначение

- riders — владельцы, имя и уникальный номер карты.
- bikes — велосипеды с биркой, моделью, типом и ссылкой на владельца.
- agents — мастера.
- services — услуги с тарифом в рублях.
- jobs — заказы, ответственный мастер, даты приёма, планового и фактического завершения, статус.
- lines — количество и согласованная цена единицы услуги в заказе.
- tickets — представление для журнала, сумма и состав услуг рассчитываются по lines.

## Ключи, проверки и индексы PostgreSQL

```sql
agents_name_check|CHECK ((btrim(name) <> ''::text))
agents_pkey|PRIMARY KEY (agent_id)
bikes_kind_check|CHECK ((kind = ANY (ARRAY['Городской'::text, 'Горный'::text, 'Складной'::text])))
bikes_pkey|PRIMARY KEY (bike_id)
bikes_rider_id_fkey|FOREIGN KEY (rider_id) REFERENCES velo.riders(rider_id)
bikes_tag_key|UNIQUE (tag)
jobs_agent_id_fkey|FOREIGN KEY (agent_id) REFERENCES velo.agents(agent_id)
jobs_bike_id_fkey|FOREIGN KEY (bike_id) REFERENCES velo.bikes(bike_id)
jobs_check|CHECK (((finished IS NOT NULL) = (state = 'closed'::text)))
jobs_check1|CHECK (((due >= opened) AND (finished >= opened)))
jobs_pkey|PRIMARY KEY (job_id)
jobs_state_check|CHECK ((state = ANY (ARRAY['held'::text, 'progress'::text, 'closed'::text, 'void'::text])))
lines_job_id_fkey|FOREIGN KEY (job_id) REFERENCES velo.jobs(job_id) ON DELETE CASCADE
lines_pkey|PRIMARY KEY (job_id, service_id)
lines_price_check|CHECK ((price > (0)::numeric))
lines_qty_check|CHECK (((qty >= 1) AND (qty <= 10)))
lines_service_id_fkey|FOREIGN KEY (service_id) REFERENCES velo.services(service_id)
riders_card_check|CHECK ((card ~ '^V[0-9]{4}$'::text))
riders_card_key|UNIQUE (card)
riders_name_check|CHECK ((btrim(name) <> ''::text))
riders_pkey|PRIMARY KEY (rider_id)
services_fee_check|CHECK ((fee > (0)::numeric))
services_pkey|PRIMARY KEY (service_id)
services_title_key|UNIQUE (title)
agents_pkey|CREATE UNIQUE INDEX agents_pkey ON velo.agents USING btree (agent_id)
bike_history|CREATE INDEX bike_history ON velo.jobs USING btree (bike_id, opened DESC, job_id DESC)
bikes_pkey|CREATE UNIQUE INDEX bikes_pkey ON velo.bikes USING btree (bike_id)
bikes_tag_key|CREATE UNIQUE INDEX bikes_tag_key ON velo.bikes USING btree (tag)
by_opened|CREATE INDEX by_opened ON velo.jobs USING btree (opened)
by_service|CREATE INDEX by_service ON velo.lines USING btree (service_id)
jobs_pkey|CREATE UNIQUE INDEX jobs_pkey ON velo.jobs USING btree (job_id)
lines_pkey|CREATE UNIQUE INDEX lines_pkey ON velo.lines USING btree (job_id, service_id)
one_active|CREATE UNIQUE INDEX one_active ON velo.jobs USING btree (bike_id) WHERE (state = ANY (ARRAY['held'::text, 'progress'::text]))
riders_card_key|CREATE UNIQUE INDEX riders_card_key ON velo.riders USING btree (card)
riders_pkey|CREATE UNIQUE INDEX riders_pkey ON velo.riders USING btree (rider_id)
services_pkey|CREATE UNIQUE INDEX services_pkey ON velo.services USING btree (service_id)
services_title_key|CREATE UNIQUE INDEX services_title_key ON velo.services USING btree (title)
```
