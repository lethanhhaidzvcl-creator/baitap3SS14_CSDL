use rikkeiclinic_db;

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    -- Bắt lỗi SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống khi cấp phát thuốc';
    END;

    START TRANSACTION;

    -- Lấy tồn kho và giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE

        -- Trừ kho thuốc
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Cộng công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price),
            last_updated = NOW()
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END //

DELIMITER ;

CALL DispenseMedicine(1, 1, 10, @msg);
SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 1;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;

CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 2;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;