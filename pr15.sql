.read seed.sql
-- 1. Переменные: CTE действует в пределах одного оператора.
WITH max_dep(value) AS (SELECT MAX(deposit) FROM rentals)
SELECT id,tool_id,deposit FROM rentals WHERE deposit=(SELECT value FROM max_dep);
-- Максимальный залог 1200, выдача 3. Всего выдач 8.
SELECT COUNT(*) AS rentals_count FROM rentals;
-- 2. Перезапускаемая песочница. После создания 6 строк, min=60 max=390 avg=220.
DROP TABLE IF EXISTS demo_tools;
DROP TABLE IF EXISTS tools_stage;
DROP TABLE IF EXISTS batch;
DROP TABLE IF EXISTS price_roundtrip;
CREATE TABLE demo_tools(id INTEGER PRIMARY KEY,name TEXT NOT NULL UNIQUE,category TEXT NOT NULL,price_per_day INTEGER NOT NULL);
INSERT INTO demo_tools(name,category,price_per_day) VALUES
('Молоток слесарный','ручной',90),('Отвертка набор','ручной',60),
('Дрель ударная','электро',330),('Перфоратор','электро',390),
('Пила циркулярная','электро',330),('Стремянка 3 м','высота',120);
SELECT COUNT(*),MIN(price_per_day),MAX(price_per_day),AVG(price_per_day) FROM demo_tools;
SELECT category,COUNT(*) FROM demo_tools GROUP BY category;
CREATE TABLE tools_stage(name TEXT NOT NULL,category TEXT NOT NULL,price_per_day INTEGER NOT NULL);
-- 3. CTE-массив: 3 строки, max=420, дороже 200 одна позиция.
WITH batch(name,category,price_per_day) AS (VALUES
('Стремянка 2 м','высота',110),('Перфоратор SDS-Plus','электро',420),('Стремянка 3 м','высота',130))
SELECT COUNT(*),MAX(price_per_day),SUM(price_per_day>200) FROM batch;
-- TEMP-таблица, в отличие от CTE, доступна следующим операторам этого сеанса.
CREATE TEMP TABLE batch(name TEXT,category TEXT,price_per_day INTEGER);
INSERT INTO batch VALUES ('Стремянка 2 м','высота',110),('Перфоратор SDS-Plus','электро',420),('Стремянка 3 м','высота',130);
SELECT COUNT(*),MAX(price_per_day),SUM(price_per_day>200) FROM batch;
UPDATE demo_tools SET price_per_day=(SELECT b.price_per_day FROM batch b WHERE b.name=demo_tools.name)
WHERE EXISTS(SELECT 1 FROM batch b WHERE b.name=demo_tools.name);
SELECT changes() AS updated_rows; -- 1
SELECT price_per_day FROM demo_tools WHERE name='Стремянка 3 м'; -- 130
-- 4. Импорт; повтор без очистки дал бы 6 строк. Чистка делает импорт повторяемым.
.mode csv
.headers on
DELETE FROM tools_stage;
.import --csv --skip 1 tools_batch.csv tools_stage
SELECT COUNT(*) AS stage_count FROM tools_stage; -- 3
INSERT INTO demo_tools(name,category,price_per_day)
SELECT s.name,s.category,s.price_per_day FROM tools_stage s
WHERE NOT EXISTS(SELECT 1 FROM demo_tools d WHERE d.name=s.name);
SELECT changes() AS inserted_rows; -- 2: существующая стремянка отфильтрована.
SELECT COUNT(*),MAX(price_per_day) FROM demo_tools; -- 8,420
SELECT name,price_per_day FROM demo_tools WHERE price_per_day=(SELECT MAX(price_per_day) FROM demo_tools);
-- 5. Выгрузка и обратная загрузка: 8 строк + заголовок, проверяем суммы и записи.
.once price_list.csv
SELECT name,category,price_per_day FROM demo_tools ORDER BY category,name;
CREATE TABLE price_roundtrip(name TEXT,category TEXT,price_per_day INTEGER);
.import --csv --skip 1 price_list.csv price_roundtrip
SELECT (SELECT COUNT(*) FROM demo_tools) AS source_count,(SELECT COUNT(*) FROM price_roundtrip) AS imported_count,
(SELECT SUM(price_per_day) FROM demo_tools) AS source_sum,(SELECT SUM(price_per_day) FROM price_roundtrip) AS imported_sum;
SELECT * FROM demo_tools WHERE name IN (SELECT name FROM price_roundtrip) ORDER BY category,name;
