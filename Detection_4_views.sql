-- 1. High-risk transactions (from investigation view)
SELECT *
FROM vw_fraud_investigation
WHERE risk_score > 70;

-- 2. High-value transactions (layered filtering)
SELECT *
FROM vw_high_value_txn
WHERE amount > 50000;

-- 3. Detect velocity fraud (rapid transactions)
SELECT *
FROM vw_velocity_fraud;

-- 4. Transactions from unknown devices
SELECT *
FROM vw_unknown_device_txn;

-- 5. High-value + unknown device (critical fraud)
SELECT *
FROM vw_fraud_investigation
WHERE device_type = 'UNKNOWN'
AND amount > 20000;

-- 6. Fraud alerts with transaction context
SELECT *
FROM vw_fraud_summary
WHERE risk_score > 60;

-- 7. Suspicious IP activity (fraud ring detection)
SELECT *
FROM vw_suspicious_ip;

-- 8. Customers with unusually high total balance (money laundering risk)
SELECT *
FROM vw_customer_summary
WHERE total_balance > 1000000;

-- 9. Accounts with high transaction volume (possible bot activity)
SELECT account_id, COUNT(*) AS txn_count
FROM vw_transaction_details
GROUP BY account_id
HAVING txn_count > 20;

-- 10. Daily spike in transactions
SELECT *
FROM vw_daily_txn_summary
WHERE total_txns > 100;

-- 11. Accounts using multiple devices (behavior anomaly)
SELECT account_id, COUNT(DISTINCT device_type) AS device_types
FROM vw_transaction_details
GROUP BY account_id
HAVING device_types > 2;

-- 12. Transactions with fraud alerts + high value
SELECT *
FROM vw_fraud_investigation
WHERE risk_score > 50
AND amount > 10000;

-- 13. Customers involved in multiple fraud alerts
SELECT name, COUNT(*) AS alert_count
FROM vw_fraud_investigation
WHERE risk_score > 60
GROUP BY name
HAVING alert_count > 2;

-- 14. Identify peak fraud days
SELECT DATE(transaction_time) AS fraud_date, COUNT(*) AS fraud_cases
FROM vw_fraud_investigation
WHERE risk_score > 70
GROUP BY fraud_date
ORDER BY fraud_cases DESC;

-- 15. Transactions linked to suspicious IPs
SELECT v.*
FROM vw_fraud_investigation v
JOIN vw_suspicious_ip s ON v.ip_address = s.ip_address;

-- 16. High-risk accounts (based on activity)
SELECT account_id, COUNT(*) AS risky_txns
FROM vw_fraud_investigation
WHERE risk_score > 60
GROUP BY account_id
HAVING risky_txns > 5;

-- 17. Customers using unknown devices frequently
SELECT name, COUNT(*) AS unknown_txn_count
FROM vw_fraud_investigation
WHERE device_type = 'UNKNOWN'
GROUP BY name
HAVING unknown_txn_count > 3;

-- 18. Combine velocity + high value fraud
SELECT v.*
FROM vw_velocity_fraud vf
JOIN vw_fraud_investigation v 
ON vf.account_id = v.account_id
WHERE v.amount > 10000;

-- 19. Identify accounts with abnormal device usage
SELECT account_id, COUNT(DISTINCT device_type) AS device_count
FROM vw_fraud_investigation
GROUP BY account_id
HAVING device_count > 3;

-- 20. Full fraud investigation dashboard query
SELECT 
    name,
    account_id,
    COUNT(transaction_id) AS total_txns,
    SUM(amount) AS total_amount,
    AVG(risk_score) AS avg_risk
FROM vw_fraud_investigation
GROUP BY name, account_id
HAVING avg_risk > 50;