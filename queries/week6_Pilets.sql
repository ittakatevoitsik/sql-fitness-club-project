-- Запрос 6. Какие тарифные планы стоят дороже всех тарифов,
-- продолжительность которых не превышает 30 дней?
SELECT
    plan_name,
    duration_days,
    price
FROM membership_plans
WHERE price > ALL (
    SELECT price
    FROM membership_plans
    WHERE duration_days <= 30
)
ORDER BY price DESC;


-- Запрос 7. Какие клиенты совершили хотя бы один завершённый платеж?
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name
FROM clients
WHERE EXISTS (
    SELECT 1
    FROM subscriptions
    INNER JOIN payments
        ON subscriptions.subscription_id = payments.subscription_id
    WHERE subscriptions.client_id = clients.client_id
      AND payments.payment_status = 'completed'
)
ORDER BY clients.last_name;


-- Запрос 8. Какова средняя сумма платежа по каждому способу оплаты?
SELECT
    payment_stats.payment_method,
    payment_stats.average_amount
FROM (
    SELECT
        payment_method,
        AVG(amount) AS average_amount
    FROM payments
    GROUP BY payment_method
) AS payment_stats
ORDER BY payment_stats.average_amount DESC;


-- Запрос 9. Сколько активных и всего абонементов оформлено
-- по каждому тарифному плану?
WITH plan_stats AS (
    SELECT
        membership_plan_id,
        COUNT(subscription_id) AS total_subscriptions,
        COUNT(*) FILTER (
            WHERE subscription_status = 'active'
        ) AS active_subscriptions
    FROM subscriptions
    GROUP BY membership_plan_id
)
SELECT
    membership_plans.plan_name,
    COALESCE(plan_stats.total_subscriptions, 0) AS total_subscriptions,
    COALESCE(plan_stats.active_subscriptions, 0) AS active_subscriptions
FROM membership_plans
LEFT JOIN plan_stats
    ON membership_plans.membership_plan_id = plan_stats.membership_plan_id
ORDER BY total_subscriptions DESC;


-- Запрос 10. Какова общая сумма платежей и количество завершённых платежей
-- у каждого клиента?
WITH subscription_payment_stats AS (
    SELECT
        subscription_id,
        SUM(amount) FILTER (
    WHERE payment_status = 'completed'
) AS total_paid,
        COUNT(*) FILTER (
            WHERE payment_status = 'completed'
        ) AS completed_payments_count
    FROM payments
    GROUP BY subscription_id
)
SELECT
    clients.client_id,
    clients.first_name,
    clients.last_name,
    COUNT(DISTINCT subscriptions.subscription_id) AS subscriptions_count,
    COALESCE(SUM(subscription_payment_stats.total_paid), 0) AS total_paid,
    COALESCE(SUM(subscription_payment_stats.completed_payments_count), 0)
        AS completed_payments_count
FROM clients
LEFT JOIN subscriptions
    ON clients.client_id = subscriptions.client_id
LEFT JOIN subscription_payment_stats
    ON subscriptions.subscription_id = subscription_payment_stats.subscription_id
GROUP BY
    clients.client_id,
    clients.first_name,
    clients.last_name
ORDER BY total_paid DESC;
