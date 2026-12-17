-- Запрос 1. Какова общая сумма завершённых платежей
-- конкретного клиента?
-- Функция принимает ID клиента и возвращает сумму
-- его платежей со статусом completed.

CREATE OR REPLACE FUNCTION get_client_total_paid(
    p_client_id INTEGER
)
RETURNS NUMERIC(10, 2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC(10, 2);
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM clients
        WHERE client_id = p_client_id
    ) THEN
        RAISE EXCEPTION 'Клиент с ID % не найден', p_client_id;
    END IF;

    SELECT COALESCE(SUM(payments.amount), 0)
    INTO v_total
    FROM subscriptions
    INNER JOIN payments
        ON subscriptions.subscription_id = payments.subscription_id
    WHERE subscriptions.client_id = p_client_id
      AND payments.payment_status = 'completed';

    RETURN v_total;
END;
$$;


-- Проверка функции:
SELECT get_client_total_paid(1);


-- Запрос 2. Как отменить запись клиента на тренировку?
-- Процедура меняет статус записи с booked на cancelled.
-- Отменить можно только существующую активную запись.

CREATE OR REPLACE PROCEDURE cancel_workout_booking(
    p_booking_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    SELECT booking_status
    INTO v_status
    FROM workout_bookings
    WHERE workout_booking_id = p_booking_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Запись с ID % не найдена', p_booking_id;
    END IF;

    IF v_status <> 'booked' THEN
        RAISE EXCEPTION 'Запись с ID % нельзя отменить: текущий статус %',
            p_booking_id, v_status;
    END IF;

    UPDATE workout_bookings
    SET booking_status = 'cancelled'
    WHERE workout_booking_id = p_booking_id;
END;
$$;


-- Проверка процедуры:
-- Сначала найдём запись, которую можно отменить.
SELECT workout_booking_id, client_id, workout_id, booking_status
FROM workout_bookings
WHERE booking_status = 'booked'
ORDER BY workout_booking_id
LIMIT 5;

-- Для проверки подставить ID одной из найденных записей (например, 3).
-- Выполнять отдельно, чтобы можно было отменить изменения:
-- BEGIN;
-- CALL cancel_workout_booking(3);
-- SELECT * FROM workout_bookings WHERE workout_booking_id = 3;
-- ROLLBACK;


-- Запрос 3. Как ускорить поиск платежей по статусу
-- с сортировкой по дате?
-- Составной индекс ускоряет фильтрацию по статусу
-- и упорядочивание результатов по дате.
-- Ускоряет запросы вида:
--   SELECT * FROM payments
--   WHERE payment_status = 'completed'
--   ORDER BY payment_date;
-- Индекс сразу отдаёт строки нужного статуса уже в порядке даты,
-- поэтому не нужно просматривать всю таблицу и сортировать результат.

CREATE INDEX IF NOT EXISTS idx_payments_status_date
ON payments (payment_status, payment_date);


-- Проверка индекса:
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'payments';