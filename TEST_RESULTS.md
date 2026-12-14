# Фактические результаты SQLite

Два последовательных запуска SQL-файла дали одинаковый вывод. Проверки COUNT, SUM, MAX и количества строк CSV прошли.

```text
id | tool_id | deposit
3 | 3 | 1200.0
rentals_count
8
COUNT(*) | MIN(price_per_day) | MAX(price_per_day) | AVG(price_per_day)
6 | 60 | 390 | 220.0
category | COUNT(*)
высота | 1
ручной | 2
электро | 3
COUNT(*) | MAX(price_per_day) | SUM(price_per_day>200)
3 | 420 | 1
COUNT(*) | MAX(price_per_day) | SUM(price_per_day>200)
3 | 420 | 1
updated_rows
1
price_per_day
130
stage_count
3
inserted_rows
2
COUNT(*) | MAX(price_per_day)
8 | 420
name | price_per_day
Перфоратор SDS-Plus | 420
source_count | imported_count | source_sum | imported_sum
8 | 8 | 1860 | 1860
id | name | category | price_per_day
7 | Стремянка 2 м | высота | 110
6 | Стремянка 3 м | высота | 130
1 | Молоток слесарный | ручной | 90
2 | Отвертка набор | ручной | 60
3 | Дрель ударная | электро | 330
4 | Перфоратор | электро | 390
8 | Перфоратор SDS-Plus | электро | 420
5 | Пила циркулярная | электро | 330
```

## Намеренные ошибки и восстановление

`python experiments.py`:

```text
OperationalError: table clients already exists
First import: 3
Repeated import without clearing: 6
After clearing and reimport: 3
Malformed CSV fields: 2 expected 3; run.py rejects the batch before insertion
```
