-- 1. Transactions significantly above account average (anomaly)
SELECT *
FROM Transactions t
WHERE amount > (
    SELECT AVG(amount)
    FROM Transactions
    WHERE account_id = t.account_id
);

-- 2. High-value transactions (> 10000)
SELECT *
FROM Transactions
WHERE amount > 10000;

-- 3. Velocity fraud (transactions within 10 seconds)
SELECT *
FROM (
    SELECT account_id, transaction_time,
    TIMESTAMPDIFF(SECOND,
        LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
        transaction_time) AS time_gap
    FROM Transactions
) x
WHERE time_gap < 10;

-- 4. Multiple transactions in same minute
SELECT account_id, DATE_FORMAT(transaction_time, '%Y-%m-%d %H:%i') AS minute_slot, COUNT(*)
FROM Transactions
GROUP BY account_id, minute_slot
HAVING COUNT(*) > 3;

-- 5. Sudden spike (transaction > 2x previous)
SELECT *
FROM (
    SELECT account_id, amount,
    LAG(amount) OVER (PARTITION BY account_id ORDER BY transaction_time) AS prev_amt
    FROM Transactions
) x
WHERE amount > 2 * prev_amt;

-- 6. Transactions from unknown devices
SELECT t.*
FROM Transactions t
JOIN Devices d ON t.device_id = d.device_id
WHERE d.device_type = 'UNKNOWN';

-- 7. High-value transaction from unknown device
SELECT t.*
FROM Transactions t
JOIN Devices d ON t.device_id = d.device_id
WHERE d.device_type = 'UNKNOWN'
AND t.amount > 20000;

-- 8. Shared IP across multiple customers (fraud ring)
SELECT ip_address, COUNT(DISTINCT customer_id) AS users
FROM Login_History
GROUP BY ip_address
HAVING users > 3;

-- 9. Same device used by multiple customers
# SELECT device_id, COUNT(DISTINCT customer_id)
# FROM Devices
# GROUP BY device_id
# HAVING COUNT(DISTINCT customer_id) > 1;

-- 10. Multiple failed logins before success
SELECT customer_id, COUNT(*) AS failed_attempts
FROM Login_History
WHERE status = 'FAILED'
GROUP BY customer_id
HAVING COUNT(*) > 5;

-- 11. Login from different IPs within short time
# SELECT customer_id,
# TIMESTAMPDIFF(MINUTE,
#     LAG(login_time) OVER (PARTITION BY customer_id ORDER BY login_time),
#     login_time) AS gap
# FROM Login_History
# HAVING gap < 5;

-- 12. Dormant account suddenly active
SELECT account_id
FROM Transactions
GROUP BY account_id
HAVING MIN(transaction_time) < NOW() - INTERVAL 60 DAY;

-- 13. Repeated identical transactions (possible bot)
SELECT account_id, amount, COUNT(*)
FROM Transactions
GROUP BY account_id, amount
HAVING COUNT(*) > 5;

-- 14. Accounts doing only debit transactions
SELECT account_id
FROM Transactions
GROUP BY account_id
HAVING SUM(transaction_type = 'CREDIT') = 0;

-- 15. High transaction frequency (>20 per day)
SELECT account_id, DATE(transaction_time), COUNT(*)
FROM Transactions
GROUP BY account_id, DATE(transaction_time)
HAVING COUNT(*) > 20;

-- 16. Transactions during unusual hours (midnight fraud)
SELECT *
FROM Transactions
WHERE HOUR(transaction_time) BETWEEN 0 AND 4;

-- 17. Customers with unusually high number of devices
SELECT customer_id, COUNT(*) AS device_count
FROM Devices
GROUP BY customer_id
HAVING device_count > 3;

-- 18. Multiple accounts under same customer with high activity
SELECT a.customer_id, COUNT(DISTINCT a.account_id)
FROM Accounts a
JOIN Transactions t ON a.account_id = t.account_id
GROUP BY a.customer_id
HAVING COUNT(DISTINCT a.account_id) > 2;

-- 19. Top 1% highest transactions (extreme anomaly)
SELECT *
FROM (
    SELECT *, NTILE(100) OVER (ORDER BY amount DESC) AS bucket
    FROM Transactions
) x
WHERE bucket = 1;

-- 20. Transactions linked to existing fraud alerts (investigation join)
SELECT t.*, f.alert_type, f.risk_score
FROM Transactions t
JOIN Fraud_Alerts f ON t.transaction_id = f.transaction_id;