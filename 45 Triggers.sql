/*
    =============
    == Trigger == 
    =============
    - A trigger is a special type of stored procedure that automatically executes when a specific event happens on a table or view.
    - Trigger = automatic SQL code that runs when a specific database event occurs
    - A common use case is auditing/logging—for example, automatically recording who/what was inserted, updated, or deleted.
    - common trigger events
        INSERT
        UPDATE
        DELETE
    - SQL Server provides special virtual tables inside triggers
        INSERTED: contains the new rows
        DELETED: contains the old/deleted roes
*/

USE SalesDB;
GO

-- Create log table
CREATE TABLE Sales.EmployeeLogs (
    LogID INT IDENTITY(1, 1) PRIMARY KEY,
    EmployeeID INT,
    LogMessage VARCHAR(100),
    LogDate DATE
);
GO

-- Create the trigger on Employees table
CREATE TRIGGER trg_afterInsertEmployee
ON Sales.Employees
AFTER INSERT
AS
BEGIN
    INSERT INTO Sales.EmployeeLogs (EmployeeID, LogMessage, LogDate)
    SELECT
        EmployeeID,
        'New Employee Added = ' + CAST(EmployeeID AS NVARCHAR),
        GETDATE()
    FROM INSERTED;
END;
GO

-- insert new records
INSERT INTO Sales.EmployeeLogs
    (EmployeeID, LogMessage, LogDate)
VALUES
    (41, 'New Employee Added = 41', GETDATE()),
    (42, 'New Employee Added = 42', GETDATE()),
    (43, 'New Employee Added = 43', GETDATE()),
    (44, 'New Employee Added = 44', GETDATE());


-- show the result 
SELECT *
FROM  Sales.EmployeeLogs ;
GO


-- delete trigger 
DROP TRIGGER IF EXISTS trg_afterInsertEmployee;
GO