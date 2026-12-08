-- 11. Какие клиенты записывались как минимум на две разные тренировки?
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name
FROM clients
WHERE clients.client_id IN (
    SELECT client_id
    FROM workout_bookings
    GROUP BY client_id
    HAVING COUNT(DISTINCT workout_id) >= 2
)
ORDER BY clients.last_name, clients.first_name;
-- 2. Для каких тарифов есть более дешёвый тариф той же продолжительности?
SELECT
    membership_plans.plan_name,
    membership_plans.duration_days,
    membership_plans.price
FROM membership_plans
WHERE EXISTS (
    SELECT 1
    FROM membership_plans AS cheaper_plans
    WHERE cheaper_plans.duration_days = membership_plans.duration_days
      AND cheaper_plans.price < membership_plans.price
)
ORDER BY membership_plans.duration_days, membership_plans.price DESC;
--13. Какие тренировки длятся дольше средней продолжительности тренировок?
SELECT
    workout_name,
    workout_datetime,
    duration_minutes,
    (
        SELECT ROUND(AVG(duration_minutes), 2)
        FROM workouts
    ) AS average_duration
FROM workouts
WHERE duration_minutes > (
    SELECT AVG(duration_minutes)
    FROM workouts
)
ORDER BY duration_minutes DESC, workout_datetime;
-- 14.Как различаются цены тарифов с одинаковой продолжительностью?
WITH duration_stats AS (
    SELECT
        duration_days,
        COUNT(*) AS plans_count,
        MIN(price) AS min_price,
        MAX(price) AS max_price,
        ROUND(AVG(price), 2) AS average_price
    FROM membership_plans
    GROUP BY duration_days
)
SELECT
    duration_days,
    plans_count,
    min_price,
    max_price,
    average_price
FROM duration_stats
ORDER BY duration_days;
-- 15. Сколько занятий и записей приходится на каждое название тренировки?
WITH booking_counts AS (
    SELECT
        workout_id,
        COUNT(*) AS bookings_count
    FROM workout_bookings
    GROUP BY workout_id
)
SELECT
    workouts.workout_name,
    COUNT(workouts.workout_id) AS workouts_count,
    SUM(COALESCE(booking_counts.bookings_count, 0)) AS total_bookings,
    ROUND(AVG(COALESCE(booking_counts.bookings_count, 0)), 2)
        AS average_bookings
FROM workouts
LEFT JOIN booking_counts
    ON workouts.workout_id = booking_counts.workout_id
GROUP BY workouts.workout_name
ORDER BY total_bookings DESC, workouts.workout_name;
