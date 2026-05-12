/*============================================================================
  File:     adven.sql (PostgreSQL version)

  Summary:  Creates additional tables and objects for the workshop. Converted
            from SQL Server T-SQL to PostgreSQL syntax.
============================================================================*/

-- ------------ Drop existing functions/procedures if they exist -----------

DROP FUNCTION IF EXISTS usp_update_author_login(INT, VARCHAR, VARCHAR, VARCHAR, TIMESTAMP, BOOLEAN);
DROP FUNCTION IF EXISTS usp_update_author_personal_info(INT, VARCHAR, DATE, CHAR, CHAR);
DROP FUNCTION IF EXISTS usp_get_bill_of_materials(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_get_author_managers(INT);
DROP FUNCTION IF EXISTS usp_get_manager_authors(INT);
DROP FUNCTION IF EXISTS usp_get_where_used_product_id(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_log_error();
DROP FUNCTION IF EXISTS usp_print_error();
DROP FUNCTION IF EXISTS usp_delete_author(INT);
DROP FUNCTION IF EXISTS usp_get_product_data();
DROP FUNCTION IF EXISTS ufn_get_accounting_end_date();
DROP FUNCTION IF EXISTS ufn_get_accounting_start_date();
DROP FUNCTION IF EXISTS ufn_get_document_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_purchase_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_sales_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_leading_zeros(INT);
DROP FUNCTION IF EXISTS ufn_calculate_customer_lifetime_value(INT);

-- ------------ Drop tables if they exist -----------

DROP TABLE IF EXISTS Author CASCADE;
DROP TABLE IF EXISTS Person CASCADE;
DROP TABLE IF EXISTS BillOfMaterials CASCADE;
DROP TABLE IF EXISTS Product CASCADE;
DROP TABLE IF EXISTS DatabaseLog CASCADE;
DROP TABLE IF EXISTS ErrorLog CASCADE;
DROP TABLE IF EXISTS Members CASCADE;
DROP TABLE IF EXISTS Shopping CASCADE;
DROP TABLE IF EXISTS Coupons CASCADE;
DROP TABLE IF EXISTS ProductSaleRegions CASCADE;
DROP TABLE IF EXISTS ProductSales CASCADE;

-- Drop views if they exist
DROP VIEW IF EXISTS VwTopMembers;
DROP VIEW IF EXISTS VwOpenCoupons;
DROP VIEW IF EXISTS VwCustomerShopping;
DROP VIEW IF EXISTS VwRegionalSales;

-- ------------ Create tables -----------

CREATE TABLE Author (
    BusinessEntityID SERIAL NOT NULL,
    NationalIDNumber VARCHAR(15) NOT NULL,
    LoginID VARCHAR(256) NOT NULL,
    OrganizationNode VARCHAR(50) NULL,
    JobTitle VARCHAR(50) NOT NULL,
    BirthDate DATE NOT NULL,
    MaritalStatus CHAR(1) NOT NULL,
    Gender CHAR(1) NOT NULL,
    HireDate DATE NOT NULL,
    VacationHours SMALLINT NOT NULL DEFAULT 0,
    CurrentFlag BOOLEAN NOT NULL DEFAULT TRUE,
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE Person (
    BusinessEntityID INT NOT NULL,
    PersonType CHAR(2) NOT NULL,
    NameStyle BOOLEAN NOT NULL DEFAULT FALSE,
    Title VARCHAR(8) NULL,
    FirstName VARCHAR(100) NOT NULL,
    MiddleName VARCHAR(100) NULL,
    LastName VARCHAR(100) NOT NULL,
    Suffix VARCHAR(10) NULL,
    EmailPromotion INT NOT NULL DEFAULT 0,
    AdditionalContactInfo TEXT NULL,
    Demographics TEXT NULL,
    rowguid UUID NOT NULL DEFAULT gen_random_uuid(),
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE BillOfMaterials (
    BillOfMaterialsID SERIAL NOT NULL,
    ProductAssemblyID INT NULL,
    ComponentID INT NOT NULL,
    StartDate TIMESTAMP NOT NULL DEFAULT NOW(),
    EndDate TIMESTAMP NULL,
    UnitMeasureCode CHAR(3) NOT NULL,
    BOMLevel SMALLINT NOT NULL,
    PerAssemblyQty DECIMAL(8,2) NOT NULL DEFAULT 1.00,
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE Product (
    ProductID SERIAL NOT NULL,
    Name VARCHAR(100) NOT NULL,
    ProductNumber VARCHAR(25) NOT NULL,
    MakeFlag BOOLEAN NOT NULL DEFAULT TRUE,
    FinishedGoodsFlag BOOLEAN NOT NULL DEFAULT TRUE,
    Color VARCHAR(15) NULL,
    SafetyStockLevel SMALLINT NOT NULL,
    ReorderPoint SMALLINT NOT NULL,
    StandardCost NUMERIC(19,4) NOT NULL,
    ListPrice NUMERIC(19,4) NOT NULL,
    Size VARCHAR(5) NULL,
    SizeUnitMeasureCode CHAR(3) NULL,
    WeightUnitMeasureCode CHAR(3) NULL,
    Weight DECIMAL(8,2) NULL,
    DaysToManufacture INT NOT NULL,
    ProductLine CHAR(2) NULL,
    Class CHAR(2) NULL,
    Style CHAR(2) NULL,
    ProductSubcategoryID INT NULL,
    ProductModelID INT NULL,
    SellStartDate TIMESTAMP NOT NULL,
    SellEndDate TIMESTAMP NULL,
    DiscontinuedDate TIMESTAMP NULL,
    rowguid UUID NOT NULL DEFAULT gen_random_uuid(),
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE ErrorLog (
    ErrorLogID SERIAL NOT NULL,
    ErrorTime TIMESTAMP NOT NULL DEFAULT NOW(),
    UserName VARCHAR(128) NOT NULL,
    ErrorNumber INT NOT NULL,
    ErrorSeverity INT NULL,
    ErrorState INT NULL,
    ErrorProcedure VARCHAR(126) NULL,
    ErrorLine INT NULL,
    ErrorMessage VARCHAR(4000) NOT NULL
);

CREATE TABLE DatabaseLog (
    DatabaseLogID SERIAL NOT NULL,
    PostTime TIMESTAMP NOT NULL,
    DatabaseUser VARCHAR(128) NOT NULL,
    Event VARCHAR(128) NOT NULL,
    Schema VARCHAR(128) NULL,
    Object VARCHAR(128) NULL,
    TSQL TEXT NOT NULL,
    XmlEvent TEXT NOT NULL
);

CREATE TABLE Members (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    RegistrationDate DATE,
    TotalOrderSum DECIMAL(10,2)
);

CREATE TABLE Shopping (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate TIMESTAMP,
    TotalAmount DECIMAL(10,2),
    Status VARCHAR(20)
);

CREATE TABLE Coupons (
    TicketID INT PRIMARY KEY,
    CustomerID INT,
    OrderID INT,
    IssueDescription TEXT,
    CreatedDate TIMESTAMP,
    ResolvedDate TIMESTAMP,
    Status VARCHAR(20),
    OSUser VARCHAR(10)
);

CREATE TABLE ProductSaleRegions (
    RegionID INT NOT NULL,
    RegionName VARCHAR(50) NOT NULL
);

CREATE TABLE ProductSales (
    SaleID NUMERIC(18,0) NOT NULL,
    ProductID INT NOT NULL,
    SaleDate DATE NOT NULL,
    Quantity NUMERIC(10,0) NOT NULL,
    UnitPrice NUMERIC(9,2) NOT NULL,
    TotalAmount NUMERIC(11,2) NOT NULL,
    CustomerID INT NOT NULL,
    SalePrice NUMERIC(9,2) NULL,
    RegionID NUMERIC(10,0) NULL
);

-- ------------ Add constraints -----------

ALTER TABLE Author ADD CONSTRAINT CK_Author_BirthDate
    CHECK (BirthDate >= '1930-01-01' AND BirthDate <= (NOW() - INTERVAL '18 years')::DATE);

ALTER TABLE Author ADD CONSTRAINT CK_Author_HireDate
    CHECK (HireDate >= '1996-07-01' AND HireDate <= (NOW() + INTERVAL '1 day')::DATE);

ALTER TABLE Author ADD CONSTRAINT CK_Author_VacationHours
    CHECK (VacationHours >= -40 AND VacationHours <= 240);

ALTER TABLE Author ADD CONSTRAINT PK_Author_BusinessEntityID PRIMARY KEY (BusinessEntityID);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_EndDate
    CHECK (EndDate > StartDate OR EndDate IS NULL);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_PerAssemblyQty
    CHECK (PerAssemblyQty >= 1.00);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_ProductAssemblyID
    CHECK (ProductAssemblyID <> ComponentID);

ALTER TABLE BillOfMaterials ADD CONSTRAINT PK_BillOfMaterials_BillOfMaterialsID PRIMARY KEY (BillOfMaterialsID);

ALTER TABLE Product ADD CONSTRAINT CK_Product_DaysToManufacture CHECK (DaysToManufacture >= 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_ListPrice CHECK (ListPrice >= 0.00);
ALTER TABLE Product ADD CONSTRAINT CK_Product_ReorderPoint CHECK (ReorderPoint > 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_SafetyStockLevel CHECK (SafetyStockLevel > 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_SellEndDate CHECK (SellEndDate >= SellStartDate OR SellEndDate IS NULL);
ALTER TABLE Product ADD CONSTRAINT CK_Product_StandardCost CHECK (StandardCost >= 0.00);
ALTER TABLE Product ADD CONSTRAINT CK_Product_Weight CHECK (Weight > 0.00);
ALTER TABLE Product ADD CONSTRAINT PK_Product_ProductID PRIMARY KEY (ProductID);

ALTER TABLE DatabaseLog ADD CONSTRAINT PK_DatabaseLog_DatabaseLogID PRIMARY KEY (DatabaseLogID);
ALTER TABLE ErrorLog ADD CONSTRAINT PK_ErrorLog_ErrorLogID PRIMARY KEY (ErrorLogID);

-- ------------ Create indexes -----------

CREATE UNIQUE INDEX AK_Author_LoginID ON Author (LoginID);
CREATE UNIQUE INDEX AK_Author_NationalIDNumber ON Author (NationalIDNumber);
CREATE UNIQUE INDEX AK_Person_rowguid ON Person (rowguid);
CREATE INDEX IX_Person_LastName_FirstName_MiddleName ON Person (LastName, FirstName, MiddleName);
CREATE INDEX IX_Author_OrganizationNode ON Author (OrganizationNode);
CREATE UNIQUE INDEX AK_BillOfMaterials_ProductAssemblyID_ComponentID_StartDate
    ON BillOfMaterials (ProductAssemblyID, ComponentID, StartDate);
CREATE INDEX IX_BillOfMaterials_UnitMeasureCode ON BillOfMaterials (UnitMeasureCode);
CREATE UNIQUE INDEX AK_Product_Name ON Product (Name);
CREATE UNIQUE INDEX AK_Product_ProductNumber ON Product (ProductNumber);
CREATE UNIQUE INDEX AK_Product_rowguid ON Product (rowguid);

-- ------------ Create views -----------

CREATE VIEW VwTopMembers AS
SELECT CustomerID, FirstName, LastName, TotalSpent
FROM (
    SELECT
        c.CustomerID,
        c.FirstName,
        c.LastName,
        SUM(o.TotalAmount) AS TotalSpent,
        NTILE(2) OVER (ORDER BY SUM(o.TotalAmount) DESC) AS tile
    FROM Members c
    JOIN Shopping o ON c.CustomerID = o.CustomerID
    GROUP BY c.CustomerID, c.FirstName, c.LastName
) sub
WHERE tile = 1;

CREATE VIEW VwOpenCoupons AS
SELECT
    t.TicketID,
    c.FirstName,
    c.LastName,
    t.IssueDescription,
    t.CreatedDate,
    (CURRENT_DATE - t.CreatedDate::DATE) AS DaysOpen
FROM Coupons t
JOIN Members c ON t.CustomerID = c.CustomerID
WHERE t.Status = 'Open' AND t.OSUser = CURRENT_USER;

CREATE VIEW VwCustomerShopping AS
SELECT
    o.OrderID,
    c.FirstName || ' ' || c.LastName AS CustomerName,
    o.OrderDate,
    o.TotalAmount,
    o.Status,
    FORMAT(
        'Hi, %s! Your order #%s for $%s will be shipped shortly. Thank you!',
        c.FirstName,
        o.OrderID::VARCHAR,
        o.TotalAmount::VARCHAR
    ) AS GreetingMessage
FROM Shopping o
JOIN Members c ON c.CustomerID = o.CustomerID;

CREATE VIEW VwRegionalSales (RegionName, RegionSalesSum) AS
SELECT
    CASE RegionID::INT
        WHEN 1 THEN 'North America'
        WHEN 2 THEN 'Europe'
        WHEN 3 THEN 'Asia'
        WHEN 4 THEN 'South America'
        WHEN 5 THEN 'Africa'
        WHEN 6 THEN 'Australia'
        WHEN 7 THEN 'Middle East'
        WHEN 8 THEN 'Central America'
        WHEN 9 THEN 'Eastern Europe'
        WHEN 10 THEN 'Western Europe'
        ELSE 'Unknown'
    END AS RegionName,
    SUM(Quantity * SalePrice) AS RegionSalesSum
FROM ProductSales
GROUP BY RegionID;

-- ------------ Create functions -----------

CREATE OR REPLACE FUNCTION ufn_get_accounting_end_date()
RETURNS TIMESTAMP
LANGUAGE sql
AS $$
    SELECT TIMESTAMP '2004-07-01' - INTERVAL '2 milliseconds';
$$;

CREATE OR REPLACE FUNCTION ufn_get_accounting_start_date()
RETURNS TIMESTAMP
LANGUAGE sql
AS $$
    SELECT TIMESTAMP '2003-07-01';
$$;

CREATE OR REPLACE FUNCTION ufn_get_document_status_text(p_status SMALLINT)
RETURNS VARCHAR(16)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret VARCHAR(16);
BEGIN
    v_ret := CASE p_status
        WHEN 1 THEN 'Pending approval'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Obsolete'
        ELSE '** Invalid **'
    END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_purchase_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret VARCHAR(15);
BEGIN
    v_ret := CASE p_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Complete'
        ELSE '** Invalid **'
    END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_sales_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret VARCHAR(15);
BEGIN
    v_ret := CASE p_status
        WHEN 1 THEN 'In process'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Backordered'
        WHEN 4 THEN 'Rejected'
        WHEN 5 THEN 'Shipped'
        WHEN 6 THEN 'Cancelled'
        ELSE '** Invalid **'
    END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_leading_zeros(p_value INT)
RETURNS VARCHAR(8)
LANGUAGE plpgsql
AS $$
DECLARE
    v_return VARCHAR(8);
BEGIN
    v_return := p_value::VARCHAR;
    v_return := REPEAT('0', 8 - LENGTH(v_return)) || v_return;
    RETURN v_return;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_calculate_customer_lifetime_value(p_customer_id INT)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_spent DECIMAL(10,2);
    v_first_order_date DATE;
    v_days_since_first_order INT;
    v_lifetime_value DECIMAL(10,2);
BEGIN
    SELECT
        SUM(TotalAmount),
        MIN(OrderDate::DATE)
    INTO v_total_spent, v_first_order_date
    FROM Shopping
    WHERE CustomerID = p_customer_id AND TRIM(Status) <> 'Refund Requested';

    v_days_since_first_order := (CURRENT_DATE - v_first_order_date);

    IF v_days_since_first_order = 0 THEN
        v_lifetime_value := v_total_spent;
    ELSE
        v_lifetime_value := (v_total_spent / v_days_since_first_order) * 365.25;
    END IF;

    RETURN v_lifetime_value;
END;
$$;

-- ------------ Create stored procedures (as PostgreSQL functions) -----------

CREATE OR REPLACE FUNCTION usp_get_bill_of_materials(
    p_start_product_id INT,
    p_check_date TIMESTAMP
)
RETURNS TABLE (
    ProductAssemblyID INT,
    ComponentID INT,
    ComponentDesc VARCHAR(100),
    TotalQuantity DECIMAL(8,2),
    StandardCost NUMERIC(19,4),
    ListPrice NUMERIC(19,4),
    BOMLevel SMALLINT,
    RecursionLevel INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE BOM_cte AS (
        SELECT b.ProductAssemblyID, b.ComponentID, p.Name AS ComponentDesc,
               b.PerAssemblyQty, p.StandardCost, p.ListPrice, b.BOMLevel, 0 AS RecursionLevel
        FROM BillOfMaterials b
        INNER JOIN Product p ON b.ComponentID = p.ProductID
        WHERE b.ProductAssemblyID = p_start_product_id
          AND p_check_date >= b.StartDate
          AND p_check_date <= COALESCE(b.EndDate, p_check_date)
        UNION ALL
        SELECT b.ProductAssemblyID, b.ComponentID, p.Name,
               b.PerAssemblyQty, p.StandardCost, p.ListPrice, b.BOMLevel, cte.RecursionLevel + 1
        FROM BOM_cte cte
        INNER JOIN BillOfMaterials b ON b.ProductAssemblyID = cte.ComponentID
        INNER JOIN Product p ON b.ComponentID = p.ProductID
        WHERE p_check_date >= b.StartDate
          AND p_check_date <= COALESCE(b.EndDate, p_check_date)
    )
    SELECT b.ProductAssemblyID, b.ComponentID, b.ComponentDesc,
           SUM(b.PerAssemblyQty) AS TotalQuantity,
           b.StandardCost, b.ListPrice, b.BOMLevel, b.RecursionLevel
    FROM BOM_cte b
    GROUP BY b.ComponentID, b.ComponentDesc, b.ProductAssemblyID,
             b.BOMLevel, b.RecursionLevel, b.StandardCost, b.ListPrice
    ORDER BY b.BOMLevel, b.ProductAssemblyID, b.ComponentID;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_author_managers(p_business_entity_id INT)
RETURNS TABLE (
    RecursionLevel INT,
    BusinessEntityID INT,
    FirstName VARCHAR(100),
    LastName VARCHAR(100),
    OrganizationNode VARCHAR(50),
    ManagerFirstName VARCHAR(100),
    ManagerLastName VARCHAR(100)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE EMP_cte AS (
        SELECT e.BusinessEntityID, e.OrganizationNode, p.FirstName, p.LastName, e.JobTitle, 0 AS RecursionLevel
        FROM Author e
        INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
        WHERE e.BusinessEntityID = p_business_entity_id
        UNION ALL
        SELECT e.BusinessEntityID, e.OrganizationNode, p.FirstName, p.LastName, e.JobTitle, cte.RecursionLevel + 1
        FROM Author e
        INNER JOIN EMP_cte cte ON LEFT(e.OrganizationNode, LENGTH(e.OrganizationNode) - 1) = cte.OrganizationNode
        INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
    )
    SELECT cte.RecursionLevel, cte.BusinessEntityID, cte.FirstName, cte.LastName,
           cte.OrganizationNode,
           p.FirstName AS ManagerFirstName, p.LastName AS ManagerLastName
    FROM EMP_cte cte
    INNER JOIN Author e ON LEFT(cte.OrganizationNode, LENGTH(cte.OrganizationNode) - 1) = e.OrganizationNode
    INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
    ORDER BY cte.RecursionLevel, cte.OrganizationNode;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_manager_authors(p_business_entity_id INT)
RETURNS TABLE (
    RecursionLevel INT,
    OrganizationNode VARCHAR(50),
    ManagerFirstName VARCHAR(100),
    ManagerLastName VARCHAR(100),
    BusinessEntityID INT,
    FirstName VARCHAR(100),
    LastName VARCHAR(100)
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE EMP_cte AS (
        SELECT e.BusinessEntityID, e.OrganizationNode, p.FirstName, p.LastName, 0 AS RecursionLevel
        FROM Author e
        INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
        WHERE e.BusinessEntityID = p_business_entity_id
        UNION ALL
        SELECT e.BusinessEntityID, e.OrganizationNode, p.FirstName, p.LastName, cte.RecursionLevel + 1
        FROM Author e
        INNER JOIN EMP_cte cte ON e.OrganizationNode = LEFT(cte.OrganizationNode, LENGTH(cte.OrganizationNode) - 1)
        INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
    )
    SELECT cte.RecursionLevel, cte.OrganizationNode,
           p.FirstName AS ManagerFirstName, p.LastName AS ManagerLastName,
           cte.BusinessEntityID, cte.FirstName, cte.LastName
    FROM EMP_cte cte
    INNER JOIN Author e ON e.OrganizationNode = LEFT(cte.OrganizationNode, LENGTH(cte.OrganizationNode) - 1)
    INNER JOIN Person p ON p.BusinessEntityID = e.BusinessEntityID
    ORDER BY cte.RecursionLevel, cte.OrganizationNode;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_where_used_product_id(
    p_start_product_id INT,
    p_check_date TIMESTAMP
)
RETURNS TABLE (
    ProductAssemblyID INT,
    ComponentID INT,
    ComponentDesc VARCHAR(100),
    TotalQuantity DECIMAL(8,2),
    StandardCost NUMERIC(19,4),
    ListPrice NUMERIC(19,4),
    BOMLevel SMALLINT,
    RecursionLevel INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE BOM_cte AS (
        SELECT b.ProductAssemblyID, b.ComponentID, p.Name AS ComponentDesc,
               b.PerAssemblyQty, p.StandardCost, p.ListPrice, b.BOMLevel, 0 AS RecursionLevel
        FROM BillOfMaterials b
        INNER JOIN Product p ON b.ProductAssemblyID = p.ProductID
        WHERE b.ComponentID = p_start_product_id
          AND p_check_date >= b.StartDate
          AND p_check_date <= COALESCE(b.EndDate, p_check_date)
        UNION ALL
        SELECT b.ProductAssemblyID, b.ComponentID, p.Name,
               b.PerAssemblyQty, p.StandardCost, p.ListPrice, b.BOMLevel, cte.RecursionLevel + 1
        FROM BOM_cte cte
        INNER JOIN BillOfMaterials b ON cte.ProductAssemblyID = b.ComponentID
        INNER JOIN Product p ON b.ProductAssemblyID = p.ProductID
        WHERE p_check_date >= b.StartDate
          AND p_check_date <= COALESCE(b.EndDate, p_check_date)
    )
    SELECT b.ProductAssemblyID, b.ComponentID, b.ComponentDesc,
           SUM(b.PerAssemblyQty) AS TotalQuantity,
           b.StandardCost, b.ListPrice, b.BOMLevel, b.RecursionLevel
    FROM BOM_cte b
    GROUP BY b.ComponentID, b.ComponentDesc, b.ProductAssemblyID,
             b.BOMLevel, b.RecursionLevel, b.StandardCost, b.ListPrice
    ORDER BY b.BOMLevel, b.ProductAssemblyID, b.ComponentID;
END;
$$;

CREATE OR REPLACE FUNCTION usp_print_error()
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE NOTICE 'An error occurred in the stored procedure.';
END;
$$;

CREATE OR REPLACE FUNCTION usp_log_error()
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO ErrorLog (UserName, ErrorNumber, ErrorSeverity, ErrorState, ErrorProcedure, ErrorLine, ErrorMessage)
    VALUES (SESSION_USER, 0, NULL, NULL, NULL, NULL, 'An error was logged.');
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'An error occurred in usp_log_error: %', SQLERRM;
END;
$$;

CREATE OR REPLACE FUNCTION usp_update_author_login(
    p_business_entity_id INT,
    p_organization_node VARCHAR(4000),
    p_login_id VARCHAR(256),
    p_job_title VARCHAR(50),
    p_hire_date TIMESTAMP,
    p_current_flag BOOLEAN
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Author
    SET OrganizationNode = p_organization_node,
        LoginID = p_login_id,
        JobTitle = p_job_title,
        HireDate = p_hire_date::DATE,
        CurrentFlag = p_current_flag
    WHERE BusinessEntityID = p_business_entity_id;
EXCEPTION WHEN OTHERS THEN
    PERFORM usp_log_error();
END;
$$;

CREATE OR REPLACE FUNCTION usp_update_author_personal_info(
    p_business_entity_id INT,
    p_national_id_number VARCHAR(15),
    p_birth_date DATE,
    p_marital_status CHAR(1),
    p_gender CHAR(1)
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Author
    SET NationalIDNumber = p_national_id_number,
        BirthDate = p_birth_date,
        MaritalStatus = p_marital_status,
        Gender = p_gender
    WHERE BusinessEntityID = p_business_entity_id;
EXCEPTION WHEN OTHERS THEN
    PERFORM usp_log_error();
END;
$$;

CREATE OR REPLACE FUNCTION usp_delete_author(p_business_entity_id INT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN
    DELETE FROM Author
    WHERE BusinessEntityID = p_business_entity_id;

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    IF v_rows_affected = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID: %', p_business_entity_id;
    END IF;
EXCEPTION WHEN OTHERS THEN
    PERFORM usp_log_error();
    RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_product_data()
RETURNS TABLE (
    ProductID INT,
    Name VARCHAR(100),
    ProductNumber VARCHAR(25),
    SafetyStockLevel SMALLINT
)
LANGUAGE sql
AS $$
    SELECT ProductID, Name, ProductNumber, SafetyStockLevel
    FROM Product;
$$;

-- ------------ Additional procedures -----------

CREATE OR REPLACE FUNCTION usp_get_top_region(p_percent INT)
RETURNS TABLE (
    RegionID INT,
    RegionName VARCHAR(50),
    NumberOfSales BIGINT,
    TotalSalesAmount NUMERIC,
    NumberOfMembers BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH HalfYearSales AS (
        SELECT
            psr.RegionID,
            psr.RegionName,
            COUNT(ps.SaleID) AS NumberOfSales,
            SUM(ps.TotalAmount) AS TotalSalesAmount,
            COUNT(DISTINCT ps.CustomerID) AS NumberOfMembers
        FROM ProductSaleRegions psr
        LEFT JOIN ProductSales ps ON psr.RegionID = ps.RegionID::INT
        WHERE ps.SaleDate >= (CURRENT_DATE - INTERVAL '6 months')
        GROUP BY psr.RegionID, psr.RegionName
    )
    SELECT *
    FROM HalfYearSales
    ORDER BY NumberOfSales DESC, TotalSalesAmount DESC
    FETCH FIRST (p_percent * (SELECT COUNT(*) FROM HalfYearSales) / 100) ROWS ONLY;
END;
$$;

CREATE OR REPLACE FUNCTION usp_delete_old_coupons(p_days_old INT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_deleted_count INT;
BEGIN
    DELETE FROM Coupons
    WHERE TRIM(Status) = 'Closed'
      AND ResolvedDate <= (NOW() - (p_days_old || ' days')::INTERVAL);

    GET DIAGNOSTICS v_deleted_count = ROW_COUNT;

    IF v_deleted_count > 0 THEN
        RAISE NOTICE 'Deleted % coupons.', v_deleted_count;
    ELSE
        RAISE NOTICE 'No coupons found matching the criteria.';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION usp_process_refunds()
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_refund_count INT;
    v_max_id INT;
BEGIN
    SELECT MAX(TicketID) INTO v_max_id FROM Coupons;

    UPDATE Shopping
    SET Status = 'Refunded'
    WHERE TRIM(Status) = 'Refund Requested';

    GET DIAGNOSTICS v_refund_count = ROW_COUNT;

    INSERT INTO Coupons (TicketID, CustomerID, OrderID, IssueDescription, CreatedDate, Status)
    SELECT
        v_max_id + ROW_NUMBER() OVER (ORDER BY OrderID),
        CustomerID,
        OrderID,
        'Refund processed for $' || TotalAmount::VARCHAR,
        NOW(),
        'Closed'
    FROM Shopping
    WHERE TRIM(Status) = 'Refunded';

    RAISE NOTICE 'Processed % refunds.', v_refund_count;
END;
$$;

CREATE OR REPLACE FUNCTION usp_shopping_level_amount(p_percent INT, p_amount NUMERIC)
RETURNS TABLE (OrderID INT, AmountLevel VARCHAR(20))
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.OrderID,
        '|' || CASE
            WHEN p_percent > 100 THEN
                CASE
                    WHEN s.TotalAmount > p_amount THEN 'more than'
                    ELSE 'less than'
                END
            ELSE ''
        END || '|' AS AmountLevel
    FROM Shopping s;
END;
$$;
