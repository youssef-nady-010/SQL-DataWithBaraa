/*
	================
	== SubQueries ==
	================
	- is a query inside the main query 

	- categories
	--------------------
	1) non-correlated subquery 
	2) correlated subquery 
	
	- result types 
	----------------
	1) scalar subquery: it returns only one single value 
	2) row subquery: it can return multiple rows 
	3) table subquery: return multiple rows and multiple columns 

	where the subquery can be used within the main query
	--------------------------------------------------------
	1) SELECT: 
	2) FROM: 
	3) JOIN: 
	4) WHERE: with [comparison operators, logical operators]

	-- ANY: Compares a value with any value returned by a subquery; true if at least one comparison is true.
	WHERE salary > ANY (SELECT salary FROM employees WHERE department = 'IT');

	-- ALL: Compares a value with every value returned by a subquery; true only if every comparison is true.
	WHERE salary > ALL (SELECT salary FROM employees WHERE department = 'IT');
*/


USE SalesDB;


-- scalar query example [single value, one row, and one column]
SELECT 
	AVG(Sales) AS AverageSales
FROM Sales.Orders;


-- row subquery: return multiple rows and single column
SELECT
	CustomerID
FROM Sales.Orders;


-- table subquery: return multiple rows and multiple columns 
SELECT 
	CustomerID,
	OrderID,
	Sales
FROM Sales.Orders;


-------------------------------
-- subquery in 'FROM' clause --
-------------------------------
-- used as temporary table of the main query 


-- find the products that have a price higher than the average price of all products 
-- main query 
SELECT *
FROM (
	-- subquery 
	SELECT 
		ProductID,
		Price,
		AVG(Price) OVER() AveragePrice
	FROM Sales.Products
) AS t
WHERE Price > AveragePrice
ORDER BY Price;


-- rank the customers on their total amount of sales
SELECT
	*,
	RANK() OVER(ORDER BY TotalSales DESC) ASCustomerRank
FROM (
	SELECT
		CustomerID,
		SUM(Sales) AS TotalSales
	FROM Sales.Orders
	GROUP BY CustomerID
) t



/*
	---------------------------------
	-- subquery in 'SELECT' clause --
	---------------------------------
	- used to aggregate data side by side with the main query's data, allowing for direct comparison 
	- must return a single value for each row of the main query 
	- commonly used to show aggregate/calculated values alongside main-query columns
	- syntax
		SELECT 
			column_name,
			(SELECT column_name FROM table2 WHERE condition) AS subquery_alias
		FROM table1;
*/

-- show the product IDs, product names, prices, and the total number of orders 
SELECT 
	ProductID,
	Product,
	Price,
	( SELECT COUNT(*) FROM Sales.Orders ) AS TotalOrders
FROM Sales.Products;


/*
	-------------------------------
	-- subquery in 'JOIN' clause --
	-------------------------------
	- used to prepare the data (filtering and aggregation) before joining it with other tables
*/

-- show all customer details and find the total orders of each customer
SELECT
	*
FROM Sales.Customers AS c
LEFT JOIN (
	SELECT
		CustomerID,
		COUNT(OrderID) AS TotalOrders
	FROM Sales.Orders
	GROUP BY 
		CustomerID
) o
ON c.CustomerID = o.CustomerID;



/*
	--------------------------------
	-- subquery in 'WHERE' clause --
	--------------------------------
	- used for comlex filtering logic and makes query more flexible and dynamic 
	- only scalar subqueries are allowed to be used 
	- syntax
		SELECT 
			Column1,
			Column2
		FROM table
		WHERE column = ( SELECT column FROM table2 WHERE condition )
*/


-- find the products that have a price higher than the average price of all products
SELECT *
FROM Sales.Products
WHERE Price > (
	SELECT 
		AVG(Price) AS AveragePrice
	FROM Sales.Products
)


-- show the details of orders made by customers in Germany 
SELECT 
	*
FROM Sales.Orders
WHERE CustomerID IN (
	SELECT CustomerID
	FROM Sales.Customers
	WHERE Country = 'Germany'
)


-- show the details of orders made by customers in Germany 
SELECT 
	*
FROM Sales.Orders
WHERE CustomerID NOT IN (
	SELECT CustomerID
	FROM Sales.Customers
	WHERE Country != 'Germany'
)


-- find female employees whose salaries are greater than the salaries of any male employees
SELECT
	EmployeeID,
	FirstName,
	Gender,
	Salary
FROM Sales.Employees
WHERE 
	Gender = 'F'
	AND 
	Salary > ANY ( SELECT Salary FROM Sales.Employees WHERE Gender = 'M' );


-- show all customer details and find the total orders of each customer
SELECT
	*,
	( SELECT COUNT(*) FROM Sales.Orders AS o WHERE o.CustomerID = c.CustomerID) AS TotalOrders
FROM Sales.Customers AS c;


/* 
	-------------------------------------------
	-- Non-correlated subquery
	-- Runs independently from the main query.
	-------------------------------------------
*/

-- Customers with a score above the average customer score.
SELECT *
FROM Sales.Customers
WHERE Score > (
    SELECT AVG(Score)
    FROM Sales.Customers
);

-- Products priced above the average product price.
SELECT *
FROM Sales.Products
WHERE Price > (
    SELECT AVG(Price)
    FROM Sales.Products
);


/* 
	-----------------------------------------
	-- Correlated subquery
	-- Relies on values from the main query.
	-----------------------------------------
*/

-- Employees who earn more than the average salary in their department.
SELECT *
FROM Sales.Employees e
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Sales.Employees
    WHERE Department = e.Department
);

-- Customers who have placed at least one order.
SELECT *
FROM Sales.Customers c
WHERE EXISTS (
    SELECT 1
    FROM Sales.Orders o
    WHERE o.CustomerID = c.CustomerID
);

-- Products that have never been ordered.
SELECT *
FROM Sales.Products p
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales.Orders o
    WHERE o.ProductID = p.ProductID
);


/* 
	----------------------------------------------
	-- Subquery in the EXISTS clause
	----------------------------------------------
	- Checks if a subquery returns any rows.

	-- Syntax:
		SELECT column1, column2, ...
		FROM Table2
		WHERE EXISTS (
			SELECT 1
			FROM Table1
		);
*/

/* ---------------------------------
-- Example: return customers who have
-- placed at least one order.
---------------------------------- */

SELECT *
FROM Sales.Customers c
WHERE EXISTS (
    SELECT 1
    FROM Sales.Orders o
    WHERE o.CustomerID = c.CustomerID
);


/* ---------------------------------
-- Example: return products that have
-- never been ordered.
---------------------------------- */

SELECT *
FROM Sales.Products p
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales.Orders o
    WHERE o.ProductID = p.ProductID
);


/* ---------------------------------
-- Example: return employees who have
-- made at least one sale.
---------------------------------- */

SELECT *
FROM Sales.Employees e
WHERE EXISTS (
    SELECT 1
    FROM Sales.Orders o
    WHERE o.SalesPersonID = e.EmployeeID
);


/* ---------------------------------
-- Example: return products that were
-- ordered by any customer.
---------------------------------- */

SELECT *
FROM Sales.Products p
WHERE EXISTS (
    SELECT 1
    FROM Sales.Orders o
    INNER JOIN Sales.Customers c
        ON o.CustomerID = c.CustomerID
    WHERE o.ProductID = p.ProductID
);
