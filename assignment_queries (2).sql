-- =====================================================
-- Assignment Code: DA-AG-014
-- Introduction to SQL and Advanced Functions
-- Practical Questions (Q6 to Q10) - MySQL Workbench
-- =====================================================


-- =====================================================
-- QUESTION 6: Create ECommerceDB, tables and insert data
-- =====================================================

-- DROP IF EXISTS lets me run the whole script again without errors
DROP DATABASE IF EXISTS ECommerceDB;
CREATE DATABASE ECommerceDB;
USE ECommerceDB;

-- Step 1: Create tables (parent tables first, so foreign keys work)

CREATE TABLE Categories (
    CategoryID   INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductID     INT PRIMARY KEY,
    ProductName   VARCHAR(100) NOT NULL UNIQUE,
    CategoryID    INT,
    Price         DECIMAL(10,2) NOT NULL,
    StockQuantity INT,
    CONSTRAINT fk_products_category
        FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
    CustomerID   INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email        VARCHAR(100) UNIQUE,
    JoinDate     DATE
);

CREATE TABLE Orders (
    OrderID     INT PRIMARY KEY,
    CustomerID  INT,
    OrderDate   DATE NOT NULL,
    TotalAmount DECIMAL(10,2),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Step 2: Insert the records

INSERT INTO Categories (CategoryID, CategoryName) VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Home Goods'),
(4, 'Apparel');

INSERT INTO Products (ProductID, ProductName, CategoryID, Price, StockQuantity) VALUES
(101, 'Laptop Pro',            1, 1200.00,  50),
(102, 'SQL Handbook',          2,   45.50, 200),
(103, 'Smart Speaker',         1,   99.99, 150),
(104, 'Coffee Maker',          3,   75.00,  80),
(105, 'Novel : The Great SQL', 2,   25.00, 120),
(106, 'Wireless Earbuds',      1,  150.00, 100),
(107, 'Blender X',             3,  120.00,  60),
(108, 'T-Shirt Casual',        4,   20.00, 300);

INSERT INTO Customers (CustomerID, CustomerName, Email, JoinDate) VALUES
(1, 'Alice Wonderland', 'alice@example.com',   '2023-01-10'),
(2, 'Bob the Builder',  'bob@example.com',     '2022-11-25'),
(3, 'Charlie Chaplin',  'charlie@example.com', '2023-03-01'),
(4, 'Diana Prince',     'diana@example.com',   '2021-04-26');

INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount) VALUES
(1001, 1, '2023-04-26', 1245.50),
(1002, 2, '2023-10-12',   99.99),
(1003, 1, '2023-07-01',  145.00),
(1004, 3, '2023-01-14',  150.00),
(1005, 2, '2023-09-24',  120.00),
(1006, 1, '2023-06-19',   20.00);

-- Quick check that the data went in
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;


-- =====================================================
-- QUESTION 7: Customer report with total number of orders
-- (LEFT JOIN so customers with 0 orders are also shown)
-- =====================================================

SELECT
    c.CustomerName,
    c.Email,
    COUNT(o.OrderID) AS TotalNumberofOrders   -- 0 when no match
FROM Customers c
LEFT JOIN Orders o
    ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName;


-- =====================================================
-- QUESTION 8: Product information along with category name
-- (LEFT JOIN so a product is never dropped, even if its
--  CategoryID is NULL)
-- =====================================================

SELECT
    p.ProductName,
    p.Price,
    p.StockQuantity,
    c.CategoryName
FROM Products p
LEFT JOIN Categories c
    ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName, p.ProductName;


-- =====================================================
-- QUESTION 9: Top 2 most expensive products in each category
-- (CTE + ROW_NUMBER window function)
-- =====================================================

-- ROW_NUMBER gives each product a position inside its category (1 = most expensive).
-- ProductName is added as a tie-breaker so the result is always the same.
-- (If equal prices should both be kept, use RANK() or DENSE_RANK() instead.)
WITH RankedProducts AS (
    SELECT
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (
            PARTITION BY c.CategoryName
            ORDER BY p.Price DESC, p.ProductName
        ) AS rn
    FROM Products p
    JOIN Categories c
        ON p.CategoryID = c.CategoryID
)
SELECT CategoryName, ProductName, Price
FROM RankedProducts
WHERE rn <= 2
ORDER BY CategoryName, Price DESC;


-- =====================================================
-- QUESTION 10: Sakila Video Rentals analysis
-- =====================================================

USE sakila;

-- 10.1  Top 5 customers by total amount spent
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    ROUND(SUM(p.amount), 2) AS total_amount_spent
FROM customer c
JOIN payment p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_amount_spent DESC
LIMIT 5;


-- 10.2  Top 3 movie categories with the highest rental counts
-- (category -> film_category -> inventory -> rental)
SELECT
    cat.name AS category_name,
    COUNT(r.rental_id) AS rental_count
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN inventory i      ON fc.film_id = i.film_id
JOIN rental r         ON i.inventory_id = r.inventory_id
GROUP BY cat.category_id, cat.name
ORDER BY rental_count DESC
LIMIT 3;


-- 10.3  Films available at each store and how many of them were never rented
-- Step 1 (CTE): for every store and film, count how many times any copy was rented.
-- Step 2: a film is "never rented" at that store if that count is 0.
WITH film_rentals AS (
    SELECT
        i.store_id,
        i.film_id,
        COUNT(r.rental_id) AS times_rented
    FROM inventory i
    LEFT JOIN rental r
        ON i.inventory_id = r.inventory_id
    GROUP BY i.store_id, i.film_id
)
SELECT
    store_id,
    COUNT(*) AS films_available,
    SUM(CASE WHEN times_rented = 0 THEN 1 ELSE 0 END) AS films_never_rented
FROM film_rentals
GROUP BY store_id
ORDER BY store_id;


-- 10.4  Total revenue per month for the year 2023
SELECT
    MONTH(payment_date)         AS month_number,
    MONTHNAME(payment_date)     AS month_name,
    ROUND(SUM(amount), 2)       AS total_revenue
FROM payment
WHERE payment_date >= '2023-01-01'
  AND payment_date <  '2024-01-01'
GROUP BY MONTH(payment_date), MONTHNAME(payment_date)
ORDER BY month_number;
-- Note: the standard Sakila sample data only has payments from 2005-2006,
-- so this returns no rows on the default database. The query is correct
-- for any data that does have 2023 payments.


-- 10.5  Customers who rented more than 10 times in the last 6 months
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(r.rental_id) AS rentals_last_6_months
FROM customer c
JOIN rental r
    ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) > 10
ORDER BY rentals_last_6_months DESC;
-- This is empty on the default Sakila data (rentals are from 2005-2006).

-- Same query measured from the latest rental in the data, which does show rows
-- on the sample database:
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(r.rental_id) AS rentals_last_6_months
FROM customer c
JOIN rental r
    ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB((SELECT MAX(rental_date) FROM rental), INTERVAL 6 MONTH)
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) > 10
ORDER BY rentals_last_6_months DESC;
