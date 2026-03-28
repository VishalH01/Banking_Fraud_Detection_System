DELIMITER //

CREATE PROCEDURE sp_detect_fraud(IN txn_id BIGINT)
BEGIN
    DECLARE txn_amt DECIMAL(15,2);
    DECLARE dev_type VARCHAR(20);
    DECLARE risk DECIMAL(5,2);

    -- Fetch data
    SELECT t.amount, d.device_type
    INTO txn_amt, dev_type
    FROM Transactions t
    JOIN Devices d ON t.device_id = d.device_id
    WHERE t.transaction_id = txn_id;

    -- Calculate risk
    SET risk = fn_calculate_risk(txn_amt, dev_type);

    -- Insert alert if risky
    IF risk > 60 THEN
        INSERT INTO Fraud_Alerts(transaction_id, alert_type, risk_score)
        VALUES (txn_id, 'AUTO_DETECTION', risk);
    END IF;

END//

DELIMITER ;

CALL sp_detect_fraud(101);


DELIMITER //

CREATE PROCEDURE sp_scan_all_transactions()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE txn_id BIGINT;

    DECLARE cur CURSOR FOR
        SELECT transaction_id FROM Transactions;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO txn_id;
        IF done THEN
            LEAVE read_loop;
        END IF;

        CALL sp_detect_fraud(txn_id);

    END LOOP;

    CLOSE cur;
END//

DELIMITER ;

CALL sp_scan_all_transactions();