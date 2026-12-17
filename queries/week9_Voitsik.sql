-- Создать роль сотрудника записи на тренировки.
-- NOLOGIN означает, что напрямую подключиться под этой ролью нельзя.

CREATE ROLE fitness_receptionist_voitsik NOLOGIN;


-- Разрешить роли обращаться к объектам схемы public.

GRANT USAGE ON SCHEMA public
TO fitness_receptionist_voitsik;


-- Разрешить просматривать клиентов, тренировки и записи.

GRANT SELECT ON clients, workouts, workout_bookings
TO fitness_receptionist_voitsik;


-- Разрешить изменять только статус записи на тренировку.

GRANT UPDATE (booking_status)
ON workout_bookings
TO fitness_receptionist_voitsik;


-- Отозвать право удаления записей, выданное непосредственно роли.

REVOKE DELETE ON workout_bookings
FROM fitness_receptionist_voitsik;

-- Переключиться на роль сотрудника записи.

SET ROLE fitness_receptionist_voitsik;


-- Проверить, от имени какой роли выполняются запросы.

SELECT current_user, session_user;


-- Проверить, что роль может просматривать записи.

SELECT
    workout_booking_id,
    client_id,
    workout_id,
    booking_status
FROM workout_bookings
ORDER BY workout_booking_id
LIMIT 5;


-- Проверить право изменения статуса одной записи.
-- Записываем то же значение; после проверки выполним Rollback.

UPDATE workout_bookings
SET booking_status = booking_status
WHERE workout_booking_id = (
    SELECT MIN(workout_booking_id)
    FROM workout_bookings
)
RETURNING workout_booking_id, booking_status;


-- Проверить, есть ли у роли право удалять записи.
-- Ожидаемый результат: false.

SELECT has_table_privilege(
    current_user,
    'public.workout_bookings',
    'DELETE'
) AS can_delete;


-- Вернуться к исходному пользователю.

RESET ROLE;