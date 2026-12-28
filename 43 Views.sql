/*
	===========
	== Views == 
	===========
	- A View is a virtual table based on the result of a SQL query, without storing the data in database
	- views are persisted SQL queries in the database 
	- table stores the data, and table is hard to maintains, that is faster response than view
	- view stored the saved query that shows data, easy to maintain, slower response than table 
	-- syntax
		CREATE VIEW view_name AS
		(
			SELECT column1, column2
			FROM table_name
			WHERE condition;
		)

	-- if a table or view is created without specifying a schema, it defaults to the DBO
*/

USE SalesDB;


-- find the total of sales of each month using aggregation functions 
SELECT 
	YEAR(OrderDate) AS OrderYear,
	MONTH(OrderDate) AS OrderMonth,
	SUM(Sales) AS TotalSales
FROM Sales.Orders 
GROUP BY 
	YEAR(OrderDate),
	MONTH(OrderDate)
ORDER BY 
	OrderYear ASC,
	OrderMonth ASC;


-- find the total of sales of each month using Aggregation 
SELECT 
	DATETRUNC(MONTH, OrderDate) AS OrderMonth,
	SUM(Sales) AS TotalSales
FROM Sales.Orders 
GROUP BY DATETRUNC(MONTH, OrderDate);



-- find the running total of sales of each month using CTEs
-- find tje total number of orders 
-- find the total number of quantities 
------ these are easy with the monthly level 
WITH CTE_Monthly_Sumary AS (
	SELECT 
		DATETRUNC(MONTH, OrderDate) AS OrderMonth,
		SUM(Sales) AS TotalSales,
		COUNT(OrderID) AS TotalOrders,
		SUM(Quantity) AS TotalQuantities
	FROM Sales.Orders 
	GROUP BY DATETRUNC(MONTH, OrderDate)
)
SELECT 
	OrderMonth,
	TotalSales,
	TotalOrders,
	TotalQuantities,
	SUM(TotalSales) OVER(ORDER BY OrderMonth) AS RunningTotal 
FROM CTE_Monthly_Sumary;

-----------------------------------------

-- creating the view 
CREATE VIEW Sales.V_Monthly_Summary AS
(
	SELECT 
		DATETRUNC(MONTH, OrderDate) AS OrderMonth,
		SUM(Sales) AS TotalSales,
		COUNT(OrderID) AS TotalOrders,
		SUM(Quantity) AS TotalQuantities
	FROM Sales.Orders 
	GROUP BY DATETRUNC(MONTH, OrderDate)
)


-- creating the view 
CREATE VIEW V_Monthly_Summary AS
(
	SELECT 
		DATETRUNC(MONTH, OrderDate) AS OrderMonth,
		SUM(Sales) AS TotalSales,
		COUNT(OrderID) AS TotalOrders,
		SUM(Quantity) AS TotalQuantities
	FROM Sales.Orders 
	GROUP BY DATETRUNC(MONTH, OrderDate)
)


-- to find the view: open object explorer -> select the DB -> select the views
SELECT * FROM V_Monthly_Summary


-- create the view inside the specified schema 
SELECT * FROM Sales.V_Monthly_Summary


-- drop existing view
DROP VIEW V_Monthly_Summary;


-- View does not exist → CREATE the view.
-- View already exists → ALTER (update) the view.
CREATE OR ALTER VIEW Sales.V_Monthly_Summary AS
(
	SELECT 
		DATETRUNC(MONTH, OrderDate) AS OrderMonth,
		SUM(Sales) AS TotalSales,
		COUNT(OrderID) AS TotalOrders
	FROM Sales.Orders 
	GROUP BY DATETRUNC(MONTH, OrderDate)
)


-- show the new data after update 
SELECT * 
FROM  Sales.V_Monthly_Summary;


-------------------------------------------------------------

/*
	provide a view that combines details from 
	orders, products, customers, and exmployees
*/

CREATE VIEW Sales.V_Order_Details AS 
(
SELECT 
	o.OrderID, 
	o.OrderDate,
	p.Product,
	p.Category,
	CONCAT_WS(' ', 
		COALESCE(c.FirstName, ''), 
		COALESCE(c.LastName, '')
	) AS CustomerName,
	c.Country AS CustomerCountry,
	CONCAT_WS(' ', 
		COALESCE(e.FirstName, ''), 
		COALESCE(e.LastName, '')
	) AS EmployeeName,
	e.Department,
	o.Sales,
	o.Quantity
FROM Sales.Orders AS o
LEFT JOIN Sales.Products AS p 
	ON p.ProductID = o.ProductID
LEFT JOIN Sales.Customers AS c
	ON c.CustomerID = o.CustomerID
LEFT JOIN Sales.Employees AS e
	ON e.EmployeeID = o.SalesPersonID
);

-- access the view results
SELECT * 
FROM Sales.V_Order_Details;


-----------------------------------------------
-----------------------------------------------------------
-- example about row level security 'hide data from USA' --
-- protect few rows from the 'USA'
-- views are used to provide security to our data, whether protect our columns or rows 
-----------------------------------------------------------
-- provide a view for the EU sales team that combines 
-- details from all tables and excludes data related to the USA
CREATE OR ALTER VIEW Sales.V_Order_Details_EU AS (
	SELECT 
		o.OrderID, 
		o.OrderDate,
		p.Product,
		p.Category,
		CONCAT_WS(' ', 
			COALESCE(c.FirstName, ''), 
			COALESCE(c.LastName, '')
		) AS CustomerName,
		c.Country AS CustomerCountry,
		CONCAT_WS(' ', 
			COALESCE(e.FirstName, ''), 
			COALESCE(e.LastName, '')
		) AS EmployeeName,
		e.Department,
		o.Sales,
		o.Quantity
	FROM Sales.Orders AS o
	LEFT JOIN Sales.Products AS p 
		ON p.ProductID = o.ProductID
	LEFT JOIN Sales.Customers AS c
		ON c.CustomerID = o.CustomerID
	LEFT JOIN Sales.Employees AS e
		ON e.EmployeeID = o.SalesPersonID
	WHERE c.Country != 'USA'
);

-- show the view results 
SELECT *
FROM Sales.V_Order_Details_EU
ORDER BY CustomerCountry;


-------------------------------------------------

/*
	Views can be used as data marts in data warehouse system, because they
	provide a flexible and efficient way to present data 
*/


