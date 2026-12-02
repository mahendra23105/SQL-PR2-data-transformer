/*
Project: Data Transformer
Database: Microsoft SQL Server (SSMS)
Purpose: Joins, subqueries, date/string functions, CASE, and window functions.

Run this script in a test database. It recreates the three project tables.
*/

-- =========================================================
-- 0. DATABASE OBJECTS
-- =========================================================
IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Employees', 'U') IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers
(
    CustomerID     INT           NOT NULL PRIMARY KEY,
    FirstName      VARCHAR(50)   NOT NULL,
    LastName       VARCHAR(50)   NOT NULL,
    Email          VARCHAR(100)  NOT NULL,
    RegistrationDate DATE         NOT NULL
);
GO

CREATE TABLE dbo.Employees
(
    EmployeeID INT           NOT NULL PRIMARY KEY,
    FirstName  VARCHAR(50)   NOT NULL,
    LastName   VARCHAR(50)   NOT NULL,
    Department VARCHAR(50)   NOT NULL,
    HireDate   DATE          NOT NULL,
    Salary     DECIMAL(12,2) NOT NULL CHECK (Salary >= 0)
);
GO

CREATE TABLE dbo.Orders
(
    OrderID     INT           NOT NULL PRIMARY KEY,
    CustomerID  INT           NOT NULL,
    OrderDate   DATE          NOT NULL,
    TotalAmount DECIMAL(12,2) NOT NULL CHECK (TotalAmount >= 0),
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);
GO

-- =========================================================
-- 1. SAMPLE DATA FROM THE ASSIGNMENT
-- =========================================================
INSERT INTO dbo.Customers
    (CustomerID, FirstName, LastName, Email, RegistrationDate)
VALUES
    (1, 'John', 'Doe', 'john.doe@email.com', '2022-03-15'),
    (2, 'Jane', 'Smith', 'jane.smith@email.com', '2021-11-02');

INSERT INTO dbo.Orders
    (OrderID, CustomerID, OrderDate, TotalAmount)
VALUES
    (101, 1, '2023-07-01', 150.50),
    (102, 2, '2023-07-03', 200.75);

INSERT INTO dbo.Employees
    (EmployeeID, FirstName, LastName, Department, HireDate, Salary)
VALUES
    (1, 'Mark', 'Johnson', 'Sales', '2020-01-15', 50000.00),
    (2, 'Susan', 'Lee', 'HR', '2021-03-20', 55000.00);
GO

-- =========================================================
-- 2. OPTIONAL DEMONSTRATION DATA
-- These rows make the joins, ranking, discounts, and salary
-- categories more informative. Customer 3 has no orders.
-- =========================================================
INSERT INTO dbo.Customers
    (CustomerID, FirstName, LastName, Email, RegistrationDate)
VALUES
    (3, 'Alex', 'Brown', 'alex.brown@email.com', '2023-01-10');

INSERT INTO dbo.Orders
    (OrderID, CustomerID, OrderDate, TotalAmount)
VALUES
    (103, 1, '2023-07-05', 1250.00),
    (104, 2, '2023-07-06', 750.00),
    (105, 1, '2023-07-08', 450.00);

INSERT INTO dbo.Employees
    (EmployeeID, FirstName, LastName, Department, HireDate, Salary)
VALUES
    (3, 'Riya', 'Shah', 'IT', '2022-06-01', 65000.00);
GO

-- =========================================================
-- QUERIES TO PERFORM
-- =========================================================

-- 1. INNER JOIN: orders with matching customer details.
SELECT
    o.OrderID,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email,
    o.OrderDate,
    o.TotalAmount
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
    ON o.CustomerID = c.CustomerID
ORDER BY o.OrderID;


-- 2. LEFT JOIN: all customers, including customers without orders.
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;


-- 3. RIGHT JOIN: all orders and their corresponding customer details (if any).
-- Orders is on the RIGHT, so every order is retained.
SELECT
    o.OrderID,
    o.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderDate,
    o.TotalAmount
FROM dbo.Customers AS c
RIGHT JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;


-- 4. FULL OUTER JOIN: all customers and all orders,
-- whether a matching row exists or not.
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM dbo.Customers AS c
FULL OUTER JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;


-- 5. Customers whose total order value is greater than
-- the average value of an individual order.
WITH CustomerTotals AS
(
    SELECT
        CustomerID,
        SUM(TotalAmount) AS CustomerTotal
    FROM dbo.Orders
    GROUP BY CustomerID
)
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    ct.CustomerTotal,
    (SELECT AVG(TotalAmount) FROM dbo.Orders) AS AverageOrderAmount
FROM CustomerTotals AS ct
INNER JOIN dbo.Customers AS c
    ON c.CustomerID = ct.CustomerID
WHERE ct.CustomerTotal > (SELECT AVG(TotalAmount) FROM dbo.Orders)
ORDER BY ct.CustomerTotal DESC;


