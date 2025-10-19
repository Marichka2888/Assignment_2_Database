CREATE DATABASE IF NOT EXISTS salon_opt;
USE salon_opt;
SHOW TABLES;

-- Створила таблиці за допомогою AI phyton script у VScode
-- Але всеодно потрібно було підкоригувати їх, тому я уважно дослідила таблиці

SELECT COUNT(*) FROM appointments_large;
SELECT COUNT(*) FROM clients_large;
SELECT COUNT(*) FROM services_large;

SELECT * FROM appointments_large;
SELECT * FROM clients_large;
SELECT * FROM services_large;

SHOW COLUMNS FROM clients_large;
SHOW COLUMNS FROM appointments_large;
SHOW COLUMNS FROM services_large;

SELECT DISTINCT service_name
FROM appointments_large;

SELECT DISTINCT service_name
FROM services_large;

-- Non-optimized query (AI-generated)

SELECT
    a.appointment_id,
    a.appointment_date,
    a.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM appointments_large a
JOIN clients_large c ON a.client_name = c.full_name
JOIN services_large s ON a.service_name = s.service_name
WHERE a.status = 'Completed'
  AND a.appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
ORDER BY a.appointment_date DESC
LIMIT 500;

-- Optimized (my version)

-- Створюю індекси для швидшого виконання
CREATE INDEX idx_appointment_date_status ON appointments_large(appointment_date, status);
CREATE INDEX idx_client_name ON clients_large(full_name);
CREATE INDEX idx_service_name ON services_large(service_name);

-- Легкий та не великий CTE для оптимізації
WITH filtered_appointments AS (
    SELECT appointment_id, appointment_date, payment_amount, client_name, service_name
    FROM appointments_large
    WHERE status = 'Completed'
      AND appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
)
SELECT
    fa.appointment_id,
    fa.appointment_date,
    fa.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM filtered_appointments fa
JOIN clients_large c ON fa.client_name = c.full_name
JOIN services_large s ON fa.service_name = s.service_name
ORDER BY fa.appointment_date DESC
LIMIT 500;

-- Comparing with "ANALYZE" and "EXPLAIN ANALYZE"

-- Nonoptimized

EXPLAIN
SELECT
    a.appointment_id,
    a.appointment_date,
    a.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM appointments_large a
JOIN clients_large c ON a.client_name = c.full_name
JOIN services_large s ON a.service_name = s.service_name
WHERE a.status = 'Completed'
  AND a.appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
ORDER BY a.appointment_date DESC
LIMIT 500;

EXPLAIN ANALYZE
SELECT
    a.appointment_id,
    a.appointment_date,
    a.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM appointments_large a
JOIN clients_large c ON a.client_name = c.full_name
JOIN services_large s ON a.service_name = s.service_name
WHERE a.status = 'Completed'
  AND a.appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
ORDER BY a.appointment_date DESC
LIMIT 500;

-- Optimized

EXPLAIN
WITH filtered_appointments AS (
    SELECT appointment_id, appointment_date, payment_amount, client_name, service_name
    FROM appointments_large
    WHERE status = 'Completed'
      AND appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
)
SELECT
    fa.appointment_id,
    fa.appointment_date,
    fa.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM filtered_appointments fa
JOIN clients_large c ON fa.client_name = c.full_name
JOIN services_large s ON fa.service_name = s.service_name
ORDER BY fa.appointment_date DESC
LIMIT 500;

EXPLAIN ANALYZE
WITH filtered_appointments AS (
    SELECT appointment_id, appointment_date, payment_amount, client_name, service_name
    FROM appointments_large
    WHERE status = 'Completed'
      AND appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
)
SELECT
    fa.appointment_id,
    fa.appointment_date,
    fa.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM filtered_appointments fa
JOIN clients_large c ON fa.client_name = c.full_name
JOIN services_large s ON fa.service_name = s.service_name
ORDER BY fa.appointment_date DESC
LIMIT 500;

-- Висновки:
-- 1. Результати обох запитів ідентичні: обмеження LIMIT 500 і фільтр по даті + статусу дають однаковий набір рядків.
-- 2. Час: Non-optimized: actual time = 1.88..2.49 ; Optimized: actual time = 2.1..2.83. Тип сканування: (range + ref) у обох запитах відсіюють рядки з 1 млн+ записів.
-- 3. CTE не дає виграшу у продуктивності для такого маленького вибіркового набору, але робить запит більш чистим і підтримуваним.
-- 4. Для такого ноутбука як в мене обмеження LIMIT критично важливе, інакше втрачається зв'язок із SQL сервером.
-- 5. Використання CTE та індексів дозволяє уникнути повних сканів таблиць і не навантажує пам’ять.

-- Bonus: MySQL optimizer hints
-- USE INDEX
SELECT 
    a.appointment_id,
    a.appointment_date,
    a.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM appointments_large a USE INDEX (idx_appointment_date_status)
JOIN clients_large c USE INDEX (idx_client_name)  -- MySQL примушує використовувати конкретний індекс для сканування таблиці
    ON a.client_name = c.full_name
JOIN services_large s USE INDEX (idx_service_name)
    ON a.service_name = s.service_name
WHERE a.status = 'Completed'
  AND a.appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
LIMIT 500;

-- Плюси:
-- Гарантує, що буде використаний оптимальний індекс (якщо ти точно знаєш, який швидший)
-- Може значно зменшити кількість рядків, що перевіряються

-- Мінуси:
-- Якщо індекс вибрано неправильно - продуктивність може знизитися.

-- /*+ SUBQUERY(MATERIALIZATION) */

WITH filtered_appointments AS (
    SELECT /*+ SUBQUERY(MATERIALIZATION) */ -- Змушує MySQL матеріалізувати підзапит (CTE) як тимчасову таблицю
        appointment_id, 
        appointment_date, 
        payment_amount, 
        client_name, 
        service_name
    FROM appointments_large
    WHERE status = 'Completed'
      AND appointment_date BETWEEN '2024-06-01' AND '2024-06-05'
)
SELECT
    fa.appointment_id,
    fa.appointment_date,
    fa.payment_amount,
    c.client_id,
    c.full_name AS client_name,
    s.service_id,
    s.service_name
FROM filtered_appointments fa
JOIN clients_large c ON fa.client_name = c.full_name
JOIN services_large s ON fa.service_name = s.service_name
LIMIT 500;

-- Плюси:
-- Може бути корисно для складних підзапитів, які використовуються багато разів.

-- Мінуси:
-- Створення тимчасової таблиці займає пам’ять і час.
