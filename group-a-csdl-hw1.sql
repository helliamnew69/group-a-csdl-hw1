-- =========================
-- 1. TẠO DATABASE
-- =========================
CREATE DATABASE IF NOT EXISTS RikkeiStore;
USE RikkeiStore;

-- =========================
-- 2. TẠO BẢNG
-- =========================

CREATE TABLE Users (
    id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    address VARCHAR(255)
);

CREATE TABLE Categories (
    id INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE Products (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(12,2),
    stock INT,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Categories(id)
);

CREATE TABLE Orders (
    id INT PRIMARY KEY,
    user_id INT,
    order_date DATE,
    status ENUM('Pending','Paid','Cancelled'),
    total_money DECIMAL(12,2),
    shipping_address VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES Users(id)
);

CREATE TABLE Order_Details (
    id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price_at_time DECIMAL(12,2),
    FOREIGN KEY (order_id) REFERENCES Orders(id),
    FOREIGN KEY (product_id) REFERENCES Products(id)
);

-- =========================
-- 3. INSERT DỮ LIỆU
-- =========================

INSERT INTO Users VALUES
(1,'Nguyen Van A','a@mail.com','Ha Noi'),
(2,'Tran Thi B','b@mail.com','HCM'),
(3,'Le Van C','c@mail.com','Da Nang'),
(4,'Pham Van D','d@mail.com','Ha Noi'),
(5,'Hoang Van E','e@mail.com','HCM');

INSERT INTO Categories VALUES
(1,'Electronics'),
(2,'Food');

INSERT INTO Products VALUES
(1,'Laptop',20000000,10,1),
(2,'Phone',10000000,20,1),
(3,'TV',15000000,5,1),
(4,'Milk',20000,100,2),
(5,'Bread',15000,50,2);

INSERT INTO Orders VALUES
(1,1,'2024-01-01','Paid',30000000,'Ha Noi'),
(2,2,'2024-01-02','Paid',10000000,'HCM'),
(3,3,'2024-01-03','Cancelled',0,'Da Nang'),
(4,1,'2024-01-04','Paid',20000,'Ha Noi'),
(5,4,'2024-01-05','Paid',15000,'Ha Noi');

INSERT INTO Order_Details VALUES
(1,1,1,1,20000000),
(2,1,2,1,10000000),
(3,2,2,1,10000000),
(4,4,4,1,20000),
(5,5,5,1,15000);

-- =========================
-- 4. QUERY
-- =========================

-- Q1: Danh sách đơn hàng
SELECT o.id AS order_id, o.order_date, u.full_name, o.total_money
FROM Orders o
JOIN Users u ON o.user_id = u.id;

-- Q2: Sản phẩm Electronics
SELECT * FROM Products WHERE category_id = 1;

-- Q3: Users info
SELECT id, full_name, email FROM Users;

-- Q4: Tổng tiền hệ thống
SELECT SUM(total_money) AS total_revenue FROM Orders;

-- Q5: Tổng số lượng bán theo sản phẩm
SELECT p.id, p.name, SUM(od.quantity) AS total_quantity
FROM Order_Details od
JOIN Products p ON od.product_id = p.id
GROUP BY p.id, p.name;

-- Q6: Sản phẩm bán nhiều nhất
SELECT product_id
FROM Order_Details
GROUP BY product_id
ORDER BY SUM(quantity) DESC
LIMIT 1;

-- Q7: Đơn hàng + số lượng sản phẩm
SELECT o.id, u.full_name, o.total_money, SUM(od.quantity) AS total_items
FROM Orders o
JOIN Users u ON o.user_id = u.id
JOIN Order_Details od ON o.id = od.order_id
GROUP BY o.id;

-- Q8: Sản phẩm chưa từng bán
SELECT *
FROM Products p
WHERE NOT EXISTS (
    SELECT 1 FROM Order_Details od WHERE od.product_id = p.id
);

-- Q9: Users đã mua + số đơn
SELECT u.id, u.full_name, COUNT(o.id) AS total_orders
FROM Users u
JOIN Orders o ON u.id = o.user_id
GROUP BY u.id;

-- Q10: Sản phẩm > giá trung bình
SELECT *
FROM Products
WHERE price > (SELECT AVG(price) FROM Products);

-- Q11: Users chi tiêu > trung bình
SELECT u.id, u.full_name
FROM Users u
JOIN Orders o ON u.id = o.user_id
GROUP BY u.id
HAVING SUM(o.total_money) > (
    SELECT AVG(total)
    FROM (
        SELECT SUM(total_money) AS total
        FROM Orders
        GROUP BY user_id
    ) t
);

-- Q12: Đơn hàng lớn nhất
SELECT *
FROM Orders
ORDER BY total_money DESC
LIMIT 1;

-- Q13: Category doanh thu cao nhất
SELECT c.name
FROM Categories c
JOIN Products p ON c.id = p.category_id
JOIN Order_Details od ON p.id = od.product_id
GROUP BY c.id
ORDER BY SUM(od.quantity * od.price_at_time) DESC
LIMIT 1;

-- Q14: Top 3 sản phẩm bán chạy
SELECT product_id, SUM(quantity) AS total_quantity
FROM Order_Details
GROUP BY product_id
ORDER BY total_quantity DESC, product_id ASC
LIMIT 3;

-- Q15: Users chưa mua hàng
SELECT *
FROM Users u
WHERE NOT EXISTS (
    SELECT 1 FROM Orders o WHERE o.user_id = u.id
);