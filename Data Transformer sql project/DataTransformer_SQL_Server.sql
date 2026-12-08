/*
============================================================
Data Transformer: Corporate Data Analysis System
Microsoft SQL Server / SSMS Edition
Requires: SQL Server 2017+ (for TRIM is avoided; FORMAT is used)
Description: Demonstrates Joins, Subqueries, Date & String
             Functions, Window Functions, and CASE Expressions.
============================================================

IMPORTANT:
1. This script is for Microsoft SQL Server, not MySQL.
2. It drops the existing DataTransformer database if it exists.
   Back up any important data before running this script.
3. In SSMS, execute the ENTIRE script (including GO statements).
*/

USE master;
GO

IF DB_ID(N'DataTransformer') IS NOT NULL
BEGIN
    ALTER DATABASE DataTransformer SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataTransformer;
END;
GO

CREATE DATABASE DataTransformer;
GO

USE DataTransformer;
GO

/* ============================================================
   TABLE 1: Customers
   ============================================================ */
CREATE TABLE Customers
(
    CustomerID       INT IDENTITY(1,1) PRIMARY KEY,
    FirstName        VARCHAR(50)  NOT NULL,
    LastName         VARCHAR(50)  NOT NULL,
    Email            VARCHAR(150) NOT NULL UNIQUE,
    RegistrationDate DATE         NOT NULL
);
GO

/* ============================================================
   TABLE 2: Orders
   CustomerID allows NULL for guest orders.
   ============================================================ */
CREATE TABLE Orders
(
    OrderID     INT IDENTITY(101,1) PRIMARY KEY,
    CustomerID  INT NULL,
    OrderDate   DATE NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
GO

/* ============================================================
   TABLE 3: Employees
   ============================================================ */
CREATE TABLE Employees
(
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName  VARCHAR(50) NOT NULL,
    LastName   VARCHAR(50) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    HireDate   DATE NOT NULL,
    Salary     DECIMAL(10,2) NOT NULL
);
GO

/* ============================================================
   INSERT SAMPLE DATA
   Explicit identity values are enabled for the sample rows.
   ============================================================ */

SET IDENTITY_INSERT Customers ON;

INSERT INTO Customers
    (CustomerID, FirstName, LastName, Email, RegistrationDate)
VALUES
    (1, 'John',    'Doe',     'john.doe@email.com',           '2022-03-15'),
    (2, 'Jane',    'Smith',   'jane.smith@email.com',         '2021-11-02'),
    (3, 'Michael', 'Brown',   'michael.brown@email.com',      '2023-01-10'),
    (4, 'Emily',   'Davis',   'emily.davis@email.com',        '2023-05-22'),
    (5, 'David',   'Wilson',  '   david.wilson@email.com   ', '2020-08-30'),
    (6, 'Sarah',   'Connor',  'sarah.connor@email.com',       '2024-02-14');

SET IDENTITY_INSERT Customers OFF;
GO

SET IDENTITY_INSERT Orders ON;

INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount)
VALUES
    (101, 1,    '2023-07-01',  150.50),
    (102, 2,    '2023-07-03',  200.75),
    (103, 1,    '2023-08-15', 1200.00),
    (104, 3,    '2023-09-10',  650.25),
    (105, 4,    '2023-10-05',  480.00),
    (106, 2,    '2023-11-20', 1500.00),
    (107, 1,    '2024-01-12',  300.00),
    (108, 5,    '2024-02-18',  950.75),
    (109, 3,    '2024-03-25', 2200.00),
    (110, 4,    '2024-04-30',  175.50),
    (111, NULL, '2024-05-15',  500.00);

SET IDENTITY_INSERT Orders OFF;
GO

SET IDENTITY_INSERT Employees ON;

INSERT INTO Employees
    (EmployeeID, FirstName, LastName, Department, HireDate, Salary)
VALUES
    (1, 'Mark',   'Johnson', 'Sales',   '2020-01-15', 50000.00),
    (2, 'Susan',  'Lee',     'HR',      '2021-03-20', 55000.00),
    (3, 'Robert', 'Chen',    'IT',      '2019-06-01', 72000.00),
    (4, 'Linda',  'Park',    'Finance', '2022-09-12', 48000.00),
    (5, 'James',  'Miller',  'Sales',   '2023-02-28', 45000.00),
    (6, 'Priya',  'Sharma',  'IT',      '2021-11-05', 68000.00);

SET IDENTITY_INSERT Employees OFF;
GO

