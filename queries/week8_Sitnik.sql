-- Запрос №1. Создание функции для расчёта общей суммы платежей по абонементу

CREATE OR REPLACE FUNCTION get_subscription_total(
    p_subscription_id INTEGER
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    total_amount NUMERIC;
BEGIN
    SELECT COALESCE(SUM(amount), 0)
    INTO total_amount
    FROM payments
    WHERE subscription_id = p_subscription_id;

    RETURN total_amount;
END;
$$;
--проверка функции 1
SELECT get_subscription_total(1);

-- Запрос №2. Создание процедуры для увеличения стоимости тарифного плана

CREATE OR REPLACE PROCEDURE increase_plan_price(
    p_plan_id INTEGER,
    p_increase NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_increase <= 0 THEN
        RAISE EXCEPTION 'Размер увеличения цены должен быть положительным';
    END IF;

    UPDATE membership_plans
    SET price = price + p_increase
    WHERE membership_plan_id = p_plan_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Тарифный план с указанным идентификатором не найден';
    END IF;
END;
$$;

--проверка
SELECT
    membership_plan_id,
    plan_name,
    price
FROM membership_plans;

CALL increase_plan_price(1, 10);

-- Запрос №3. Создание триггерной функции для проверки вместимости тренировки

CREATE OR REPLACE FUNCTION check_workout_capacity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_capacity INTEGER;
    v_bookings INTEGER;
BEGIN
    SELECT max_participants
    INTO v_capacity
    FROM workouts
    WHERE workout_id = NEW.workout_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Тренировка с указанным идентификатором не найдена';
    END IF;

    IF TG_OP = 'INSERT' THEN
        SELECT COUNT(*)
        INTO v_bookings
        FROM workout_bookings
        WHERE workout_id = NEW.workout_id;
    ELSE
        SELECT COUNT(*)
        INTO v_bookings
        FROM workout_bookings
        WHERE workout_id = NEW.workout_id
          AND workout_booking_id <> OLD.workout_booking_id;
    END IF;

    IF v_bookings >= v_capacity THEN
        RAISE EXCEPTION 'Превышено максимальное количество участников тренировки';
    END IF;

    RETURN NEW;
END;
$$;

-- Запрос №4. Создание триггера для проверки вместимости при добавлении записи

CREATE TRIGGER trg_check_capacity_insert
BEFORE INSERT ON workout_bookings
FOR EACH ROW
EXECUTE FUNCTION check_workout_capacity();
-- Запрос №5. Создание триггера для проверки вместимости при изменении записи

CREATE TRIGGER trg_check_capacity_update
BEFORE UPDATE OF workout_id ON workout_bookings
FOR EACH ROW
EXECUTE FUNCTION check_workout_capacity();

-- Запрос №6. Создание индекса для ускорения поиска записей по идентификатору тренировки

CREATE INDEX idx_workout_bookings_workout_id
ON workout_bookings(workout_id);