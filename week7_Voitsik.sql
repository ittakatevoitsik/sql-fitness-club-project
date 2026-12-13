-- 1 номер добавление тренера
INSERT INTO trainers (
    first_name,
    last_name,
    specialization,
    phone,
    email
)
VALUES (
    'Катерина',
    'Солнышко',
    'Йога',
    '+79991234567',
    'katsol.trainer@example.com'
)
RETURNING *;
SELECT
    trainer_id,
    first_name,
    last_name,
    specialization,
    email
FROM trainers
WHERE email = 'katsol.trainer@example.com';
-- 2. Изменение специализации тренера
UPDATE trainers
SET specialization = 'Пилатес'
WHERE email = 'katsol.trainer@example.com'
RETURNING *;
SELECT *
FROM trainers
WHERE email = 'katsol.trainer@example.com';
SELECT
    workouts.workout_id,
    workouts.workout_name,
    workouts.workout_datetime
FROM workouts
JOIN trainers
    ON workouts.trainer_id = trainers.trainer_id
WHERE trainers.email = 'katsol.trainer@example.com';
-- 3. Удаление тренера
DELETE FROM trainers
WHERE email = 'katsol.trainer@example.com'
RETURNING *;
-- 4. транзакция с ROLLBACK
BEGIN;

UPDATE trainers
SET specialization = 'Yoga'
WHERE trainer_id = 1;

UPDATE trainers
SET specialization = 'Pilates'
WHERE trainer_id = 2;

-- Смотрим изменения внутри транзакции
SELECT
    trainer_id,
    first_name,
    last_name,
    specialization
FROM trainers
WHERE trainer_id IN (1, 2);

ROLLBACK;

-- Проверяем данные после отмены
SELECT
    trainer_id,
    first_name,
    last_name,
    specialization
FROM trainers
WHERE trainer_id IN (1, 2);
-- 5. Количество записей на тренировки у каждого клиента
CREATE VIEW client_bookings_count_view AS
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name,
    COUNT(workout_bookings.workout_booking_id) AS bookings_count
FROM clients
LEFT JOIN workout_bookings
    ON clients.client_id = workout_bookings.client_id
GROUP BY
    clients.client_id,
    clients.first_name,
    clients.last_name;

-- 6. Количество абонементов по каждому тарифу
CREATE VIEW membership_plan_subscriptions_view AS
SELECT
    membership_plans.membership_plan_id,
    membership_plans.plan_name,
    membership_plans.price,
    COUNT(subscriptions.subscription_id) AS subscriptions_count
FROM membership_plans
LEFT JOIN subscriptions
    ON membership_plans.membership_plan_id = subscriptions.membership_plan_id
GROUP BY
    membership_plans.membership_plan_id,
    membership_plans.plan_name,
    membership_plans.price;