/* ============================================================
   SECTION 1: JOINS
   ============================================================ */

-- Q1. INNER JOIN: Orders that have a matching customer.
SELECT
    o.OrderID,
    o.OrderDate,
    o.TotalAmount,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email
FROM Orders AS o
INNER JOIN Customers AS c
    ON o.CustomerID = c.CustomerID
ORDER BY o.OrderID;
GO

-- Q2. LEFT JOIN: All customers, including customers without orders.
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers AS c
LEFT JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;
GO

-- Q3. RIGHT JOIN: All orders, including the guest order.
SELECT
    o.OrderID,
    o.OrderDate,
    o.TotalAmount,
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName
FROM Customers AS c
RIGHT JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;
GO

-- Q4. FULL OUTER JOIN: All customers and all orders.
-- SQL Server supports FULL OUTER JOIN natively.
SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.OrderID,
    o.OrderDate,
    o.TotalAmount
FROM Customers AS c
FULL OUTER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerID, o.OrderID;
GO

/* ============================================================
   SECTION 2: SUBQUERIES
   ============================================================ */

-- Q5. Customers who placed orders greater than the average order amount.
SELECT DISTINCT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.Email
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
ORDER BY c.CustomerID;
GO

-- Q5 Bonus: Show qualifying orders and the average order amount.
SELECT
    o.OrderID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    o.TotalAmount,
    (SELECT ROUND(AVG(TotalAmount), 2) FROM Orders) AS AverageOrderAmount
FROM Orders AS o
INNER JOIN Customers AS c
    ON o.CustomerID = c.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders)
ORDER BY o.TotalAmount DESC;
GO

-- Q6. Employees earning above the average salary.
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Department,
    Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;
GO

-- Q6 Bonus: Show how far each qualifying employee is above average.
SELECT
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Salary,
    ROUND((SELECT AVG(Salary) FROM Employees), 2) AS AverageSalary,
    ROUND(Salary - (SELECT AVG(Salary) FROM Employees), 2) AS AboveAverageBy
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees)
ORDER BY Salary DESC;
GO

/* ============================================================
   SECTION 3: DATE FUNCTIONS
   ============================================================ */

-- Q7. Extract year and month from OrderDate.
SELECT
    OrderID,
    OrderDate,
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonthNumber,
    DATENAME(MONTH, OrderDate) AS OrderMonthName,
    CONCAT(
        YEAR(OrderDate), '-',
        RIGHT('0' + CAST(MONTH(OrderDate) AS VARCHAR(2)), 2)
    ) AS YearMonth
FROM Orders
ORDER BY OrderDate;
GO

-- Q8. Calculate days between OrderDate and today's date.
SELECT
    OrderID,
    OrderDate,
    CAST(GETDATE() AS DATE) AS Today,
    DATEDIFF(DAY, OrderDate, CAST(GETDATE() AS DATE)) AS DaysSinceOrder,
    ROUND(
        DATEDIFF(DAY, OrderDate, CAST(GETDATE() AS DATE)) / 30.0,
        1
    ) AS ApproxMonthsAgo
FROM Orders
ORDER BY DaysSinceOrder;
GO

-- Q9. Format OrderDate as DD-MMM-YYYY.
SELECT
    OrderID,
    OrderDate AS RawDate,
    FORMAT(OrderDate, 'dd-MMM-yyyy') AS FormattedDate,
    FORMAT(OrderDate, 'dddd, dd MMMM yyyy') AS LongFormattedDate
FROM Orders
ORDER BY OrderDate;
GO

/* ============================================================
   SECTION 4: STRING FUNCTIONS
   ============================================================ */

-- Q10. Combine first and last names.
SELECT
    CustomerID,
    FirstName,
    LastName,
    CONCAT(FirstName, ' ', LastName) AS FullName,
    CONCAT(FirstName, ' ', LastName) AS FullNameAlt,
    CONCAT(LastName, ', ', FirstName) AS NameLastFirst
FROM Customers;
GO

-- Q11. Replace part of a string.
SELECT
    CustomerID,
    FirstName AS OriginalFirstName,
    REPLACE(FirstName, 'John', 'Jonathan') AS ReplacedFirstName,
    REPLACE(Email, '@email.com', '@company.org') AS ReplacedEmail
FROM Customers;
GO

-- Q12. Convert first names to uppercase and last names to lowercase.
SELECT
    CustomerID,
    UPPER(FirstName) AS FirstNameUpper,
    LOWER(LastName) AS LastNameLower,
    CONCAT(UPPER(FirstName), ' ', LOWER(LastName)) AS StyledFullName
