/* 1. Customer Account Summary View
-> Single place to see customer + total balance */

CREATE VIEW vw_customer_summary AS
SELECT 
    c.customer_id,
    c.name,
    c.city,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_balance
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id;

/* 2. Transaction Details View
-> Joins all key tables for investigation */
CREATE VIEW vw_transaction_details AS
SELECT 
    t.transaction_id,
    c.name,
    a.account_id,
    t.amount,
    t.transaction_type,
    t.transaction_time,
    d.device_type
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
JOIN Devices d ON t.device_id = d.device_id;

/* 3. High-Value Transactions View */
CREATE VIEW vw_high_value_txn AS
SELECT *
FROM Transactions
WHERE amount > 10000;

/* 4. Velocity Fraud View */
CREATE VIEW vw_velocity_fraud AS
SELECT *
FROM (
    SELECT account_id, transaction_time,
    TIMESTAMPDIFF(SECOND,
        LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
        transaction_time) AS gap
    FROM Transactions
) x
WHERE gap < 10;

/* 5. Suspicious IP Activity View */
CREATE VIEW vw_suspicious_ip AS
SELECT ip_address, COUNT(DISTINCT customer_id) AS users
FROM Login_History
GROUP BY ip_address
HAVING users > 3;

/* 6. Unknown Device Transactions View */
CREATE VIEW vw_unknown_device_txn AS
SELECT t.*
FROM Transactions t
JOIN Devices d ON t.device_id = d.device_id
WHERE d.device_type = 'UNKNOWN';

/* 7. Fraud Alerts Summary View */
CREATE VIEW vw_fraud_summary AS
SELECT 
    f.transaction_id,
    f.alert_type,
    f.risk_score,
    t.amount,
    t.transaction_time
FROM Fraud_Alerts f
JOIN Transactions t ON f.transaction_id = t.transaction_id;

/* 8. Daily Transaction Summary View */
CREATE VIEW vw_daily_txn_summary AS
SELECT 
    DATE(transaction_time) AS txn_date,
    COUNT(*) AS total_txns,
    SUM(amount) AS total_amount
FROM Transactions
GROUP BY txn_date;

/* 9. Account Risk Profile View */
CREATE VIEW vw_account_risk AS
SELECT 
    a.account_id,
    COUNT(t.transaction_id) AS total_txns,
    SUM(t.amount) AS total_amount,
    COUNT(DISTINCT d.device_id) AS device_count
FROM Accounts a
JOIN Transactions t ON a.account_id = t.account_id
JOIN Devices d ON t.device_id = d.device_id
GROUP BY a.account_id;

/* 10. Fraud Investigation */
CREATE VIEW vw_fraud_investigation AS
SELECT 
    c.name,
    a.account_id,
    t.transaction_id,
    t.amount,
    t.transaction_time,
    d.device_type,
    l.ip_address,
    f.risk_score
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
JOIN Devices d ON t.device_id = d.device_id
LEFT JOIN Login_History l ON l.device_id = d.device_id
LEFT JOIN Fraud_Alerts f ON t.transaction_id = f.transaction_id;


-- Simple select
SELECT * FROM vw_customer_summary;

-- Fraud investigation
SELECT * FROM vw_fraud_investigation
WHERE risk_score > 70;

-- Filter high-value fraud
SELECT * FROM vw_high_value_txn
WHERE amount > 50000;