-- 1. Find duplicate emails
SELECT email, COUNT(*) FROM Customers GROUP BY email HAVING COUNT(*) > 1;

-- 2. Second highest transaction
SELECT MAX(amount) FROM Transactions WHERE amount < (SELECT MAX(amount) FROM Transactions);

-- 3. Third highest transaction using LIMIT
SELECT DISTINCT amount FROM Transactions ORDER BY amount DESC LIMIT 1 OFFSET 2;

-- 4. Customers with no accounts
SELECT * FROM Customers c LEFT JOIN Accounts a ON c.customer_id = a.customer_id WHERE a.account_id IS NULL;

-- 5. Customers with no transactions
SELECT DISTINCT c.* FROM Customers c LEFT JOIN Accounts a ON c.customer_id=a.customer_id LEFT JOIN Transactions t ON a.account_id=t.account_id WHERE t.transaction_id IS NULL;

-- 6. Total balance per customer
SELECT customer_id, SUM(balance) FROM Accounts GROUP BY customer_id;

-- 7. Top 10 highest transactions
SELECT * FROM Transactions ORDER BY amount DESC LIMIT 10;

-- 8. Count transactions per day
SELECT DATE(transaction_time), COUNT(*) FROM Transactions GROUP BY DATE(transaction_time);

-- 9. Average transaction per account
SELECT account_id, AVG(amount) FROM Transactions GROUP BY account_id;

-- 10. Accounts with > 20 transactions
SELECT account_id, COUNT(*) FROM Transactions GROUP BY account_id HAVING COUNT(*) > 20;

-- 11. Highest transaction per account
SELECT account_id, MAX(amount) FROM Transactions GROUP BY account_id;

-- 12. Latest transaction per account
SELECT * FROM (
  SELECT t.*, ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY transaction_time DESC) rn FROM Transactions t
) x WHERE rn = 1;

-- 13. Rank transactions per account
SELECT account_id, amount, RANK() OVER (PARTITION BY account_id ORDER BY amount DESC) FROM Transactions;

-- 14. Dense rank transactions
SELECT account_id, amount, DENSE_RANK() OVER (PARTITION BY account_id ORDER BY amount DESC) FROM Transactions;

-- 15. Row number for transactions
SELECT account_id, ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY transaction_time) FROM Transactions;

-- 16. Running total per account
SELECT account_id, transaction_time,
SUM(amount) OVER (PARTITION BY account_id ORDER BY transaction_time) FROM Transactions;

-- 17. Moving average (last 3 transactions)
SELECT account_id, amount,
AVG(amount) OVER (PARTITION BY account_id ORDER BY transaction_time ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
FROM Transactions;

-- 18. LAG previous transaction
SELECT account_id, transaction_time,
LAG(amount) OVER (PARTITION BY account_id ORDER BY transaction_time)
FROM Transactions;

-- 19. LEAD next transaction
SELECT account_id, transaction_time,
LEAD(amount) OVER (PARTITION BY account_id ORDER BY transaction_time)
FROM Transactions;

-- 20. Time gap between transactions
SELECT account_id,
TIMESTAMPDIFF(SECOND,
LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
transaction_time)
FROM Transactions;

-- 21. Velocity fraud (< 10 sec)
SELECT * FROM (
  SELECT account_id,
  TIMESTAMPDIFF(SECOND,
  LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
  transaction_time) gap
  FROM Transactions
) x WHERE gap < 10;

-- 22. Top 3 transactions per account
SELECT * FROM (
  SELECT account_id, amount,
  ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY amount DESC) rn
  FROM Transactions
) t WHERE rn <= 3;

-- 23. Customers with >2 devices
SELECT customer_id FROM Devices GROUP BY customer_id HAVING COUNT(*) > 2;

-- 24. Shared IP by multiple users
SELECT ip_address, COUNT(DISTINCT customer_id) FROM Login_History GROUP BY ip_address HAVING COUNT(DISTINCT customer_id) > 3;

-- 25. Most used device
SELECT device_id, COUNT(*) FROM Transactions GROUP BY device_id ORDER BY COUNT(*) DESC LIMIT 1;

-- 26. Accounts inactive 30 days
SELECT account_id FROM Accounts WHERE account_id NOT IN (
  SELECT account_id FROM Transactions WHERE transaction_time > NOW() - INTERVAL 30 DAY
);

-- 27. Transactions above account average
SELECT * FROM Transactions t WHERE amount > (
  SELECT AVG(amount) FROM Transactions WHERE account_id = t.account_id
);

