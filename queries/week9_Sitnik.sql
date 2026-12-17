
-- Запрос №1. Создание роли администратора фитнес-клуба

CREATE ROLE fitness_admin_sitnik
LOGIN
PASSWORD '123456789';


-- Запрос №2. Предоставление полного доступа к базе данных

GRANT ALL PRIVILEGES ON DATABASE fitness_club
TO fitness_admin_sitnik;


-- Запрос №3. Предоставление полного доступа к схеме public

GRANT ALL PRIVILEGES ON SCHEMA public
TO fitness_admin_sitnik;


-- Запрос №4. Предоставление всех прав на таблицы и представления

GRANT ALL PRIVILEGES
ON ALL TABLES IN SCHEMA public
TO fitness_admin_sitnik;


-- Запрос №5. Предоставление всех прав на последовательности

GRANT ALL PRIVILEGES
ON ALL SEQUENCES IN SCHEMA public
TO fitness_admin_sitnik;
sitnik;