-- 6. Employees earning more than the average salary.
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Department,
    Salary
FROM dbo.Employees
WHERE Salary > (SELECT AVG(Salary) FROM dbo.Employees)
ORDER BY Salary DESC;


-- 7. Extract the year and month from OrderDate.
SELECT
    OrderID,
    OrderDate,
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    DATENAME(MONTH, OrderDate) AS MonthName
FROM dbo.Orders
ORDER BY OrderDate;


-- 8. Calculate the difference in days between OrderDate and today.
-- A future OrderDate will produce a negative number.
SELECT
    OrderID,
    OrderDate,
    CAST(GETDATE() AS DATE) AS CurrentDate,
    DATEDIFF(DAY, OrderDate, CAST(GETDATE() AS DATE)) AS DaysDifference
FROM dbo.Orders
ORDER BY OrderDate;


-- 9. Format OrderDate as DD-MMM-YYYY (example: 01-Jul-2023).
SELECT
    OrderID,
    OrderDate,
    FORMAT(OrderDate, 'dd-MMM-yyyy', 'en-US') AS FormattedOrderDate
FROM dbo.Orders
ORDER BY OrderDate;


-- 10. Concatenate FirstName and LastName into a full name.
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS FullName
FROM dbo.Employees
ORDER BY EmployeeID;


-- 11. Replace 'John' with 'Jonathan' in FirstName.
-- REPLACE returns the original value unchanged if 'John' is absent.
SELECT
    CustomerID,
    FirstName AS OriginalFirstName,
    REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedFirstName
FROM dbo.Customers
ORDER BY CustomerID;


-- 12. Convert FirstName to uppercase and LastName to lowercase.
SELECT
    EmployeeID,
    UPPER(FirstName) AS UppercaseFirstName,
    LOWER(LastName) AS LowercaseLastName
FROM dbo.Employees
ORDER BY EmployeeID;


-- 13. Remove leading and trailing spaces from Email.
SELECT
    CustomerID,
    Email AS OriginalEmail,
    TRIM(Email) AS CleanEmail
FROM dbo.Customers
ORDER BY CustomerID;


-- 14. Calculate a running total of TotalAmount for each order.
-- OrderID is the tie-breaker when two orders have the same date.
SELECT
    OrderID,
    OrderDate,
    TotalAmount,
    SUM(TotalAmount) OVER
    (
        ORDER BY OrderDate, OrderID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM dbo.Orders
ORDER BY OrderDate, OrderID;


-- 15. Rank orders by TotalAmount (highest amount gets rank 1).
SELECT
    OrderID,
    TotalAmount,
    RANK() OVER (ORDER BY TotalAmount DESC) AS OrderRank
FROM dbo.Orders
ORDER BY OrderRank, OrderID;


-- 16. Assign a discount percentage and calculate the discount value.
SELECT
    OrderID,
    TotalAmount,
    CASE
        WHEN TotalAmount > 1000 THEN 10
        WHEN TotalAmount > 500 THEN 5
        ELSE 0
    END AS DiscountPercentage,
    CAST
    (
        TotalAmount *
        CASE
            WHEN TotalAmount > 1000 THEN 0.10
            WHEN TotalAmount > 500 THEN 0.05
            ELSE 0.00
        END
        AS DECIMAL(12,2)
    ) AS DiscountAmount,
    CAST
    (
        TotalAmount -
        (
            TotalAmount *
            CASE
                WHEN TotalAmount > 1000 THEN 0.10
                WHEN TotalAmount > 500 THEN 0.05
                ELSE 0.00
            END
        )
        AS DECIMAL(12,2)
    ) AS FinalAmount
FROM dbo.Orders
ORDER BY OrderID;


-- 17. Categorize employee salaries.
-- Assumption: High >= 60000; Medium >= 40000 and < 60000; else Low.
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Salary,
    CASE
        WHEN Salary >= 60000 THEN 'High'
        WHEN Salary >= 40000 THEN 'Medium'
        ELSE 'Low'
    END AS SalaryCategory
FROM dbo.Employees
ORDER BY Salary DESC;


-- =========================================================
-- OPTIONAL: SMALL REPORTING DATASETS FOR A DASHBOARD
-- =========================================================

-- A. Revenue by customer (use this for a bar chart).
SELECT
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    SUM(o.TotalAmount) AS TotalRevenue
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName
ORDER BY TotalRevenue DESC;


-- B. Number of orders and revenue by month (use this for a trend chart).
SELECT
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    COUNT(*) AS NumberOfOrders,
    SUM(TotalAmount) AS TotalRevenue
FROM dbo.Orders
GROUP BY YEAR(OrderDate), MONTH(OrderDate)
ORDER BY OrderYear, OrderMonth;


-- C. Employee headcount and average salary by department.
SELECT
    Department,
    COUNT(*) AS EmployeeCount,
    AVG(Salary) AS AverageSalary
FROM dbo.Employees
GROUP BY Department
ORDER BY Department;