FROM Customers;
GO

-- Q13. Remove leading and trailing spaces from Email.
-- LEN normally ignores trailing spaces in SQL Server.
-- Appending '#' makes trailing spaces count in the raw length.
SELECT
    CustomerID,
    CONCAT('[', Email, ']') AS RawEmailWithBrackets,
    CONCAT('[', LTRIM(RTRIM(Email)), ']') AS TrimmedEmail,
    LEN(Email + '#') - 1 AS RawLength,
    LEN(LTRIM(RTRIM(Email)) + '#') - 1 AS TrimmedLength,
    (LEN(Email + '#') - 1)
      - (LEN(LTRIM(RTRIM(Email)) + '#') - 1) AS SpacesRemoved
FROM Customers
WHERE Email <> LTRIM(RTRIM(Email));
GO

-- Full table view with cleaned email values.
SELECT
    CustomerID,
    LTRIM(RTRIM(Email)) AS CleanEmail
FROM Customers;
GO

/* ============================================================
   SECTION 5: WINDOW FUNCTIONS
   ============================================================ */

-- Q14. Running total of all orders.
SELECT
    OrderID,
    OrderDate,
    TotalAmount,
    SUM(TotalAmount) OVER
    (
        ORDER BY OrderDate, OrderID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM Orders
ORDER BY OrderDate, OrderID;
GO

-- Q14 Bonus: Running total for each customer.
SELECT
    CustomerID,
    OrderID,
    OrderDate,
    TotalAmount,
    SUM(TotalAmount) OVER
    (
        PARTITION BY CustomerID
        ORDER BY OrderDate, OrderID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotalPerCustomer
FROM Orders
ORDER BY CustomerID, OrderDate;
GO

-- Q15. Rank orders by TotalAmount.
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    TotalAmount,
    RANK() OVER (ORDER BY TotalAmount DESC) AS RankWithGaps,
    DENSE_RANK() OVER (ORDER BY TotalAmount DESC) AS DenseRank,
    ROW_NUMBER() OVER (ORDER BY TotalAmount DESC, OrderID) AS RowNum
FROM Orders
ORDER BY TotalAmount DESC, OrderID;
GO

/* ============================================================
   SECTION 6: CASE EXPRESSIONS
   ============================================================ */

-- Q16. Assign a discount based on TotalAmount.
SELECT
    OrderID,
    CustomerID,
    TotalAmount,
    CASE
        WHEN TotalAmount > 1000 THEN '10% Discount'
        WHEN TotalAmount > 500  THEN '5% Discount'
        ELSE 'No Discount'
    END AS DiscountCategory,
    CASE
        WHEN TotalAmount > 1000 THEN ROUND(TotalAmount * 0.10, 2)
        WHEN TotalAmount > 500  THEN ROUND(TotalAmount * 0.05, 2)
        ELSE 0.00
    END AS DiscountAmount,
    CASE
        WHEN TotalAmount > 1000 THEN ROUND(TotalAmount * 0.90, 2)
        WHEN TotalAmount > 500  THEN ROUND(TotalAmount * 0.95, 2)
        ELSE TotalAmount
    END AS FinalPayableAmount
FROM Orders
ORDER BY TotalAmount DESC;
GO

-- Q17. Categorize employee salaries as High, Medium, or Low.
SELECT
    EmployeeID,
    CONCAT(FirstName, ' ', LastName) AS EmployeeName,
    Department,
    Salary,
    CASE
        WHEN Salary >= 65000 THEN 'High'
        WHEN Salary >= 50000 THEN 'Medium'
        ELSE 'Low'
    END AS SalaryBand
FROM Employees
ORDER BY Salary DESC;
GO

-- Q17 Bonus: Count employees in each salary band.
SELECT
    CASE
        WHEN Salary >= 65000 THEN 'High'
        WHEN Salary >= 50000 THEN 'Medium'
        ELSE 'Low'
    END AS SalaryBand,
    COUNT(*) AS EmployeeCount,
    MIN(Salary) AS MinSalary,
    MAX(Salary) AS MaxSalary,
    ROUND(AVG(Salary), 2) AS AvgSalary
FROM Employees
GROUP BY
    CASE
        WHEN Salary >= 65000 THEN 'High'
        WHEN Salary >= 50000 THEN 'Medium'
        ELSE 'Low'
ORDER BY MinSalary DESC;
GO

/* ============================================================
   END OF DATA TRANSFORMER PROJECT
   ============================================================ */
