-- 11. Сколько абонементов относится к каждому статусу?
SELECT
    subscription_status,
    COUNT(*) AS subscriptions_count
FROM subscriptions
GROUP BY subscription_status
ORDER BY subscriptions_count DESC;
--12. Каковы общая и средняя продолжительность тарифов для каждой цены?
SELECT
    price,
    COUNT(*) AS plans_count,
    SUM(duration_days) AS total_duration_days,
    ROUND(AVG(duration_days), 2) AS average_duration_days
FROM membership_plans
GROUP BY price
ORDER BY price;
--13. У каких клиентов есть не менее двух записей
-- на тренировки с одинаковым статусом?
SELECT
    client_id,
    booking_status,
    COUNT(*) AS bookings_count
FROM workout_bookings
GROUP BY client_id, booking_status
HAVING COUNT(*) >= 2
ORDER BY bookings_count DESC;
-- 14. Каковы самая ранняя и самая поздняя даты начала
-- абонементов каждого статуса?
SELECT
    subscription_status,
    MIN(start_date) AS earliest_start,
    MAX(start_date) AS latest_start
FROM subscriptions
WHERE end_date >= start_date
GROUP BY subscription_status
ORDER BY earliest_start;
-- 15. Сколько тренеров относится к каждой специализации?
SELECT
    specialization,
    COUNT(*) AS trainers_count
FROM trainers
GROUP BY specialization
ORDER BY trainers_count DESC;