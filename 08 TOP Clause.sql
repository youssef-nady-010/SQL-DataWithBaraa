/*
    =================
    == TOP & LIMIT ==
    =================
    - used to return the first n rows on the table

    TOP: used in the SQL Server
*/

USE SalesDB;


-- get the first 2 orders
SELECT TOP 2 *
FROM Sales.Orders;


-- get the first 2 orders
SELECT TOP 2 *
FROM Sales.Employees;


-- get the top employee that get highest sales
SELECT TOP 1 *
FROM Sales.Employees
ORDER BY Salary DESC;
