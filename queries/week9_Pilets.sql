-- Запрос 1. Как создать отдельную роль аналитика
-- для работы с базой данных fitness_club?

CREATE ROLE fitness_analyst_pilets
LOGIN
PASSWORD 'Pilets2026!';


-- Запрос 2. Как разрешить роли подключаться
-- к базе данных fitness_club?

GRANT CONNECT ON DATABASE fitness_club
TO fitness_analyst_pilets;


-- Запрос 3. Как разрешить роли обращаться
-- к объектам схемы public?

GRANT USAGE ON SCHEMA public
TO fitness_analyst_pilets;


-- Запрос 4. Как разрешить роли просматривать
-- данные во всех существующих таблицах?

GRANT SELECT ON ALL TABLES IN SCHEMA public
TO fitness_analyst_pilets;


-- Запрос 5. Как запретить роли добавлять,
-- изменять и удалять данные?

REVOKE INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public
FROM fitness_analyst_pilets;


-- Запрос 6. Как проверить, что роль работает как нужно:
-- читать данные можно, а изменять нельзя?
-- Проверка выполняется под созданной ролью, в конце роль сбрасывается.

SET ROLE fitness_analyst_pilets;

-- Проверка 1: чтение разрешено, запрос вернёт строки
SELECT client_id, first_name, last_name
FROM clients
LIMIT 5;

-- Проверка 2: изменение запрещено, ожидается "permission denied".
-- Блок DO перехватывает ошибку, чтобы скрипт не прерывался.
DO $$
BEGIN
    UPDATE membership_plans
    SET price = price
    WHERE plan_name = 'Basic Monthly 01';
    RAISE NOTICE 'ОШИБКА: роль смогла изменить данные';
EXCEPTION
    WHEN insufficient_privilege THEN
        RAISE NOTICE 'Изменение запрещено (permission denied) - роль работает правильно';
END;
$$;

-- Возврат к основному пользователю
RESET ROLE;