/*
    ==============================
    == Advantages ==
    ==============================

    - Reusable:
      Write once and use many times.

    - Performance:
      SQL Server can reuse cached execution plans, which may improve
      performance in some cases.

    - Secure:
      Control who can execute the procedure by managing permissions.

    - Parameters:
      Can accept different input values, allowing the same procedure
      to work with different data.

    - Easy to maintain:
      Keep related SQL logic in one place.

    - Useful for ETL:
      Good for data loading, transformations, validation, logging,
      incremental loading, and error handling.
*/


/*
    ==============================
    == Disadvantages ==
    ==============================

    - Can be hard to maintain:
      Large or poorly designed procedures can become complicated.

    - Database dependent:
      Stored Procedure syntax and features can vary between
      different database management systems.

    - Harder to test:
      Complex procedures can be difficult to test.

    - Harder to debug:
      Debugging complex database logic can sometimes be more
      difficult than debugging application code.

    - Can be overused:
      Don't put all application logic inside Stored Procedures.
*/


USE SalesDB;
GO


/*
    ======================
    == Stored Procedure ==
    ======================

    - A Stored Procedure is a saved collection of SQL statements
      stored inside the database.

    - You can execute the Stored Procedure whenever you need it.

    - Think of it as a function-like object in SQL:

        input  -> parameters
        logic  -> SQL statements
        output -> result / modified data

    - Stored Procedures can contain:
        SELECT
        INSERT
        UPDATE
        DELETE
        IF / ELSE
        WHILE
        Variables
        Temporary Tables
        Transactions
        Error Handling
        Other Stored Procedures

    - In Data Warehouse / ETL projects, Stored Procedures are commonly
      used to organize and execute ETL steps such as:
        * Loading data from Bronze to Silver
        * Cleaning and transforming data
        * Loading data from Silver to Gold
        * Incremental loading
        * Data validation
        * Logging ETL operations
        * Error handling

    - Keep Stored Procedures focused on a specific database operation
      or ETL task instead of creating one huge procedure.
*/


---------------------------------------------------------------------------------------------------------
-- We locate our stored procedures:
-- Object Explorer -> Database -> Programmability -> Stored Procedures
---------------------------------------------------------------------------------------------------------


---------------------------------------------------------------------------------
-- For USA customers, find the total number of customers and the average score
---------------------------------------------------------------------------------

-- STEP 1: Write and test the query
SELECT
    COUNT(*) AS TotalCustomers,
    AVG(Score) AS AverageScore
FROM Sales.Customers
WHERE Country = 'USA';


-- STEP 2: Turn the query into a Stored Procedure

CREATE OR ALTER PROCEDURE GetCustomerSummary
AS
BEGIN

    SELECT
        COUNT(*) AS TotalCustomers,
        AVG(Score) AS AverageScore
    FROM Sales.Customers
    WHERE Country = 'USA';

END;
GO


-- STEP 3: Execute the Stored Procedure

EXEC GetCustomerSummary;
GO

-- ========================================================================================

--------------------------------------
-- Stored Procedure With Parameters --
--------------------------------------

-- Parameter:
-- A parameter is a placeholder used to pass a value
-- from the caller to the Stored Procedure.
--
-- Parameters allow the same Stored Procedure to process
-- different input values dynamically.


---------------------------------------------------------------------------------
-- For customers from a specific country, find the total number of customers
-- and the average score
---------------------------------------------------------------------------------

-- STEP 1: Alter the existing Stored Procedure and add a parameter
CREATE OR ALTER PROCEDURE GetCustomerSummary
    @Country NVARCHAR(50)
AS
BEGIN

    SELECT
        COUNT(*) AS TotalCustomers,
        AVG(Score) AS AverageScore
    FROM Sales.Customers
    WHERE Country = @Country;

END;
GO


-- STEP 2: Execute the Stored Procedure with different parameters
EXEC GetCustomerSummary @Country = 'Germany';
GO

EXEC GetCustomerSummary @Country = 'Egypt';
GO


---------------------------------------------------------------------------


--------------------
-- Drop Procedure --
--------------------
DROP PROCEDURE GetCustomerSummary;
GO


---------------------------------------------------------------------------


-------------------
-- Default Value --
-------------------
-- A default parameter automatically uses a predefined value
-- when the caller does not provide a value.
--
-- This makes the parameter optional.

CREATE OR ALTER PROCEDURE GetCustomerSummary
    @Country NVARCHAR(50) = 'USA'
AS
BEGIN

    SELECT
        COUNT(*) AS TotalCustomers,
        AVG(Score) AS AverageScore
    FROM Sales.Customers
    WHERE Country = @Country;

END;
GO


-- Execute without providing @Country.
-- The default value 'USA' will be used.

EXEC GetCustomerSummary;
GO


-- Provide a different value.
-- The provided value 'Egypt' overrides the default value.

EXEC GetCustomerSummary @Country = 'Egypt';
GO


----------------------------------------------------------------------


--------------------------------------------
-- Stored Procedure - Multiple Statements --
--------------------------------------------
-- A Stored Procedure can contain multiple SQL statements
-- that are executed together when the procedure is called.
-- Must add semicolon at the end of each SQL statement 
-- A Stored Procedure can also return multiple result sets.

CREATE OR ALTER PROCEDURE GetCustomerSales
    @CustomerID INT
AS
BEGIN

    -- Statement 1: Get customer information

    SELECT *
    FROM Sales.Customers
    WHERE CustomerID = @CustomerID;


    -- Statement 2: Get customer's orders

    SELECT *
    FROM Sales.Orders
    WHERE CustomerID = @CustomerID;


    -- Statement 3: Calculate total number of orders
    -- and total sales

    SELECT 
        @CustomerID AS CustomerID,
        COUNT(*) AS TotalOrders,
        SUM(Sales) AS TotalSales
    FROM Sales.Orders
    WHERE CustomerID = @CustomerID;

END;
GO


-- Execute the Stored Procedure

EXEC GetCustomerSales @CustomerID = 100;
GO

-----------------------------------------------------------------------------------------------------------

----------------------------------
-- Stored Procedure - Variables -- 
----------------------------------
-- placeholders used to store values to be used later in the procedure 
-- 'parameters' pass values into a stored procedure or return values back to the caller
-- 'variables' temporarily store and manipulate data during its execution 

-- total customers from Germary = 2
-- average score from Germany = 425 

CREATE OR ALTER PROCEDURE GetCustomerSummary
    @Country NVARCHAR(50) = 'USA'
AS 
BEGIN 

    -- Declare variables
    DECLARE @TotalCustomers INT,
            @AverageScore FLOAT;


    -- Assign values to variables
    SELECT
        @TotalCustomers = COUNT(*),
        @AverageScore = AVG(Score)
    FROM Sales.Customers
    WHERE Country = @Country;


    -- Display customer summary
    PRINT 'Total Customers from ' 
          + @Country 
          + ': ' 
          + CAST(@TotalCustomers AS NVARCHAR);

    PRINT 'Average Score from ' 
          + @Country 
          + ': ' 
          + CAST(@AverageScore AS NVARCHAR);


    -- Calculate total orders and total sales
    SELECT 
        COUNT(o.OrderID) AS TotalOrders,
        SUM(o.Sales) AS TotalSales
    FROM Sales.Orders AS o
    INNER JOIN Sales.Customers AS c
        ON o.CustomerID = c.CustomerID
    WHERE c.Country = @Country;

END;
GO


-- Execute using the default value: USA
EXEC GetCustomerSummary;
GO


-- Execute using Germany
EXEC GetCustomerSummary @Country = 'Germany';
GO
