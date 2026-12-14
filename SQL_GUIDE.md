# Проверка базы velokrug

Для чистого локального кластера PostgreSQL 17 используйте администратора с CREATEDB и CREATEROLE. Команды выполняются из корня проекта в терминале с psql, pg_dump и pg_restore в PATH. Задайте PGHOST, PGPORT и PGUSER для своего подключения. Скрипты не удаляют существующие базы. Имена ролей создаются один раз на кластер.

## Основной набор

```sh
psql -X -v ON_ERROR_STOP=1 -d postgres -f sql/01_create_database.sql
psql -X -v ON_ERROR_STOP=1 -d velokrug -f sql/02_schema.sql -f sql/03_seed.sql -f sql/04_queries.sql
psql -X -v ON_ERROR_STOP=1 -d velokrug -f sql/07_indexes.sql -f sql/08_roles.sql
```

В psql выполните интерактивно `\password velo_reader` и `\password velo_operator`. Храните пароли в локальном файле паролей PostgreSQL вне проекта. Для проверки через `python checks/verify.py` задайте PGDATABASE=velokrug и обеспечьте подключения под postgres, velo_reader и velo_operator. Проверки откатывают изменения. Ожидаемые коды 42501, 23503, 23505 и 23514 приведены в evidence/access.txt.

Для проверки PGlite без сервера выполните `node checks/demo.mjs` в Node.js 24. Этот сценарий добавляет два заказа перед генерацией архива, поэтому итоговый счётчик больше на два. Для HTTP-проверки создайте отдельную базу из архива, назначьте права и запустите server.py с PGDATABASE этой копии. В другом терминале выполните `python checks/http_demo.py 8080`. Сценарий записывает один заказ.

## Эксперимент с индексами

Для замеров создайте отдельную пустую базу bench, чтобы начать без дополнительных индексов. Не запускайте 06 на рабочем наборе.

```sh
psql -X -d postgres -c "CREATE DATABASE bench TEMPLATE template0 ENCODING 'UTF8'"
psql -X -v ON_ERROR_STOP=1 -d bench -f sql/02_schema.sql -f sql/03_seed.sql -f sql/05_dml_transactions.sql -f sql/06_benchmark_data.sql
psql -X -d bench -f checks/benchmark.sql
psql -X -v ON_ERROR_STOP=1 -d bench -f sql/07_indexes.sql -f checks/benchmark.sql
```

Сопоставьте evidence/before.txt и evidence/after.txt. В evidence/comparison.txt сохранены обе выборки в одинаковой сортировке. На 30 066 заказах запрос последних десяти ремонтов велосипеда № 3 перешёл от Seq Scan к Index Scan. Время зависит от оборудования и состояния кеша.

## Архив и восстановление

Для создания собственного архива выберите новое имя файла. В комплекте уже есть backup/database.dump.

```sh
pg_dump -Fc -d velokrug -f local-copy.dump
psql -X -d postgres -c "CREATE DATABASE restored TEMPLATE template0 ENCODING 'UTF8'"
pg_restore --exit-on-error --no-owner --no-acl -d restored backup/database.dump
psql -X -v ON_ERROR_STOP=1 -d restored -f checks/grants.sql
psql -X -At -d velokrug -f checks/inventory.sql
psql -X -At -d restored -f checks/inventory.sql
```

При восстановлении на новом кластере без прикладных ролей замените checks/grants.sql на sql/08_roles.sql. Сравните результаты двух последних команд. В одинаковой среде должны совпасть числа строк, контрольные суммы, определения ограничений и индексов. Сверка предполагает одинаковые параметры сортировки, формата дат и кодировки.
