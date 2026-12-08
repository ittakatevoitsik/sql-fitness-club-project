-- 11.Сколько записей на тренировки приходится на каждую специализацию тренеров?
SELECT
    trainers.specialization,
    COUNT(*) AS bookings_count
FROM trainers
INNER JOIN workouts
    ON trainers.trainer_id = workouts.trainer_id
INNER JOIN workout_bookings
    ON workouts.workout_id = workout_bookings.workout_id
GROUP BY trainers.specialization
ORDER BY bookings_count DESC;
-- 12. Сколько платежей относится к каждому абонементу?
SELECT
    subscriptions.subscription_id,
    subscriptions.subscription_status,
    COUNT(payments.payment_id) AS payments_count
FROM subscriptions
LEFT JOIN payments
    ON subscriptions.subscription_id = payments.subscription_id
GROUP BY
    subscriptions.subscription_id,
    subscriptions.subscription_status
ORDER BY payments_count DESC;
-- 13. Сколько тренировок назначено каждому тренеру, включая тренеров без тренировок?
SELECT
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name,
    COUNT(workouts.workout_id) AS workouts_count
FROM workouts
RIGHT JOIN trainers
    ON workouts.trainer_id = trainers.trainer_id
GROUP BY
    trainers.trainer_id,
    trainers.first_name,
    trainers.last_name
ORDER BY workouts_count DESC;
-- 14. -- Сколько тренировок и тренеров приходится на каждый зал?
SELECT
    workouts.gym_room,
    COUNT(workouts.workout_id) AS workouts_count,
    COUNT(DISTINCT trainers.trainer_id) AS trainers_count,
    SUM(workouts.duration_minutes) AS total_minutes
FROM workouts
LEFT JOIN trainers
    ON workouts.trainer_id = trainers.trainer_id
GROUP BY workouts.gym_room
ORDER BY workouts_count DESC, workouts.gym_room;
-- Когда начинаются и заканчиваются абонементы клиентов?
SELECT
    subscriptions.subscription_id,
    clients.first_name,
    clients.last_name,
    subscriptions.start_date AS event_date,
    'Начало абонемента' AS event_type
FROM subscriptions
INNER JOIN clients
    ON subscriptions.client_id = clients.client_id

UNION

SELECT
    subscriptions.subscription_id,
    clients.first_name,
    clients.last_name,
    subscriptions.end_date AS event_date,
    'Окончание абонемента' AS event_type
FROM subscriptions
INNER JOIN clients
    ON subscriptions.client_id = clients.client_id
WHERE subscriptions.end_date IS NOT NULL

ORDER BY event_date, last_name, first_name;
-- 15. Какие клиенты записывались на тренировки и оформляли абонементы?
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name
FROM clients
INNER JOIN workout_bookings
    ON clients.client_id = workout_bookings.client_id

INTERSECT

SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name
FROM clients
INNER JOIN subscriptions
    ON clients.client_id = subscriptions.client_id

ORDER BY last_name, first_name;

