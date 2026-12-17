CREATE TABLE exams (student_name VARCHAR, subject VARCHAR, score INTEGER);
INSERT INTO exams VALUES
('Аня','SQL',5),('Аня','Python',4),('Борис','SQL',4),
('Вера','Python',3),('Егор','SQL',NULL);


select * from exams

SELECT s.name
FROM students s
WHERE EXISTS (
    SELECT 1
    FROM exams e
    WHERE e.student_name = s.name
);
Егор попадёт. У него есть строка в exams (('Егор','SQL',NULL)), а EXISTS проверяет наличие строки, а не значение score. NULL в score не мешает.

SELECT s.name
FROM students s
WHERE NOT EXISTS (
    SELECT 1
    FROM exams e
    WHERE e.student_name = s.name
);
Вернутся студенты Глеб и Дина, для которых в exams нет ни одной строки


INSERT INTO exams VALUES (NULL, 'Python', 5);
SELECT s.name
FROM students s
WHERE s.name NOT IN (SELECT student_name FROM exams);
Пустота потому что в подзапросе будет NULL


SELECT s.name, COUNT(e.subject) AS cnt
FROM students s
LEFT JOIN exams e ON e.student_name = s.name
GROUP BY s.name;
У Глеба cnt = 0, а не 1, потому что COUNT(e.subject) считает только не-NULL значения в e.subject. Для Глеба совпадений нет, LEFT JOIN даёт одну строку с e.subject = NULL, а COUNT(NULL) = 0


SELECT s.name,
       (SELECT COUNT(*)
        FROM exams e
        WHERE e.student_name = s.name) AS cnt
FROM students s;
Этот вариант считает количество экзаменов для каждого студента. В отличие от LEFT JOIN + COUNT(e.subject), он не требует группировки и даёт 0 для студентов без экзаменов. Но коррелированный подзапрос выполняется для каждой строки внешнего запроса — на больших объёмах может быть дороже, чем JOIN + GROUP BY.

