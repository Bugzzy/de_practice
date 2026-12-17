CREATE TABLE scores (student VARCHAR, subject VARCHAR, score INTEGER, exam_date DATE);
INSERT INTO scores VALUES
('Аня','SQL',5, DATE '2024-01-10'),
('Борис','SQL',5, DATE '2024-01-10'),
('Вера','SQL',4, DATE '2024-01-11'),
('Глеб','SQL',5, DATE '2024-01-12'),
('Дина','SQL',4, DATE '2024-01-12'),
('Егор','SQL',3, DATE '2024-01-12'),
('Аня','Python',4, DATE '2024-01-15'),
('Борис','Python',5, DATE '2024-01-15'),
('Вера','Python',3, DATE '2024-01-16'),
('Дина','Python',NULL, DATE '2024-01-16');

select * from scores

1. ROW_NUMBER / RANK / DENSE_RANK
select student, exam_date, subject, score,
row_number() over (partition by subject order by score) rn,
rank() over (partition by subject order by score) r,
dense_rank() over (partition by subject order by score) dr
from scores

Сколько строк получат 1 по SQL:

ROW_NUMBER → 1 (кто именно — недетерминировано)

RANK → 3 (все с score=5)

DENSE_RANK → 3

Следующие номера:

ROW_NUMBER → 2,3,4,5,6 — без пропусков, но и без учёта равенства.

RANK → 4,4,6 — пропуск (после трёх 1 сразу 4).

DENSE_RANK → 2,2,3 — без пропусков (1 → 2 → 3).

Детерминизм: при равном score порядок не гарантирован. Добавил exam_date


2. Накопительный итог
select student, exam_date, score, subject, 
sum(score) over (partition by subject order by exam_date) as running
from scores

Почему у Ани и Бориса по 10, а у трёх на 12.01 по 26: при ORDER BY дефолтный фрейм — RANGE UNBOUNDED PRECEDING AND CURRENT ROW, он включает все строки с равным exam_date. Если нужен построчный бег — явно ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.

Ответ: после всех экзаменов по SQL — 26


3. LAG и дельта
SELECT student, subject, score, exam_date,
       LAG(score) OVER (PARTITION BY student ORDER BY exam_date) AS prev,
       score - LAG(score) OVER (PARTITION BY student ORDER BY exam_date) AS delta
FROM scores;

Дина (Python = NULL): prev = 4, delta = NULL - 4 = NULL. Арифметика с NULL → NULL.

Егор (один экзамен): LAG на первой строке группы → NULL, delta = 3 - NULL = NULL.



4. Окно vs GROUP BY
SELECT student, subject, score,
       AVG(score) OVER (PARTITION BY subject) AS avg_subj,
       score - AVG(score) OVER (PARTITION BY subject) AS diff
FROM scores;

Окно: возвращает все 10 строк, в каждой — среднее по предмету и отклонение.

GROUP BY: вернул бы 2 строки (по одной на предмет), без имён студентов и без отклонений.

Среднее по Python: (4 + 5 + 3 + NULL) / 3 = 4.0.
AVG игнорирует NULL → делит на 3, а не на 4. (Среднее по SQL: 26/6 ≈ 4.33.)


5. Топ-1 в группе через CTE
WITH ranked AS (
    SELECT student, subject, score,
           ROW_NUMBER() OVER (
               PARTITION BY subject
               ORDER BY score DESC, student ASC
           ) AS rn
    FROM scores
)
SELECT student, subject, score
FROM ranked
WHERE rn = 1;
Результат: SQL → Аня (5, первая по алфавиту среди 5), Python → Борис (5).

ROW_NUMBER() = 1 vs MAX(score):

ROW_NUMBER() = 1 + tie-breaker → ровно 1 студент на предмет, детерминированно.

MAX(score) → возвращает число 5, а не студента. Чтобы получить имя, нужен JOIN обратно; при трёх равных (Аня/Борис/Глеб по 5) JOIN вернёт 3 строки — не «топ-1», а «все лучшие». Если нужен один — всё равно нужен tie-breaker (ROW_NUMBER / DISTINCT ON / доп. условие).


