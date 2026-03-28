CREATE SCHEMA banking_fraud_detection_project;
USE banking_fraud_detection_project;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    city VARCHAR(50) NOT NULL,
    pan VARCHAR(10) NOT NULL UNIQUE,
    aadhaar VARCHAR(12) NOT NULL UNIQUE,
    upi_id VARCHAR(50) UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    -- Format constraints (MySQL 8+)
    CHECK (pan REGEXP '^[A-Z]{5}[0-9]{4}[A-Z]$'),
    CHECK (aadhaar REGEXP '^[0-9]{12}$')
);

CREATE TABLE Accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    balance DECIMAL(15,2) NOT NULL,
    account_type ENUM('SAVINGS','CURRENT') NOT NULL,
    bank_name VARCHAR(50) NOT NULL,
    ifsc_code VARCHAR(15) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
        ON DELETE CASCADE,
    CHECK (balance >= 0),
    CHECK (ifsc_code REGEXP '^[A-Z]{4}0[0-9]{6}$')
);

CREATE TABLE Devices (
    device_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    device_fingerprint VARCHAR(255) NOT NULL UNIQUE,
    device_type ENUM('MOBILE','LAPTOP','TABLET','UNKNOWN'),
    registered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
        ON DELETE CASCADE
);

CREATE TABLE Transactions (
    transaction_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    device_id INT NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    transaction_type ENUM('DEBIT','CREDIT') NOT NULL,
    transaction_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('SUCCESS','FAILED','PENDING') DEFAULT 'SUCCESS',
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
        ON DELETE CASCADE,
    FOREIGN KEY (device_id) REFERENCES Devices(device_id)
        ON DELETE CASCADE,
    CHECK (amount > 0)
);

CREATE TABLE Login_History (
    login_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    device_id INT NOT NULL,
    login_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45) NOT NULL,
    status ENUM('SUCCESS','FAILED') NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
        ON DELETE CASCADE,
    FOREIGN KEY (device_id) REFERENCES Devices(device_id)
        ON DELETE CASCADE
);

CREATE TABLE Fraud_Alerts (
    alert_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    transaction_id BIGINT NOT NULL,
    alert_type VARCHAR(100) NOT NULL,
    risk_score DECIMAL(5,2) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
        ON DELETE CASCADE,
    CHECK (risk_score BETWEEN 0 AND 100)
);

-- Transaction optimization
CREATE INDEX idx_txn_account_time 
ON Transactions(account_id, transaction_time);

CREATE INDEX idx_txn_amount 
ON Transactions(amount);

-- Fraud pattern detection
CREATE INDEX idx_txn_device 
ON Transactions(device_id);

-- Login anomaly detection
CREATE INDEX idx_login_customer_time 
ON Login_History(customer_id, login_time);

CREATE INDEX idx_login_ip 
ON Login_History(ip_address);

-- Device lookup
CREATE INDEX idx_device_customer 
ON Devices(customer_id);

-- Fraud alerts
CREATE INDEX idx_fraud_txn 
ON Fraud_Alerts(transaction_id);