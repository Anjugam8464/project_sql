DROP DATABASE IF EXISTS BankingSystem;
CREATE DATABASE BankingSystem;
USE BankingSystem;


-- 1. Customers Table

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(200)
);


-- 2. Accounts Table

CREATE TABLE Accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    account_type ENUM('Savings','Current','Fixed Deposit') NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);


-- 3. Transactions Table

CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT,
    trans_type ENUM('Deposit','Withdrawal','Transfer') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    trans_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES Accounts(account_id)
);


-- 4. Loans Table

CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    loan_type ENUM('Home','Car','Personal','Education') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    issue_date DATE,
    status ENUM('Active','Closed') DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Insert Sample Data

-- Customers
INSERT INTO Customers (name, email, phone, address) VALUES
('Alice Johnson', 'alice@example.com', '9876543210', 'Chennai'),
('Bob Smith', 'bob@example.com', '8765432109', 'Bangalore'),
('Charlie Brown', 'charlie@example.com', '7654321098', 'Delhi');

-- Accounts
INSERT INTO Accounts (customer_id, account_type, balance) VALUES
(1, 'Savings', 5000.00),
(2, 'Current', 20000.00),
(3, 'Savings', 8000.00);

-- Transactions
INSERT INTO Transactions (account_id, trans_type, amount) VALUES
(1, 'Deposit', 2000.00),
(1, 'Withdrawal', 1000.00),
(2, 'Deposit', 5000.00),
(3, 'Withdrawal', 2000.00);

-- Loans
INSERT INTO Loans (customer_id, loan_type, amount, issue_date) VALUES
(1, 'Home', 1000000.00, '2024-05-01'),
(2, 'Car', 500000.00, '2024-06-15'),
(3, 'Personal', 200000.00, '2024-07-10');


-- Stored Procedures

-- Deposit Money
DELIMITER //
CREATE PROCEDURE DepositMoney(IN acc_id INT, IN amt DECIMAL(15,2))
BEGIN
    UPDATE Accounts 
    SET balance = balance + amt
    WHERE account_id = acc_id;
    
    INSERT INTO Transactions (account_id, trans_type, amount)
    VALUES (acc_id, 'Deposit', amt);
END //
DELIMITER ;

-- Withdraw Money
DELIMITER //
CREATE PROCEDURE WithdrawMoney(IN acc_id INT, IN amt DECIMAL(15,2))
BEGIN
    DECLARE current_balance DECIMAL(15,2);

    SELECT balance INTO current_balance
    FROM Accounts
    WHERE account_id = acc_id;

    IF current_balance >= amt THEN
        UPDATE Accounts 
        SET balance = balance - amt
        WHERE account_id = acc_id;

        INSERT INTO Transactions (account_id, trans_type, amount)
        VALUES (acc_id, 'Withdrawal', amt);
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient Balance!';
    END IF;
END //
DELIMITER ;

-- Triggers
-- Prevent Negative Balance
DELIMITER //
CREATE TRIGGER PreventNegativeBalance
BEFORE UPDATE ON Accounts
FOR EACH ROW
BEGIN
    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Balance cannot be negative!';
    END IF;
END //
DELIMITER ;

-- Auto-update Loan Status
DELIMITER //
CREATE TRIGGER UpdateLoanStatus
BEFORE UPDATE ON Loans
FOR EACH ROW
BEGIN
    IF NEW.amount = 0 THEN
        SET NEW.status = 'Closed';
    END IF;
END //

DELIMITER ;

-- Deposit 3000(account_id = 1)
CALL DepositMoney(1, 3000);

-- Withdraw 5000(account_id = 2)
CALL WithdrawMoney(2, 5000);

SELECT * FROM Accounts;

-- customers with accounts
SELECT c.name, a.account_id, a.account_type, a.balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id;

-- Alice’s_transaction
SELECT c.name, t.trans_type, t.amount, t.trans_date
FROM Transactions t
JOIN Accounts a ON t.account_id = a.account_id
JOIN Customers c ON a.customer_id = c.customer_id
WHERE c.name = 'Alice Johnson';

-- active loans
SELECT c.name, l.loan_type, l.amount, l.status
FROM Loans l
JOIN Customers c ON l.customer_id = c.customer_id
WHERE l.status = 'Active';

-- Total balance per customer
SELECT c.name, SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a ON c.customer_id = a.customer_id
GROUP BY c.name;
