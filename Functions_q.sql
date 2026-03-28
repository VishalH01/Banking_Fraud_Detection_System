DELIMITER //

CREATE FUNCTION fn_calculate_risk(
    txn_amount DECIMAL(15,2),
    device_type VARCHAR(20)
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    DECLARE risk DECIMAL(5,2);

    SET risk = (txn_amount / 10000) * 50;

    IF device_type = 'UNKNOWN' THEN
        SET risk = risk + 30;
    END IF;

    RETURN LEAST(risk, 100);
END//

DELIMITER ;

-- Use in SELECT
SELECT transaction_id, amount,
fn_calculate_risk(amount, 'MOBILE') AS risk_score
FROM Transactions;



DELIMITER //

CREATE FUNCTION fn_mask_aadhaar(aadhaar VARCHAR(12))
RETURNS VARCHAR(12)
DETERMINISTIC
BEGIN
    RETURN CONCAT('XXXX-XXXX-', RIGHT(aadhaar,4));
END//

DELIMITER ;

SELECT name, fn_mask_aadhaar(aadhaar)
FROM Customers;