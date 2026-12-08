--Запрос №1. Какие тренеры проводят хотя бы одну тренировку
SELECT
    trainer_id,
    first_name,
    last_name,
    specialization
FROM trainers
WHERE trainer_id IN (
    SELECT trainer_id
    FROM workouts
);
--Запрос №2. Какие клиенты ни разу не записывались на тренировки
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name,
    clients.phone
FROM clients
WHERE NOT EXISTS (
    SELECT 1
    FROM workout_bookings
    WHERE workout_bookings.client_id = clients.client_id
);
--Запрос №3. Сколько абонементов оформлено по каждому тарифному плану
SELECT
    membership_plans.plan_name,
    membership_plans.price,
    (
        SELECT COUNT(subscriptions.subscription_id)
        FROM subscriptions
        WHERE subscriptions.membership_plan_id = membership_plans.membership_plan_id
    ) AS subscriptions_count
FROM membership_plans
ORDER BY subscriptions_count DESC;
--Запрос №4. Какова общая сумма платежей по каждому абонементу
WITH subscription_payments AS (
    SELECT
        subscription_id,
        SUM(amount) AS total_amount,
        COUNT(payment_id) AS payments_count
    FROM payments
    GROUP BY subscription_id
)
SELECT
    subscription_id,
    total_amount,
    payments_count
FROM subscription_payments
ORDER BY total_amount DESC;
--Запрос №5. Сколько тренировок проводит каждый тренер и сколько записей на эти тренировки оформлено
WITH booking_stats AS (
    SELECT
        workout_id,
        COUNT(workout_booking_id) AS bookings_count
    FROM workout_bookings
    GROUP BY workout_id
)
SELECT
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name,
    COUNT(workouts.workout_id) AS workouts_count,
    SUM(COALESCE(booking_stats.bookings_count, 0)) AS total_bookings
FROM trainers
INNER JOIN workouts
    ON trainers.trainer_id = workouts.trainer_id
LEFT JOIN booking_stats
    ON workouts.workout_id = booking_stats.workout_id
GROUP BY
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name
ORDER BY total_bookings DESC;
