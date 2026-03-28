DELIMITER $$

CREATE TRIGGER trg_auto_fraud
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    IF NEW.amount > 10000 THEN
        INSERT INTO Fraud_Alerts(transaction_id, alert_type, risk_score)
        VALUES (NEW.transaction_id, 'HIGH_AMOUNT', 85);
    END IF;
END$$

DELIMITER ;

-- Insert transaction
INSERT INTO Transactions(account_id, device_id, amount, transaction_type)
VALUES (1, 2, 20000, 'DEBIT');

-- Automatically creates fraud alert