# Assignment DA-AG-014: Introduction to SQL and Advanced Functions

Total: 10 questions, 20 marks each, 200 marks.
Theory = Q1 to Q5. Practical (MySQL Workbench) = Q6 to Q10.

---

# PART 1: THEORY ANSWERS

## Question 1: Differences between DDL, DML and DQL (with one example each)

SQL commands are divided into groups depending on what they do.

**DDL (Data Definition Language)** is used to create and change the *structure* of the database (tables, columns, indexes). It does not deal with rows of data. Commands: CREATE, ALTER, DROP, TRUNCATE. DDL changes are saved automatically (auto-commit) and usually cannot be rolled back.

```sql
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    Name      VARCHAR(50),
    Age       INT
);
```

**DML (Data Manipulation Language)** is used to work with the *data inside* the tables: adding, changing or removing rows. Commands: INSERT, UPDATE, DELETE. DML can be rolled back (when transactions are used) until it is committed.

```sql
INSERT INTO Students (StudentID, Name, Age)
VALUES (1, 'Rahul', 20);
```

**DQL (Data Query Language)** is used only to *fetch* data. Its main command is SELECT. It does not change the data or the structure; it only reads.

```sql
SELECT Name, Age
FROM Students
WHERE Age > 18;
```

**In short:** DDL changes the table structure, DML changes the data in the table, and DQL reads the data from the table.

---

## Question 2: Purpose of SQL constraints, with three types and a scenario for each

Constraints are rules that we put on the columns of a table. Their purpose is to keep the data **accurate, valid and consistent**. If someone tries to insert or update data that breaks a rule, the database rejects it with an error, so bad data is stopped at the source.

**1. PRIMARY KEY**: Uniquely identifies every row in a table. It cannot be NULL and cannot repeat. A table can have only one primary key.
*Scenario:* In a Students table, StudentID is the primary key so two students can never have the same ID.

```sql
StudentID INT PRIMARY KEY
```

**2. FOREIGN KEY**: Links a column in one table to the primary key of another table. It makes sure the value entered really exists in the parent table (referential integrity).
*Scenario:* In an Orders table, CustomerID is a foreign key referring to Customers, so we cannot create an order for a customer who does not exist.

```sql
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
```

**3. UNIQUE**: Makes sure all values in a column are different. Unlike a primary key, a table can have many UNIQUE columns (and they may allow NULL).
*Scenario:* In a Customers table, Email is UNIQUE so two accounts cannot be registered with the same email.

```sql
Email VARCHAR(100) UNIQUE
```

Other constraints: NOT NULL (value cannot be empty), CHECK (value must satisfy a condition, e.g. Age >= 18) and DEFAULT (gives a value automatically if none is supplied).

---

## Question 3: LIMIT vs OFFSET, and getting the third page (10 records per page)

**LIMIT** decides *how many* rows the query returns. `LIMIT 10` returns at most 10 rows.

**OFFSET** decides *how many rows to skip* from the start. `OFFSET 20` skips the first 20 rows and starts from the 21st.

They are used together for **pagination**:

```
OFFSET = (page_number - 1) * records_per_page
```

For page 3 with 10 records per page: OFFSET = (3 - 1) * 10 = 20. So skip the first 20 records (pages 1 and 2) and take the next 10 (records 21 to 30).

```sql
SELECT *
FROM Products
ORDER BY ProductID
LIMIT 10 OFFSET 20;
```

ORDER BY is used so the row order stays the same each time; otherwise pages can overlap or miss rows.

---

## Question 4: Common Table Expression (CTE), benefits and example

A CTE is a temporary named result set defined using the **WITH** keyword at the start of a query. We can use it like a table in the main query that follows. It exists only for that one query and is not stored in the database.

**Main benefits:**
- **Readability:** a long, complicated query can be split into small, named steps.
- **Reusability:** the same CTE can be used many times in one query, so a subquery is not repeated.
- **Easier maintenance:** easier to debug and change than deeply nested subqueries.
- **Recursion:** a CTE can call itself (recursive CTE), useful for hierarchical data like employee-manager trees.

**Example** (Orders table from Question 6): customers whose total spending is more than 200.

```sql
WITH CustomerSpending AS (
    SELECT CustomerID, SUM(TotalAmount) AS TotalSpent
    FROM Orders
    GROUP BY CustomerID
)
SELECT CustomerID, TotalSpent
FROM CustomerSpending
WHERE TotalSpent > 200;
```

The CTE `CustomerSpending` first calculates the total per customer, then the main query filters it.

---

## Question 5: SQL Normalization, goals, and 1NF / 2NF / 3NF

Normalization is the process of organizing database tables properly so data is not repeated unnecessarily and relationships between tables are clear. Big tables with repeated data are broken into smaller, related tables connected using keys.

**Primary goals:**
- Reduce data redundancy (same data should not be stored again and again).
- Avoid insert, update and delete anomalies.
- Keep data consistent and accurate.
- Make the database easier to maintain and save storage space.

**First Normal Form (1NF):** Every column holds a single (atomic) value, there are no repeating groups or lists in a cell, and each row is unique (identified by a primary key).
*Example:* a column Phone with '98111, 98222' breaks 1NF. Store each phone number in its own row.

**Second Normal Form (2NF):** The table is in 1NF, and every non-key column depends on the *whole* primary key, not only part of it. This matters when the key is made of more than one column (composite key).
*Example:* in OrderDetails(OrderID, ProductID, ProductName, Quantity) with key (OrderID, ProductID), ProductName depends only on ProductID, so it should move to a separate Products table.

