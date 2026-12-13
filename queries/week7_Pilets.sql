-- Неделя 7. Манипулирование данными, транзакции, представления

-- Запрос 1 (INSERT). Как добавить в прайс новый тарифный план
-- «Evening Flex 31» на 60 дней с лимитом 20 посещений?
INSERT INTO membership_plans (
    plan_name,
    duration_days,
    price,
    description,
    visits_limit
)
VALUES (
    'Evening Flex 31',
    60,
    85.00,
    'Evening gym access',
    20
);


-- Запрос 2 (UPDATE). Как перевести в статус 'expired' все абонементы,
-- которые числятся активными, но срок действия которых уже закончился?
UPDATE subscriptions
SET subscription_status = 'expired'
WHERE subscription_status = 'active'
  AND end_date < CURRENT_DATE;


-- Запрос 3 (DELETE). Как удалить из базы отменённые записи на тренировки,
-- сделанные до 5 ноября 2026 года?
DELETE FROM workout_bookings
WHERE booking_status = 'cancelled'
  AND booking_datetime < TIMESTAMP '2026-11-05 00:00:00';


-- Запрос 4 (транзакция, COMMIT). Как оформить клиенту Анне Ивановой новый
-- абонемент и сразу зафиксировать его оплату так, чтобы обе операции
-- выполнились только вместе?
BEGIN;

-- 4.1. Оформляем абонемент на тарифе 'Basic Monthly 01' на 30 дней
INSERT INTO subscriptions (
    client_id,
    membership_plan_id,
    start_date,
    end_date,
    subscription_status
)
SELECT
    clients.client_id,
    membership_plans.membership_plan_id,
    DATE '2026-12-14',
    DATE '2026-12-14' + membership_plans.duration_days - 1,
    'active'
FROM clients
CROSS JOIN membership_plans
WHERE clients.email = 'anna.ivanova1@example.com'
  AND membership_plans.plan_name = 'Basic Monthly 01';

-- 4.2. Записываем платёж за только что созданный абонемент
INSERT INTO payments (
    subscription_id,
    amount,
    payment_date,
    payment_method,
    payment_status
)
SELECT
    subscriptions.subscription_id,
    membership_plans.price,
    TIMESTAMP '2026-12-14 10:00:00',
    'card',
    'completed'
FROM subscriptions
INNER JOIN clients
    ON subscriptions.client_id = clients.client_id
INNER JOIN membership_plans
    ON subscriptions.membership_plan_id = membership_plans.membership_plan_id
WHERE clients.email = 'anna.ivanova1@example.com'
  AND membership_plans.plan_name = 'Basic Monthly 01'
  AND subscriptions.start_date = DATE '2026-12-14';

COMMIT;


-- Запрос 5 (представление). Как сделать готовый отчёт по платежам:
-- кто из клиентов, за какой тариф, сколько и каким способом заплатил?
CREATE OR REPLACE VIEW payments_report_view AS
SELECT
    payments.payment_id,
    clients.first_name,
    clients.last_name,
    membership_plans.plan_name,
    payments.amount,
    payments.payment_date,
    payments.payment_method,
    payments.payment_status
FROM payments
INNER JOIN subscriptions
    ON payments.subscription_id = subscriptions.subscription_id
INNER JOIN clients
    ON subscriptions.client_id = clients.client_id
INNER JOIN membership_plans
    ON subscriptions.membership_plan_id = membership_plans.membership_plan_id;

-- Проверка представления: платежи, прошедшие успешно
SELECT *
FROM payments_report_view
WHERE payment_status = 'completed'
ORDER BY payment_date;


-- Запрос 6 (представление). Как сделать готовую сводку по загрузке тренеров:
-- сколько тренировок проводит каждый тренер и сколько активных записей
-- (без отменённых) на них приходится?
CREATE OR REPLACE VIEW trainer_workload_view AS
SELECT
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name,
    trainers.specialization,
    COUNT(DISTINCT workouts.workout_id) AS workouts_count,
    COUNT(workout_bookings.workout_booking_id) FILTER (
        WHERE workout_bookings.booking_status <> 'cancelled'
    ) AS active_bookings_count
FROM trainers
LEFT JOIN workouts
    ON trainers.trainer_id = workouts.trainer_id
LEFT JOIN workout_bookings
    ON workouts.workout_id = workout_bookings.workout_id
GROUP BY
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name,
    trainers.specialization;

-- Проверка представления: самые загруженные тренеры
SELECT *
FROM trainer_workload_view
ORDER BY active_bookings_count DESC, last_name;