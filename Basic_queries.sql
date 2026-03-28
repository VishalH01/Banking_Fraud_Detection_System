# Focus: SELECT, WHERE, JOIN, GROUP BY
-- 1. All customers from Mumbai
SELECT * 
FROM Customers 
WHERE city = 'Mumbai';

-- 2. Total balance per customer
SELECT customer_id, SUM(balance) AS total_balance
FROM Accounts
GROUP BY customer_id;

-- 3. Transactions above ₹10,000
SELECT * 
FROM Transactions
WHERE amount > 10000;

-- 4. Customer + Account details
SELECT c.name, a.account_id, a.balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id;

-- 5. Total debit per account
SELECT account_id, SUM(amount) AS total_debit
FROM Transactions
WHERE transaction_type = 'DEBIT'
GROUP BY account_id;

-- 6. Count of devices per customer
SELECT customer_id, COUNT(*) AS device_count
FROM Devices
GROUP BY customer_id;

-- 7. Latest 5 transactions
SELECT * 
FROM Transactions
ORDER BY transaction_time DESC
LIMIT 5;

-- 8. Failed logins
SELECT * 
FROM Login_History
WHERE status = 'FAILED';

-- 9. Customers with more than 2 accounts
SELECT customer_id
FROM Accounts
GROUP BY customer_id
HAVING COUNT(*) > 2;

-- 10. Average transaction amount
SELECT AVG(amount) AS avg_txn
FROM Transactions;