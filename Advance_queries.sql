# Focus: CTEs, Window Functions, Fraud Detection

# 21. CTE – High-risk transactions (> avg)
WITH avg_amt AS (
    SELECT AVG(amount) AS avg_val FROM Transactions
)
SELECT t.*
FROM Transactions t, avg_amt
WHERE t.amount > avg_val;

# 22. Rank transactions per account
SELECT account_id, amount,
RANK() OVER (PARTITION BY account_id ORDER BY amount DESC) AS rank_txn
FROM Transactions;

# 23. Row Number (transaction sequence)
SELECT account_id, transaction_time,
ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY transaction_time) AS seq
FROM Transactions;

# 24. LAG – detect rapid transactions
SELECT account_id, transaction_time,
LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time) AS prev_time
FROM Transactions;

# 25. Time gap fraud detection (velocity attack)
SELECT account_id,
TIMESTAMPDIFF(SECOND,
    LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time),
    transaction_time
) AS time_gap
FROM Transactions
HAVING time_gap < 10;

# Detects bot-like rapid transactions

# 26. Top 3 transactions per account
SELECT *
FROM (
    SELECT account_id, amount,
    ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY amount DESC) rn
    FROM Transactions
) t
WHERE rn <= 3;

# 27. Fraud ring detection (shared IP)
SELECT ip_address, COUNT(DISTINCT customer_id) AS users
FROM Login_History
GROUP BY ip_address
HAVING users > 3;

# Detects mule networks

# 28. CTE – multi-device anomaly
WITH device_count AS (
    SELECT customer_id, COUNT(*) AS cnt
    FROM Devices
    GROUP BY customer_id
)
SELECT * FROM device_count
WHERE cnt > 3;

# 29. Account takeover detection
SELECT t.transaction_id, t.amount, d.device_type
FROM Transactions t
JOIN Devices d ON t.device_id = d.device_id
WHERE t.amount > 20000
AND d.device_type = 'UNKNOWN';

# 30. Recursive CTE (transaction chain simulation)
WITH RECURSIVE txn_chain AS (
    SELECT transaction_id, account_id, amount
    FROM Transactions
    WHERE amount > 10000

    UNION ALL

    SELECT t.transaction_id, t.account_id, t.amount
    FROM Transactions t
    JOIN txn_chain tc ON t.account_id = tc.account_id
)
SELECT * FROM txn_chain LIMIT 50;