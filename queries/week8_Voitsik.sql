-- доп задание: Перевести целое число от 1 до 3999 в строку с римской записью.
-- Для последовательного обхода римских обозначений используется курсор.

CREATE FUNCTION integer_to_roman(input_number INTEGER)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    remaining_number INTEGER := input_number;
    roman_result TEXT := '';
    current_denomination RECORD;

    roman_cursor CURSOR FOR
        SELECT
            denominations.number_value,
            denominations.roman_symbol
        FROM (
            VALUES
                (1000, 'M'),
                (900,  'CM'),
                (500,  'D'),
                (400,  'CD'),
                (100,  'C'),
                (90,   'XC'),
                (50,   'L'),
                (40,   'XL'),
                (10,   'X'),
                (9,    'IX'),
                (5,    'V'),
                (4,    'IV'),
                (1,    'I')
        ) AS denominations(number_value, roman_symbol)
        ORDER BY denominations.number_value DESC;
BEGIN
    IF input_number IS NULL
       OR input_number < 1
       OR input_number > 3999 THEN
        RAISE EXCEPTION 'Введите целое число от 1 до 3999';
    END IF;

    OPEN roman_cursor;

    LOOP
        FETCH roman_cursor INTO current_denomination;

        EXIT WHEN NOT FOUND;

        WHILE remaining_number >= current_denomination.number_value LOOP
            roman_result := roman_result || current_denomination.roman_symbol;

            remaining_number :=
                remaining_number - current_denomination.number_value;
        END LOOP;
    END LOOP;

    CLOSE roman_cursor;

    RETURN roman_result;
END;
$$;
-- Проверить перевод нескольких чисел в римскую запись.

SELECT
    test_numbers.number_value,
    integer_to_roman(test_numbers.number_value) AS roman_number
FROM (
    VALUES (1), (4), (9), (58), (1994), (3749), (3999)
) AS test_numbers(number_value);
-- Процедура: отметить как истёкшие активные абонементы,
-- дата окончания которых раньше переданной даты.

CREATE PROCEDURE week08_expire_subscriptions(check_date DATE)
LANGUAGE plpgsql
AS $$
DECLARE
    updated_count INTEGER;
BEGIN
    IF check_date IS NULL THEN
        RAISE EXCEPTION 'Необходимо указать дату проверки';
    END IF;

    UPDATE subscriptions
    SET subscription_status = 'expired'
    WHERE subscription_status = 'active'
      AND end_date < check_date;

    GET DIAGNOSTICS updated_count = ROW_COUNT;

    RAISE NOTICE 'Обновлено абонементов: %', updated_count;
END;
$$;

-- Проверить статусы четырёх абонементов до и после вызова процедуры.

SELECT
    clients.email,
    subscriptions.subscription_id,
    subscriptions.end_date,
    subscriptions.subscription_status
FROM subscriptions
JOIN clients
    ON subscriptions.client_id = clients.client_id
WHERE clients.email IN (
    'anna.ivanova1@example.com',
    'maria.petrova2@example.com',
    'michael.davis13@example.com',
    'david.garcia14@example.com'
)
ORDER BY clients.email;

-- Проверка процедуры: выполнять только в режиме Manual commit,
-- затем нажать Rollback в DBeaver.
-- CALL week08_expire_subscriptions(DATE '2026-07-01');

-- Индекс: Создать индекс для поиска тренировок тренера по дате.

CREATE INDEX week08_idx_workouts_trainer_datetime
ON workouts (trainer_id, workout_datetime);
-- Показать тренировки выбранного тренера за ноябрь 2026 года.

SELECT
    workout_id,
    trainer_id,
    workout_name,
    workout_datetime,
    gym_room
FROM workouts
WHERE trainer_id = (
    SELECT trainer_id
    FROM trainers
    WHERE email = 'trainer01.thomas@example.com'
)
AND workout_datetime >= TIMESTAMP '2026-11-01 00:00:00'
AND workout_datetime < TIMESTAMP '2026-12-01 00:00:00'
ORDER BY workout_datetime;

-- Триггерная функция: удалить пробелы по краям названия зала.

CREATE FUNCTION week08_trim_workout_room()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.gym_room := btrim(NEW.gym_room);

    RETURN NEW;
END;
$$;

-- Триггер: очищать название зала перед добавлением тренировки
-- или изменением столбца gym_room.

CREATE TRIGGER week08_trg_trim_workout_room
BEFORE INSERT OR UPDATE OF gym_room
ON workouts
FOR EACH ROW
EXECUTE FUNCTION week08_trim_workout_room();
-- Посмотреть название зала первой тренировки перед проверкой.

SELECT
    workout_id,
    quote_literal(gym_room) AS gym_room,
    length(gym_room) AS room_length
FROM workouts
WHERE workout_id = (
    SELECT MIN(workout_id)
    FROM workouts
);
-- Проверить триггер: попытаться добавить пробелы по краям названия зала.

UPDATE workouts
SET gym_room = '   ' || gym_room || '   '
WHERE workout_id = (
    SELECT MIN(workout_id)
    FROM workouts
)
RETURNING
    workout_id,
    quote_literal(gym_room) AS gym_room,
    length(gym_room) AS room_length;