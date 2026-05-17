CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    doctor_id INT NOT NULL,
    patient_name VARCHAR(100),
    appointment_time DATETIME,
    status VARCHAR(20)
);

INSERT INTO Appointments VALUES
(1, 101, 'Nguyen Van A', '2026-06-01 09:00:00', 'Pending'),
(2, 101, 'Tran Thi B', '2026-06-01 10:00:00', 'Cancelled');

DROP TRIGGER IF EXISTS trg_check_double_booking_insert;
DROP TRIGGER IF EXISTS trg_check_double_booking_update;

DELIMITER //

CREATE TRIGGER trg_check_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END //

CREATE TRIGGER trg_check_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled'
        AND appointment_id <> OLD.appointment_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END //

DELIMITER ;

-- Test 1: Khung giờ trống -> Thành công
INSERT INTO Appointments VALUES
(3, 101, 'Le Van C', '2026-06-01 11:00:00', 'Pending');

-- Test 2: Trùng lịch với ca Pending -> Bị chặn
INSERT INTO Appointments VALUES
(4, 101, 'Pham Van D', '2026-06-01 09:00:00', 'Pending');

-- Test 3: Trùng lịch với ca Cancelled -> Thành công
INSERT INTO Appointments VALUES
(5, 101, 'Hoang Van E', '2026-06-01 10:00:00', 'Pending');

-- Test 4: Update trạng thái chính nó -> Thành công
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

SELECT * FROM Appointments;