**Third Normal Form (3NF):** The table is in 2NF, and no non-key column depends on another non-key column (no transitive dependency). Non-key columns depend only on the primary key.
*Example:* in Employee(EmpID, Name, DeptID, DeptName), DeptName depends on DeptID, not directly on EmpID, so DeptName should go into a separate Department table.

---

# PART 2: PRACTICAL ANSWERS (MySQL Workbench)

## Question 6: Create ECommerceDB, tables, and insert records

```sql
CREATE DATABASE ECommerceDB;
USE ECommerceDB;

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
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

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
```

---

## Question 7: Customer report with total number of orders (including 0 orders)

```sql
SELECT
    c.CustomerName,
    c.Email,
    COUNT(o.OrderID) AS TotalNumberofOrders
FROM Customers c
LEFT JOIN Orders o
    ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName;
```

**Output:**

| CustomerName | Email | TotalNumberofOrders |
|---|---|---|
| Alice Wonderland | alice@example.com | 3 |
| Bob the Builder | bob@example.com | 2 |
| Charlie Chaplin | charlie@example.com | 1 |
| Diana Prince | diana@example.com | 0 |

LEFT JOIN keeps customers with no orders (Diana), and COUNT(o.OrderID) gives 0 for them.

---

## Question 8: Product information with category name

```sql
SELECT
    p.ProductName,
    p.Price,
    p.StockQuantity,
    c.CategoryName
FROM Products p
JOIN Categories c
    ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName, p.ProductName;
```

**Output:**

| ProductName | Price | StockQuantity | CategoryName |
|---|---|---|---|
| T-Shirt Casual | 20.00 | 300 | Apparel |
| Novel : The Great SQL | 25.00 | 120 | Books |
| SQL Handbook | 45.50 | 200 | Books |
| Laptop Pro | 1200.00 | 50 | Electronics |
| Smart Speaker | 99.99 | 150 | Electronics |
| Wireless Earbuds | 150.00 | 100 | Electronics |
| Blender X | 120.00 | 60 | Home Goods |
| Coffee Maker | 75.00 | 80 | Home Goods |

---

## Question 9: Top 2 most expensive products in each category (CTE + ROW_NUMBER)

```sql
WITH RankedProducts AS (
    SELECT
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (
            PARTITION BY c.CategoryName
            ORDER BY p.Price DESC
        ) AS rn
    FROM Products p
    JOIN Categories c
        ON p.CategoryID = c.CategoryID
)
SELECT CategoryName, ProductName, Price
FROM RankedProducts
WHERE rn <= 2
ORDER BY CategoryName, Price DESC;
```

**Output:**

| CategoryName | ProductName | Price |
|---|---|---|
| Apparel | T-Shirt Casual | 20.00 |
| Books | SQL Handbook | 45.50 |
| Books | Novel : The Great SQL | 25.00 |
| Electronics | Laptop Pro | 1200.00 |
| Electronics | Wireless Earbuds | 150.00 |
| Home Goods | Blender X | 120.00 |
| Home Goods | Coffee Maker | 75.00 |

---

## Question 10: Sakila Video Rentals analysis

```sql
USE sakila;
```

### 10.1 Top 5 customers by total amount spent

```sql
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    SUM(p.amount) AS total_amount_spent
FROM customer c
JOIN payment p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_amount_spent DESC
LIMIT 5;
```

### 10.2 Top 3 movie categories by rental count

```sql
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
```

### 10.3 Films available at each store and how many were never rented

Each row in `inventory` is one copy of a film held by a store.

```sql
SELECT
    i.store_id,
    COUNT(i.inventory_id) AS total_films_available,
    SUM(CASE WHEN r.rental_id IS NULL THEN 1 ELSE 0 END) AS never_rented
FROM inventory i
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY i.store_id;
```

Alternative that counts distinct films instead of copies:

```sql
SELECT
    i.store_id,
    COUNT(DISTINCT i.film_id) AS distinct_films_available,
    COUNT(DISTINCT CASE WHEN r.rental_id IS NULL THEN i.film_id END) AS films_with_unrented_copies
FROM inventory i
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY i.store_id;
```

### 10.4 Total revenue per month for 2023

```sql
SELECT
    MONTH(payment_date)     AS month_number,
    MONTHNAME(payment_date) AS month_name,
    SUM(amount)             AS total_revenue
FROM payment
WHERE YEAR(payment_date) = 2023
GROUP BY MONTH(payment_date), MONTHNAME(payment_date)
ORDER BY month_number;
```

Note: the standard Sakila data only has payments from 2005 to 2006, so this returns no rows on the default database. The query is correct for data that has 2023 payments.

### 10.5 Customers who rented more than 10 times in the last 6 months

```sql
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
```

Note: this is also empty on the default Sakila data. To test on the sample data, replace `CURDATE()` with `(SELECT MAX(rental_date) FROM rental)`.

---

# Files in this project

| File | Contents |
|------|----------|
| `DA-AG-014_Theory_Answers.pdf` | Q1 to Q5 as a PDF, ready to upload |
| `DA-AG-014_SQL_Answers.pdf` | Q6 to Q10 as a PDF, ready to upload |
| `assignment_queries.sql` | Full SQL script to run in MySQL Workbench |
| `README.md` | This file |

# How to run

1. Open MySQL Workbench and connect to your server.
2. Import the Sakila sample database first (needed for Q10).
3. Open `assignment_queries.sql` and run it.

# Notes

- The outputs shown for Q7, Q8 and Q9 come from running the queries on the given sample data. The Q10 queries use the standard Sakila table and column names, so run them in Workbench to confirm.
- Submit the two PDFs directly to the LMS. Do not zip them.
