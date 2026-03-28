-- 1. Find duplicate customers by email
SELECT email, COUNT(*) 
FROM Customers
GROUP BY email
HAVING COUNT(*) > 1;

-- 2. Get second highest transaction amount
SELECT MAX(amount)
FROM Transactions
WHERE amount < (SELECT MAX(amount) FROM Transactions);

-- 3. Customers with no transactions
SELECT c.*
FROM Customers c
LEFT JOIN Accounts a ON c.customer_id = a.customer_id
LEFT JOIN Transactions t ON a.account_id = t.account_id
WHERE t.transaction_id IS NULL;

-- 4. Total balance per customer
SELECT customer_id, SUM(balance) AS total_balance
FROM Accounts
GROUP BY customer_id;

-- 5. Top 5 customers by balance
SELECT c.customer_id, c.name, SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id
ORDER BY total_balance DESC
LIMIT 5;

-- 6. Daily transaction count
SELECT DATE(transaction_time) AS txn_date, COUNT(*) AS total_txn
FROM Transactions
GROUP BY txn_date;

-- 7. Accounts with more than 10 transactions
SELECT account_id, COUNT(*) AS txn_count
FROM Transactions
GROUP BY account_id
HAVING COUNT(*) > 10;

-- 8. Transactions above average amount
SELECT *
FROM Transactions
WHERE amount > (SELECT AVG(amount) FROM Transactions);

-- 9. Customers using more than 2 devices
SELECT customer_id
FROM Devices
GROUP BY customer_id
HAVING COUNT(*) > 2;

-- 10. Latest transaction per account
SELECT *
FROM (
    SELECT t.*, 
    ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY transaction_time DESC) AS rn
    FROM Transactions t
) x
WHERE rn = 1;

-- 11. Rank transactions per account by amount
SELECT account_id, amount,
RANK() OVER (PARTITION BY account_id ORDER BY amount DESC) AS rnk
FROM Transactions;

-- 12. Detect velocity fraud (transactions within 10 seconds)
SELECT account_id,
TIMESTAMPDIFF(SECOND,
    LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
    transaction_time
) AS time_gap
FROM Transactions
HAVING time_gap < 10;

-- 13. Top 3 transactions per account
SELECT *
FROM (
    SELECT account_id, amount,
    ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY amount DESC) AS rn
    FROM Transactions
) t
WHERE rn <= 3;

-- 14. Find suspicious IPs used by multiple customers
SELECT ip_address, COUNT(DISTINCT customer_id) AS user_count
FROM Login_History
GROUP BY ip_address
HAVING COUNT(DISTINCT customer_id) > 3;

-- 15. Find accounts inactive for last 30 days
SELECT account_id
FROM Accounts
WHERE account_id NOT IN (
    SELECT account_id
    FROM Transactions
    WHERE transaction_time >= NOW() - INTERVAL 30 DAY
);

-- 16. Customers whose transaction is above their own average
SELECT t.*
FROM Transactions t
WHERE t.amount > (
    SELECT AVG(amount)
    FROM Transactions
    WHERE account_id = t.account_id
);

-- 17. CTE for high-value transactions
WITH high_txn AS (
    SELECT * FROM Transactions WHERE amount > 10000
)
SELECT * FROM high_txn;

-- 18. Find fraud alerts with highest risk per transaction
SELECT transaction_id, MAX(risk_score)
FROM Fraud_Alerts
GROUP BY transaction_id;

-- 19. Recursive CTE example (sequence generation)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10
)
SELECT * FROM seq;

-- 20. Join all tables for fraud investigation
SELECT c.name, a.account_id, t.transaction_id, t.amount, d.device_type, l.ip_address
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t ON a.account_id = t.account_id
JOIN Devices d ON t.device_id = d.device_id
LEFT JOIN Login_History l ON l.device_id = d.device_id;