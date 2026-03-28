# Focus: Subqueries, multi-joins, date logic
-- 11. Customers with transactions above average
SELECT DISTINCT c.customer_id, c.name
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
JOIN Transactions t ON a.account_id = t.account_id
WHERE t.amount > (SELECT AVG(amount) FROM Transactions);

-- 12. Daily transaction volume
SELECT DATE(transaction_time) AS txn_date, COUNT(*) AS total_txn
FROM Transactions
GROUP BY txn_date;

-- 13. Accounts with no transactions in last 30 days
SELECT account_id
FROM Accounts
WHERE account_id NOT IN (
    SELECT account_id
    FROM Transactions
    WHERE transaction_time >= NOW() - INTERVAL 30 DAY
);

-- 14. Customer login + transaction join
SELECT c.name, l.ip_address, t.amount
FROM Customers c
JOIN Login_History l ON c.customer_id = l.customer_id
JOIN Transactions t ON t.device_id = l.device_id;

-- 15. Device used for highest transaction
SELECT device_id
FROM Transactions
ORDER BY amount DESC
LIMIT 1;

-- 16. Customers using multiple cities (anomaly)
SELECT city, COUNT(*) 
FROM Customers
GROUP BY city;

-- 17. Monthly transaction trend
SELECT MONTH(transaction_time) AS month, SUM(amount)
FROM Transactions
GROUP BY month;

-- 18. High frequency accounts (>10 txns)
SELECT account_id, COUNT(*) 
FROM Transactions
GROUP BY account_id
HAVING COUNT(*) > 10;

-- 19. Top 5 customers by balance
SELECT c.name, SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id
ORDER BY total_balance DESC
LIMIT 5;

-- 20. Suspicious IP (used by many users)
SELECT ip_address, COUNT(DISTINCT customer_id)
FROM Login_History
GROUP BY ip_address
HAVING COUNT(DISTINCT customer_id) > 5;