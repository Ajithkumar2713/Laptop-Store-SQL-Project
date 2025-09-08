create database laptopstore;
use laptopstore;
create table customers(
customer_id int primary key auto_increment,
name varchar(100) not null,
email varchar(100) unique,
phone varchar(15),
city varchar(50) default'unknown'
);
CREATE TABLE Laptops (
    laptop_id INT PRIMARY KEY AUTO_INCREMENT,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) CHECK(price > 0),
    stock INT DEFAULT 0
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);
CREATE TABLE OrderDetails (
    orderdetail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    laptop_id INT,
    quantity INT CHECK(quantity > 0),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (laptop_id) REFERENCES Laptops(laptop_id)
);
INSERT INTO Customers (name, email, phone, city) VALUES
('Gokul', 'gokul@example.com', '9876543210', 'Chennai'),
('Ajith', 'ajith@example.com', '9123456789', 'Bangalore'),
('Ramesh', 'ramesh@example.com', '9988776655', 'Hyderabad');

INSERT INTO Laptops (brand, model, price, stock) VALUES
('Dell', 'Inspiron 15', 55000, 10),
('HP', 'Pavilion 14', 60000, 8),
('Apple', 'MacBook Air M2', 110000, 5),
('Lenovo', 'ThinkPad X1', 95000, 6);

INSERT INTO Orders (customer_id, order_date) VALUES
(1, '2025-09-01'), -- Gokul
(2, '2025-09-02'); -- Ajith
INSERT INTO OrderDetails (order_id, laptop_id, quantity) VALUES
(1, 1, 2),   -- Gokul buys 2 Dell laptops
(1, 3, 1),   -- Gokul buys 1 MacBook
(2, 2, 1);   -- Ajith buys 1 HP laptop
UPDATE Laptops SET stock = stock - 2 WHERE laptop_id = 1;
UPDATE Laptops SET stock = stock - 1 WHERE laptop_id = 3;
DELETE FROM Customers WHERE customer_id = 3;

SELECT * FROM Customers;
SELECT name, city FROM Customers WHERE city = 'Chennai';
SELECT brand, price FROM Laptops ORDER BY price DESC;

SELECT c.name, l.brand, l.model, od.quantity
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderDetails od ON o.order_id = od.order_id
JOIN Laptops l ON od.laptop_id = l.laptop_id;

SELECT l.brand, SUM(od.quantity) AS total_sold
FROM Laptops l
JOIN OrderDetails od ON l.laptop_id = od.laptop_id
GROUP BY l.brand
HAVING SUM(od.quantity) > 1;
CREATE VIEW SalesSummary AS
SELECT c.name, l.brand, l.model, od.quantity, o.order_date
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderDetails od ON o.order_id = od.order_id
JOIN Laptops l ON od.laptop_id = l.laptop_id;

-- 10. STORED PROCEDURE
DELIMITER $$
CREATE PROCEDURE GetCustomerOrders(IN cust_id INT)
BEGIN
    SELECT o.order_id, o.order_date, l.brand, l.model, od.quantity
    FROM Orders o
    JOIN OrderDetails od ON o.order_id = od.order_id
    JOIN Laptops l ON od.laptop_id = l.laptop_id
    WHERE o.customer_id = cust_id;
END$$
DELIMITER ;

-- CALL PROCEDURE
CALL GetCustomerOrders(1);

-- 11. TRIGGER (auto reduce stock)
DELIMITER $$
CREATE TRIGGER reduce_stock AFTER INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    UPDATE Laptops SET stock = stock - NEW.quantity
    WHERE laptop_id = NEW.laptop_id;
END$$
DELIMITER ;

-- 12. TRANSACTIONS (TCL)
START TRANSACTION;
INSERT INTO Orders (customer_id) VALUES (1);
SAVEPOINT before_items;
INSERT INTO OrderDetails (order_id, laptop_id, quantity) VALUES (LAST_INSERT_ID(), 2, 1);
ROLLBACK TO before_items;
COMMIT;

-- 13. USER & PERMISSIONS (DCL)
CREATE USER 'store_user'@'localhost' IDENTIFIED BY 'password123';
GRANT SELECT, INSERT, UPDATE ON LaptopStore.* TO 'store_user'@'localhost';
REVOKE DELETE ON LaptopStore.* FROM 'store_user'@'localhost';

