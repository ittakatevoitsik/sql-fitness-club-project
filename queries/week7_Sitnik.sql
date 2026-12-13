
--Запрос №1. Добавление нового клиента в базу данных

INSERT INTO clients (
    first_name,
    last_name,
    phone,
    email,
    birth_date,
    membership_card_number
)
VALUES (
    'Александр',
    'Смирнов',
    '+375291234567',
    'smirnov.test@example.com',
    '2000-05-15',
    'TEST700001'
);


--Запрос №2. Изменение номера телефона клиента

UPDATE clients
SET phone = '+375339876543'
WHERE client_id = 1;


--Запрос №3. Удаление платежа по его идентификатору

DELETE FROM payments
WHERE payment_id = 31;


--Запрос №4. Транзакция для изменения стоимости абонемента с последующей отменой изменений

BEGIN;

UPDATE membership_plans
SET price = price + 10
WHERE membership_plan_id = 1;

ROLLBACK;


--Запрос №5. Создание представления с информацией о клиентах и их абонементах

CREATE OR REPLACE VIEW client_subscriptions_view AS
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name,
    clients.phone,
    membership_plans.plan_name,
    membership_plans.price,
    subscriptions.start_date,
    subscriptions.end_date,
    subscriptions.subscription_status

FROM clients

INNER JOIN subscriptions
    ON clients.client_id = subscriptions.client_id

INNER JOIN membership_plans
    ON subscriptions.membership_plan_id = membership_plans.membership_plan_id;


--Запрос №6. Создание представления с информацией о тренировках, тренерах и записях клиентов

CREATE OR REPLACE VIEW workout_details_view AS
SELECT
    workouts.workout_id,
    workouts.workout_name,
    workouts.workout_datetime,
    workouts.duration_minutes,
    trainers.first_name AS trainer_first_name,
    trainers.last_name AS trainer_last_name,
    workout_bookings.client_id,
    workout_bookings.booking_datetime,
    workout_bookings.booking_status

FROM workouts

INNER JOIN trainers
    ON workouts.trainer_id = trainers.trainer_id

LEFT JOIN workout_bookings
    ON workouts.workout_id = workout_bookings.workout_id;