-- 28. CTE high-value transactions
WITH high_txn AS (SELECT * FROM Transactions WHERE amount > 10000)
SELECT * FROM high_txn;

-- 29. CTE customer balances
WITH cust_bal AS (
  SELECT customer_id, SUM(balance) total FROM Accounts GROUP BY customer_id
)
SELECT * FROM cust_bal WHERE total > 100000;

-- 30. Join all tables
SELECT c.name, a.account_id, t.amount, d.device_type, l.ip_address
FROM Customers c
JOIN Accounts a ON c.customer_id=a.customer_id
JOIN Transactions t ON a.account_id=t.account_id
JOIN Devices d ON t.device_id=d.device_id
LEFT JOIN Login_History l ON l.device_id=d.device_id;

-- 31. Find duplicate device usage patterns (same IP + device)
SELECT ip_address, device_id, COUNT(*) FROM Login_History GROUP BY ip_address, device_id HAVING COUNT(*) > 5;

-- 32. Highest risk alert per transaction
SELECT transaction_id, MAX(risk_score) FROM Fraud_Alerts GROUP BY transaction_id;

-- 33. Count alerts per type
SELECT alert_type, COUNT(*) FROM Fraud_Alerts GROUP BY alert_type;

-- 34. Percentage of failed logins
SELECT (SUM(status='FAILED')/COUNT(*))*100 FROM Login_History;

-- 35. Find accounts with only debit transactions
SELECT account_id FROM Transactions GROUP BY account_id HAVING SUM(transaction_type='CREDIT') = 0;

-- 36. Find accounts with both debit & credit
SELECT account_id FROM Transactions GROUP BY account_id HAVING COUNT(DISTINCT transaction_type)=2;

-- 37. Monthly transaction growth
SELECT MONTH(transaction_time), COUNT(*) FROM Transactions GROUP BY MONTH(transaction_time);

-- 38. Top city by customers
SELECT city, COUNT(*) FROM Customers GROUP BY city ORDER BY COUNT(*) DESC LIMIT 1;

-- 39. Customer with highest transactions
SELECT customer_id, COUNT(*) FROM Accounts a JOIN Transactions t ON a.account_id=t.account_id GROUP BY customer_id ORDER BY COUNT(*) DESC LIMIT 1;

-- 40. Find accounts with sudden spike (current > 2x previous)
SELECT * FROM (
  SELECT account_id, amount,
  LAG(amount) OVER (PARTITION BY account_id ORDER BY transaction_time) prev_amt
  FROM Transactions
) x WHERE amount > 2 * prev_amt;

-- 42. Top 5% transactions
SELECT * FROM (
  SELECT *, NTILE(20) OVER (ORDER BY amount DESC) bucket FROM Transactions
) x WHERE bucket = 1;

-- 43. Find gaps in transaction IDs
SELECT t1.transaction_id+1 missing
FROM Transactions t1
LEFT JOIN Transactions t2 ON t1.transaction_id+1 = t2.transaction_id
WHERE t2.transaction_id IS NULL;

-- 44. Detect repeated exact transactions
SELECT account_id, amount, COUNT(*) FROM Transactions GROUP BY account_id, amount HAVING COUNT(*) > 3;

-- 45. Find customers with multiple bank accounts
SELECT customer_id FROM Accounts GROUP BY customer_id HAVING COUNT(DISTINCT bank_name) > 1;

-- 46. Rank customers by total transaction amount
SELECT customer_id, SUM(amount),
RANK() OVER (ORDER BY SUM(amount) DESC)
FROM Accounts a JOIN Transactions t ON a.account_id=t.account_id
GROUP BY customer_id;

-- 47. Detect fraud using unknown devices
SELECT t.* FROM Transactions t JOIN Devices d ON t.device_id=d.device_id WHERE d.device_type='UNKNOWN';

-- 48. Detect account takeover (new device + high amount)
SELECT t.* FROM Transactions t JOIN Devices d ON t.device_id=d.device_id WHERE d.device_type='UNKNOWN' AND t.amount > 20000;

-- 49. Recursive CTE example
WITH RECURSIVE seq AS (
  SELECT 1 n
  UNION ALL
  SELECT n+1 FROM seq WHERE n<20
)
SELECT * FROM seq;

-- 50. Find peak transaction hour
SELECT HOUR(transaction_time), COUNT(*) FROM Transactions GROUP BY HOUR(transaction_time) ORDER BY COUNT(*) DESC LIMIT 1;