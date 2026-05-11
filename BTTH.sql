USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_total_amount DECIMAL(18,2);

    START TRANSACTION;
    SELECT stock, price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id;

    IF p_quantity > v_stock THEN
        ROLLBACK;
        SET p_message = 'Thất bại: Kho không đủ sản phẩm';
    ELSE
        SELECT balance, status
        INTO v_balance, v_status
        FROM Wallets
        WHERE patient_id = p_patient_id;
        
        IF v_status = 'Inactive' THEN
            ROLLBACK;
            SET p_message = 'Thất bại: Ví đang bị khóa';
        ELSE
            SET v_total_amount = p_quantity * v_price;
            IF v_total_amount > v_balance THEN
                ROLLBACK;
                SET p_message = 'Thất bại: Số dư ví không đủ';
            ELSE
                UPDATE Products
                SET stock = stock - p_quantity
                WHERE product_id = p_product_id;

                UPDATE Wallets
                SET balance = balance - v_total_amount
                WHERE patient_id = p_patient_id;

                COMMIT;

                SET p_message = 'Thành công: Đã xử lý đơn hàng';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;