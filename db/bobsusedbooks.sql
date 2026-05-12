-- ============================================================================
-- bobsusedbooks.sql (PostgreSQL version)
-- Converted from SQL Server T-SQL to PostgreSQL syntax
-- ============================================================================

-- Enable pgcrypto for gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ============================================================================
-- Drop existing objects
-- ============================================================================

DROP VIEW IF EXISTS VwTopMembers CASCADE;
DROP VIEW IF EXISTS VwOpenCoupons CASCADE;
DROP VIEW IF EXISTS VwCustomerShopping CASCADE;
DROP VIEW IF EXISTS VwRegionalSales CASCADE;

DROP TABLE IF EXISTS ShoppingCartItem CASCADE;
DROP TABLE IF EXISTS ShoppingCart CASCADE;
DROP TABLE IF EXISTS OrderItem CASCADE;
DROP TABLE IF EXISTS "Order" CASCADE;
DROP TABLE IF EXISTS Offer CASCADE;
DROP TABLE IF EXISTS Book CASCADE;
DROP TABLE IF EXISTS Address CASCADE;
DROP TABLE IF EXISTS Customer CASCADE;
DROP TABLE IF EXISTS ReferenceData CASCADE;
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

-- ============================================================================
-- User-defined functions (replacing SQL Server UDTs)
-- ============================================================================

-- AccountNumber = VARCHAR(30)
-- Flag = BOOLEAN
-- Name = VARCHAR(100)
-- NameStyle = BOOLEAN
-- OrderNumber = VARCHAR(50)
-- Phone = VARCHAR(50)

-- ============================================================================
-- Create tables
-- ============================================================================

CREATE TABLE Address (
    Id SERIAL NOT NULL,
    AddressLine1 TEXT NOT NULL,
    AddressLine2 TEXT NULL,
    City TEXT NOT NULL,
    State TEXT NOT NULL,
    Country TEXT NOT NULL,
    ZipCode TEXT NOT NULL,
    CustomerId INT NOT NULL,
    IsActive BOOLEAN NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_Address PRIMARY KEY (Id)
);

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
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT PK_Author_BusinessEntityID PRIMARY KEY (BusinessEntityID)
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
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT PK_BillOfMaterials_BillOfMaterialsID PRIMARY KEY (BillOfMaterialsID)
);

CREATE TABLE Book (
    Id SERIAL NOT NULL,
    Name TEXT NOT NULL,
    Author TEXT NOT NULL,
    Year INT NULL,
    ISBN TEXT NOT NULL,
    PublisherId INT NOT NULL,
    BookTypeId INT NOT NULL,
    GenreId INT NOT NULL,
    ConditionId INT NOT NULL,
    CoverImageUrl TEXT NULL,
    Summary TEXT NULL,
    Price DECIMAL(18,2) NOT NULL,
    Quantity INT NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_Book PRIMARY KEY (Id)
);

CREATE TABLE Customer (
    Id SERIAL NOT NULL,
    Sub VARCHAR(450) NOT NULL,
    Username TEXT NULL,
    FirstName TEXT NULL,
    LastName TEXT NULL,
    Email TEXT NULL,
    DateOfBirth TIMESTAMP NULL,
    Phone TEXT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_Customer PRIMARY KEY (Id)
);

CREATE TABLE DatabaseLog (
    DatabaseLogID SERIAL NOT NULL,
    PostTime TIMESTAMP NOT NULL,
    DatabaseUser VARCHAR(128) NOT NULL,
    Event VARCHAR(128) NOT NULL,
    Schema VARCHAR(128) NULL,
    Object VARCHAR(128) NULL,
    TSQL TEXT NOT NULL,
    XmlEvent TEXT NOT NULL,
    CONSTRAINT PK_DatabaseLog_DatabaseLogID PRIMARY KEY (DatabaseLogID)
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
    ErrorMessage VARCHAR(4000) NOT NULL,
    CONSTRAINT PK_ErrorLog_ErrorLogID PRIMARY KEY (ErrorLogID)
);

CREATE TABLE Offer (
    Id SERIAL NOT NULL,
    Author TEXT NOT NULL,
    ISBN TEXT NOT NULL,
    BookName TEXT NOT NULL,
    FrontUrl TEXT NULL,
    GenreId INT NOT NULL,
    ConditionId INT NOT NULL,
    PublisherId INT NOT NULL,
    BookTypeId INT NOT NULL,
    Summary TEXT NULL,
    OfferStatus INT NOT NULL,
    Comment TEXT NULL,
    CustomerId INT NOT NULL,
    BookPrice DECIMAL(18,2) NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_Offer PRIMARY KEY (Id)
);

CREATE TABLE "Order" (
    Id SERIAL NOT NULL,
    CustomerId INT NOT NULL,
    AddressId INT NOT NULL,
    DeliveryDate TIMESTAMP NOT NULL,
    OrderStatus INT NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_Order PRIMARY KEY (Id)
);

CREATE TABLE OrderItem (
    Id SERIAL NOT NULL,
    OrderId INT NOT NULL,
    BookId INT NOT NULL,
    Quantity INT NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_OrderItem PRIMARY KEY (Id)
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
    ModifiedDate TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT PK_Product_ProductID PRIMARY KEY (ProductID)
);

CREATE TABLE ProductSaleRegions (
    RegionID INT NOT NULL,
    RegionName VARCHAR(50) NOT NULL
);

CREATE TABLE ReferenceData (
    Id SERIAL NOT NULL,
    DataType INT NOT NULL,
    Text TEXT NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_ReferenceData PRIMARY KEY (Id)
);

CREATE TABLE ShoppingCart (
    Id SERIAL NOT NULL,
    CorrelationId TEXT NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_ShoppingCart PRIMARY KEY (Id)
);

CREATE TABLE ShoppingCartItem (
    Id SERIAL NOT NULL,
    ShoppingCartId INT NOT NULL,
    BookId INT NOT NULL,
    Quantity INT NOT NULL,
    WantToBuy BOOLEAN NOT NULL,
    CreatedBy TEXT NOT NULL,
    CreatedOn TIMESTAMP NOT NULL,
    UpdatedOn TIMESTAMP NOT NULL,
    CONSTRAINT PK_ShoppingCartItem PRIMARY KEY (Id)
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

-- ============================================================================
-- Indexes
-- ============================================================================

CREATE INDEX IX_Address_CustomerId ON Address (CustomerId);
CREATE UNIQUE INDEX AK_Author_LoginID ON Author (LoginID);
CREATE UNIQUE INDEX AK_Author_NationalIDNumber ON Author (NationalIDNumber);
CREATE INDEX IX_Author_OrganizationNode ON Author (OrganizationNode);
CREATE UNIQUE INDEX AK_BillOfMaterials_ProductAssemblyID_ComponentID_StartDate
    ON BillOfMaterials (ProductAssemblyID, ComponentID, StartDate);
CREATE INDEX IX_BillOfMaterials_UnitMeasureCode ON BillOfMaterials (UnitMeasureCode);
CREATE INDEX IX_Book_BookTypeId ON Book (BookTypeId);
CREATE INDEX IX_Book_ConditionId ON Book (ConditionId);
CREATE INDEX IX_Book_GenreId ON Book (GenreId);
CREATE INDEX IX_Book_PublisherId ON Book (PublisherId);
CREATE UNIQUE INDEX IX_Customer_Sub ON Customer (Sub);
CREATE INDEX IX_Offer_BookTypeId ON Offer (BookTypeId);
CREATE INDEX IX_Offer_ConditionId ON Offer (ConditionId);
CREATE INDEX IX_Offer_CustomerId ON Offer (CustomerId);
CREATE INDEX IX_Offer_GenreId ON Offer (GenreId);
CREATE INDEX IX_Offer_PublisherId ON Offer (PublisherId);
CREATE INDEX IX_Order_AddressId ON "Order" (AddressId);
CREATE INDEX IX_Order_CustomerId ON "Order" (CustomerId);
CREATE INDEX IX_OrderItem_BookId ON OrderItem (BookId);
CREATE INDEX IX_OrderItem_OrderId ON OrderItem (OrderId);
CREATE UNIQUE INDEX AK_Person_rowguid ON Person (rowguid);
CREATE INDEX IX_Person_LastName_FirstName_MiddleName ON Person (LastName, FirstName, MiddleName);
CREATE UNIQUE INDEX AK_Product_Name ON Product (Name);
CREATE UNIQUE INDEX AK_Product_ProductNumber ON Product (ProductNumber);
CREATE UNIQUE INDEX AK_Product_rowguid ON Product (rowguid);
CREATE INDEX IX_ShoppingCartItem_BookId ON ShoppingCartItem (BookId);
CREATE INDEX IX_ShoppingCartItem_ShoppingCartId ON ShoppingCartItem (ShoppingCartId);

-- ============================================================================
-- Foreign key constraints
-- ============================================================================

ALTER TABLE Address ADD CONSTRAINT FK_Address_Customer_CustomerId
    FOREIGN KEY (CustomerId) REFERENCES Customer (Id) ON DELETE CASCADE;

ALTER TABLE Offer ADD CONSTRAINT FK_Offer_Customer_CustomerId
    FOREIGN KEY (CustomerId) REFERENCES Customer (Id) ON DELETE CASCADE;

ALTER TABLE Offer ADD CONSTRAINT FK_Offer_ReferenceData_BookTypeId
    FOREIGN KEY (BookTypeId) REFERENCES ReferenceData (Id);

ALTER TABLE Offer ADD CONSTRAINT FK_Offer_ReferenceData_ConditionId
    FOREIGN KEY (ConditionId) REFERENCES ReferenceData (Id);

ALTER TABLE Offer ADD CONSTRAINT FK_Offer_ReferenceData_GenreId
    FOREIGN KEY (GenreId) REFERENCES ReferenceData (Id);

ALTER TABLE Offer ADD CONSTRAINT FK_Offer_ReferenceData_PublisherId
    FOREIGN KEY (PublisherId) REFERENCES ReferenceData (Id);

ALTER TABLE "Order" ADD CONSTRAINT FK_Order_Address_AddressId
    FOREIGN KEY (AddressId) REFERENCES Address (Id) ON DELETE CASCADE;

ALTER TABLE "Order" ADD CONSTRAINT FK_Order_Customer_CustomerId
    FOREIGN KEY (CustomerId) REFERENCES Customer (Id);

ALTER TABLE OrderItem ADD CONSTRAINT FK_OrderItem_Book_BookId
    FOREIGN KEY (BookId) REFERENCES Book (Id) ON DELETE CASCADE;

ALTER TABLE OrderItem ADD CONSTRAINT FK_OrderItem_Order_OrderId
    FOREIGN KEY (OrderId) REFERENCES "Order" (Id) ON DELETE CASCADE;

ALTER TABLE ShoppingCartItem ADD CONSTRAINT FK_ShoppingCartItem_Book_BookId
    FOREIGN KEY (BookId) REFERENCES Book (Id) ON DELETE CASCADE;

ALTER TABLE ShoppingCartItem ADD CONSTRAINT FK_ShoppingCartItem_ShoppingCart_ShoppingCartId
    FOREIGN KEY (ShoppingCartId) REFERENCES ShoppingCart (Id) ON DELETE CASCADE;

ALTER TABLE Book ADD CONSTRAINT FK_Book_ReferenceData_BookTypeId
    FOREIGN KEY (BookTypeId) REFERENCES ReferenceData (Id);

ALTER TABLE Book ADD CONSTRAINT FK_Book_ReferenceData_ConditionId
    FOREIGN KEY (ConditionId) REFERENCES ReferenceData (Id);

ALTER TABLE Book ADD CONSTRAINT FK_Book_ReferenceData_GenreId
    FOREIGN KEY (GenreId) REFERENCES ReferenceData (Id);

ALTER TABLE Book ADD CONSTRAINT FK_Book_ReferenceData_PublisherId
    FOREIGN KEY (PublisherId) REFERENCES ReferenceData (Id);

-- ============================================================================
-- Check constraints
-- ============================================================================

ALTER TABLE Author ADD CONSTRAINT CK_Author_BirthDate
    CHECK (BirthDate >= '1930-01-01' AND BirthDate <= (NOW() - INTERVAL '18 years')::DATE);

ALTER TABLE Author ADD CONSTRAINT CK_Author_HireDate
    CHECK (HireDate >= '1996-07-01' AND HireDate <= (NOW() + INTERVAL '1 day')::DATE);

ALTER TABLE Author ADD CONSTRAINT CK_Author_VacationHours
    CHECK (VacationHours >= -40 AND VacationHours <= 240);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_EndDate
    CHECK (EndDate > StartDate OR EndDate IS NULL);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_PerAssemblyQty
    CHECK (PerAssemblyQty >= 1.00);

ALTER TABLE BillOfMaterials ADD CONSTRAINT CK_BillOfMaterials_ProductAssemblyID
    CHECK (ProductAssemblyID <> ComponentID);

ALTER TABLE Product ADD CONSTRAINT CK_Product_DaysToManufacture CHECK (DaysToManufacture >= 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_ListPrice CHECK (ListPrice >= 0.00);
ALTER TABLE Product ADD CONSTRAINT CK_Product_ReorderPoint CHECK (ReorderPoint > 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_SafetyStockLevel CHECK (SafetyStockLevel > 0);
ALTER TABLE Product ADD CONSTRAINT CK_Product_SellEndDate CHECK (SellEndDate >= SellStartDate OR SellEndDate IS NULL);
ALTER TABLE Product ADD CONSTRAINT CK_Product_StandardCost CHECK (StandardCost >= 0.00);
ALTER TABLE Product ADD CONSTRAINT CK_Product_Weight CHECK (Weight > 0.00);

-- ============================================================================
-- Views
-- ============================================================================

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

-- ============================================================================
-- Functions (converted from SQL Server UDFs)
-- ============================================================================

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
BEGIN
    RETURN CASE p_status
        WHEN 1 THEN 'Pending approval'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Obsolete'
        ELSE '** Invalid **'
    END;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_purchase_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE p_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Complete'
        ELSE '** Invalid **'
    END;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_sales_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE p_status
        WHEN 1 THEN 'In process'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Backordered'
        WHEN 4 THEN 'Rejected'
        WHEN 5 THEN 'Shipped'
        WHEN 6 THEN 'Cancelled'
        ELSE '** Invalid **'
    END;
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

-- ============================================================================
-- Stored procedures (as PostgreSQL functions)
-- ============================================================================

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

CREATE OR REPLACE FUNCTION usp_delete_author(p_business_entity_id INT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_affected INT;
BEGIN
    DELETE FROM Author WHERE BusinessEntityID = p_business_entity_id;
    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;
    IF v_rows_affected = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID: %', p_business_entity_id;
    END IF;
EXCEPTION WHEN OTHERS THEN
    PERFORM usp_log_error();
    RAISE;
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

CREATE OR REPLACE FUNCTION usp_get_product_data()
RETURNS TABLE (
    ProductID INT,
    Name VARCHAR(100),
    ProductNumber VARCHAR(25),
    SafetyStockLevel SMALLINT
)
LANGUAGE sql
AS $$
    SELECT ProductID, Name, ProductNumber, SafetyStockLevel FROM Product;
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
    UPDATE Shopping SET Status = 'Refunded' WHERE TRIM(Status) = 'Refund Requested';
    GET DIAGNOSTICS v_refund_count = ROW_COUNT;
    INSERT INTO Coupons (TicketID, CustomerID, OrderID, IssueDescription, CreatedDate, Status)
    SELECT
        v_max_id + ROW_NUMBER() OVER (ORDER BY OrderID),
        CustomerID, OrderID,
        'Refund processed for $' || TotalAmount::VARCHAR,
        NOW(), 'Closed'
    FROM Shopping WHERE TRIM(Status) = 'Refunded';
    RAISE NOTICE 'Processed % refunds.', v_refund_count;
END;
$$;

CREATE OR REPLACE FUNCTION usp_shopping_level_amount(p_percent INT, p_amount NUMERIC)
RETURNS TABLE (OrderID INT, AmountLevel VARCHAR(20))
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT s.OrderID,
        ('|' || CASE WHEN p_percent > 100 THEN
            CASE WHEN s.TotalAmount > p_amount THEN 'more than' ELSE 'less than' END
        ELSE '' END || '|')::VARCHAR(20) AS AmountLevel
    FROM Shopping s;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_top_region(p_percent INT)
RETURNS TABLE (
    RegionID INT, RegionName VARCHAR(50),
    NumberOfSales BIGINT, TotalSalesAmount NUMERIC, NumberOfMembers BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH HalfYearSales AS (
        SELECT psr.RegionID, psr.RegionName,
            COUNT(ps.SaleID) AS NumberOfSales,
            SUM(ps.TotalAmount) AS TotalSalesAmount,
            COUNT(DISTINCT ps.CustomerID) AS NumberOfMembers
        FROM ProductSaleRegions psr
        LEFT JOIN ProductSales ps ON psr.RegionID = ps.RegionID::INT
        WHERE ps.SaleDate >= (CURRENT_DATE - INTERVAL '6 months')
        GROUP BY psr.RegionID, psr.RegionName
    )
    SELECT * FROM HalfYearSales
    ORDER BY NumberOfSales DESC, TotalSalesAmount DESC
    LIMIT GREATEST(1, (SELECT COUNT(*) FROM HalfYearSales) * p_percent / 100);
END;
$$;

-- ============================================================================
-- Data seeding - ReferenceData
-- ============================================================================

INSERT INTO ReferenceData (Id, DataType, Text, CreatedBy, CreatedOn, UpdatedOn) VALUES
(1, 2, 'Hardcover', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(2, 2, 'Trade Paperback', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(3, 2, 'Mass Market Paperback', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(4, 1, 'New', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(5, 1, 'Like New', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(6, 1, 'Good', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(7, 1, 'Acceptable', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(8, 3, 'Biographies', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(9, 3, 'Children''s Books', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(10, 3, 'History', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(11, 3, 'Literature & Fiction', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(12, 3, 'Mystery, Thriller & Suspense', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(13, 3, 'Science Fiction & Fantasy', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(14, 3, 'Travel', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(15, 0, 'Arcadia Books', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(16, 0, 'Astral Publishing', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(17, 0, 'Moonlight Publishing', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(18, 0, 'Dreamscape Press', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(19, 0, 'Enchanted Library', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(20, 0, 'Fantasia House', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(21, 0, 'Horizon Books', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(22, 0, 'Infinity Press', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(23, 0, 'Paradigm Publishing', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(24, 0, 'Aurora Publishing', 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661');

SELECT setval(pg_get_serial_sequence('ReferenceData', 'id'), (SELECT MAX(Id) FROM ReferenceData));

-- ============================================================================
-- Data seeding - Book
-- ============================================================================

INSERT INTO Book (Id, Name, Author, Year, ISBN, PublisherId, BookTypeId, GenreId, ConditionId, CoverImageUrl, Summary, Price, Quantity, CreatedBy, CreatedOn, UpdatedOn) VALUES
(1, '2020: The Apocalypse', 'Li Juan', NULL, '6556784356', 15, 1, 13, 5, '/images/coverimages/apocalypse.png', NULL, 10.95, 25, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(2, 'Children Of Iron', 'Nikki Wolf', NULL, '7665438976', 16, 1, 11, 6, '/images/coverimages/childrenofiron.png', NULL, 13.95, 3, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(3, 'Gold In The Dark', 'Richard Roe', NULL, '5442280765', 17, 1, 13, 5, '/images/coverimages/goldinthedark.png', NULL, 6.50, 10, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(4, 'Leagues Of Smoke', 'Pat Candella', NULL, '4556789542', 18, 2, 11, 7, '/images/coverimages/leaguesofsmoke.png', NULL, 3.00, 1, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(5, 'Alone With The Stars', 'Carlos Salazar', NULL, '4563358087', 19, 2, 12, 5, '/images/coverimages/alonewiththestars.png', NULL, 15.95, 5, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(6, 'The Girl In The Polaroid', 'Terri Whitlock', NULL, '2354435678', 20, 1, 12, 6, '/images/coverimages/girlinthepolaroid.png', NULL, 8.25, 2, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(7, '1001 Jokes', 'Mary Major', NULL, '6554789632', 21, 2, 11, 5, '/images/coverimages/1001jokes.png', NULL, 13.95, 7, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661'),
(8, 'My Search For Meaning', 'Mateo Jackson', NULL, '4558786554', 22, 3, 8, 7, '/images/coverimages/mysearchformeaning.png', NULL, 5.00, 15, 'System', '2025-08-25T01:52:39.661', '2025-08-25T01:52:39.661');

SELECT setval(pg_get_serial_sequence('Book', 'id'), (SELECT MAX(Id) FROM Book));

-- ============================================================================
-- Data seeding - Customer
-- ============================================================================

INSERT INTO Customer (Id, Sub, Username, FirstName, LastName, Email, DateOfBirth, Phone, CreatedBy, CreatedOn, UpdatedOn) VALUES
(1, 'FB6135C7-1464-4A72-B74E-4B63D343DD09', 'bookstoreuser', 'Bookstore', 'User', NULL, NULL, NULL, 'System', '2025-08-25T01:53:33.988', '2025-08-25T01:53:34.126');

SELECT setval(pg_get_serial_sequence('Customer', 'id'), (SELECT MAX(Id) FROM Customer));

-- ============================================================================
-- Data seeding - Members
-- ============================================================================

INSERT INTO Members (CustomerID, FirstName, LastName, Email, Phone, RegistrationDate, TotalOrderSum) VALUES
(1, 'Alice', 'Johnson', 'alice.johnson@example.com', '555-1234', '2020-01-15', 1250.75),
(2, 'Bob', 'Smith', 'bob.smith@example.com', '555-2345', '2020-02-20', 875.50),
(3, 'Carol', 'Williams', 'carol.williams@example.com', '555-3456', '2020-03-10', 2100.25),
(4, 'David', 'Brown', 'david.brown@example.com', '555-4567', '2020-04-05', 450.00),
(5, 'Eve', 'Jones', 'eve.jones@example.com', '555-5678', '2020-05-22', 1875.50),
(6, 'Frank', 'Garcia', 'frank.garcia@example.com', '555-6789', '2020-06-18', 625.75),
(7, 'Grace', 'Martinez', 'grace.martinez@example.com', '555-7890', '2020-07-30', 3250.00),
(8, 'Henry', 'Davis', 'henry.davis@example.com', '555-8901', '2020-08-14', 975.25),
(9, 'Iris', 'Rodriguez', 'iris.rodriguez@example.com', '555-9012', '2020-09-25', 1500.50),
(10, 'Jack', 'Wilson', 'jack.wilson@example.com', '555-0123', '2020-10-08', 2750.75),
(11, 'Karen', 'Anderson', 'karen.anderson@example.com', '555-1235', '2020-11-19', 825.00),
(12, 'Leo', 'Taylor', 'leo.taylor@example.com', '555-2346', '2020-12-03', 1375.25),
(13, 'Mia', 'Thomas', 'mia.thomas@example.com', '555-3457', '2021-01-17', 550.50),
(14, 'Noah', 'Jackson', 'noah.jackson@example.com', '555-4568', '2021-02-28', 2025.75),
(15, 'Olivia', 'White', 'olivia.white@example.com', '555-5679', '2021-03-12', 1150.00),
(16, 'Peter', 'Harris', 'peter.harris@example.com', '555-6780', '2021-04-23', 675.25),
(17, 'Quinn', 'Martin', 'quinn.martin@example.com', '555-7891', '2021-05-07', 3100.50),
(18, 'Rachel', 'Thompson', 'rachel.thompson@example.com', '555-8902', '2021-06-18', 900.75),
(19, 'Sam', 'Garcia', 'sam.garcia@example.com', '555-9013', '2021-07-29', 1725.00);

-- ============================================================================
-- Data seeding - Shopping
-- ============================================================================

INSERT INTO Shopping (OrderID, CustomerID, OrderDate, TotalAmount, Status) VALUES
(1, 1, '2022-01-10T00:00:00', 100.00, 'Delivered'),
(2, 2, '2022-02-20T00:00:00', 75.50, 'Shipped'),
(3, 3, '2022-03-25T00:00:00', 200.75, 'Processing'),
(4, 4, '2022-04-15T00:00:00', 50.25, 'Pending'),
(5, 5, '2022-05-30T00:00:00', 125.00, 'Cancelled'),
(6, 6, '2022-06-05T00:00:00', 80.00, 'Delivered'),
(7, 7, '2022-06-10T00:00:00', 90.00, 'Refund Requested'),
(8, 8, '2022-07-01T00:00:00', 120.50, 'Delivered'),
(9, 9, '2022-07-15T00:00:00', 65.75, 'Shipped'),
(10, 10, '2022-08-10T00:00:00', 180.25, 'Processing'),
(11, 11, '2022-08-20T00:00:00', 95.00, 'Pending'),
(12, 12, '2022-09-05T00:00:00', 110.50, 'Cancelled'),
(13, 13, '2022-09-15T00:00:00', 75.25, 'Delivered'),
(14, 14, '2022-10-01T00:00:00', 85.00, 'Shipped'),
(15, 15, '2022-10-10T00:00:00', 95.75, 'Processing'),
(16, 16, '2022-11-01T00:00:00', 60.50, 'Pending'),
(17, 17, '2022-11-15T00:00:00', 125.25, 'Cancelled'),
(18, 18, '2022-12-01T00:00:00', 90.00, 'Delivered'),
(19, 19, '2022-12-10T00:00:00', 105.50, 'Shipped'),
(20, 1, '2022-12-20T00:00:00', 80.75, 'Processing'),
(21, 2, '2023-01-05T00:00:00', 65.25, 'Pending'),
(22, 3, '2023-01-15T00:00:00', 110.00, 'Cancelled'),
(23, 4, '2023-02-01T00:00:00', 95.50, 'Refund Requested'),
(24, 5, '2023-02-10T00:00:00', 85.75, 'Shipped'),
(25, 6, '2023-03-01T00:00:00', 120.25, 'Processing'),
(26, 7, '2023-03-15T00:00:00', 75.00, 'Pending'),
(27, 8, '2023-04-01T00:00:00', 105.50, 'Cancelled'),
(28, 9, '2023-04-10T00:00:00', 90.25, 'Delivered'),
(29, 10, '2023-05-01T00:00:00', 80.00, 'Shipped'),
(30, 11, '2023-05-15T00:00:00', 95.75, 'Processing'),
(31, 12, '2023-06-01T00:00:00', 65.50, 'Pending'),
(32, 13, '2023-06-10T00:00:00', 110.25, 'Cancelled'),
(33, 14, '2023-07-01T00:00:00', 85.00, 'Delivered'),
(34, 15, '2023-07-15T00:00:00', 75.50, 'Shipped'),
(35, 16, '2023-08-01T00:00:00', 100.75, 'Processing'),
(36, 17, '2023-08-10T00:00:00', 60.25, 'Pending'),
(37, 18, '2023-09-01T00:00:00', 125.00, 'Cancelled'),
(38, 19, '2023-09-15T00:00:00', 90.50, 'Refund Requested'),
(39, 1, '2023-10-01T00:00:00', 105.75, 'Shipped'),
(40, 2, '2023-10-10T00:00:00', 80.25, 'Processing'),
(41, 3, '2023-11-01T00:00:00', 95.00, 'Pending'),
(42, 4, '2023-11-15T00:00:00', 110.50, 'Cancelled'),
(43, 5, '2023-12-01T00:00:00', 85.25, 'Delivered'),
(44, 6, '2023-12-10T00:00:00', 75.00, 'Shipped'),
(45, 7, '2024-01-01T00:00:00', 100.75, 'Processing'),
(46, 8, '2024-01-15T00:00:00', 65.50, 'Pending'),
(47, 9, '2024-02-01T00:00:00', 120.25, 'Cancelled'),
(48, 10, '2024-02-10T00:00:00', 90.00, 'Delivered'),
(49, 11, '2024-03-01T00:00:00', 105.50, 'Shipped'),
(50, 12, '2024-03-15T00:00:00', 80.75, 'Processing'),
(51, 13, '2024-04-01T00:00:00', 95.25, 'Pending'),
(52, 14, '2024-04-10T00:00:00', 110.00, 'Cancelled'),
(53, 15, '2024-05-01T00:00:00', 85.50, 'Delivered'),
(54, 16, '2024-05-15T00:00:00', 75.75, 'Shipped'),
(55, 17, '2024-06-01T00:00:00', 100.25, 'Processing'),
(56, 18, '2024-06-10T00:00:00', 60.00, 'Pending'),
(57, 19, '2024-07-01T00:00:00', 125.50, 'Cancelled'),
(58, 1, '2024-07-15T00:00:00', 90.25, 'Delivered'),
(59, 2, '2024-08-01T00:00:00', 105.00, 'Shipped'),
(60, 3, '2024-08-10T00:00:00', 80.75, 'Processing'),
(61, 4, '2024-09-01T00:00:00', 95.50, 'Pending'),
(62, 5, '2024-09-15T00:00:00', 110.25, 'Cancelled'),
(63, 6, '2024-10-01T00:00:00', 85.00, 'Delivered'),
(64, 7, '2024-10-10T00:00:00', 75.50, 'Shipped'),
(65, 8, '2024-11-01T00:00:00', 100.75, 'Processing'),
(66, 9, '2024-11-15T00:00:00', 65.25, 'Pending'),
(67, 10, '2024-12-01T00:00:00', 120.00, 'Cancelled'),
(68, 11, '2024-12-10T00:00:00', 90.50, 'Delivered'),
(69, 12, '2025-01-01T00:00:00', 105.75, 'Shipped'),
(70, 13, '2025-01-15T00:00:00', 80.25, 'Processing'),
(71, 14, '2025-02-01T00:00:00', 95.00, 'Pending'),
(72, 15, '2025-02-10T00:00:00', 110.50, 'Cancelled'),
(73, 16, '2025-03-01T00:00:00', 85.25, 'Delivered'),
(74, 17, '2025-03-15T00:00:00', 75.00, 'Shipped'),
(75, 18, '2025-04-01T00:00:00', 100.75, 'Processing'),
(76, 19, '2025-04-10T00:00:00', 65.50, 'Pending'),
(77, 1, '2025-05-01T00:00:00', 120.25, 'Cancelled'),
(78, 2, '2025-05-15T00:00:00', 90.00, 'Delivered'),
(79, 3, '2025-06-01T00:00:00', 105.50, 'Shipped'),
(80, 4, '2025-06-10T00:00:00', 80.75, 'Processing'),
(81, 5, '2025-07-01T00:00:00', 95.25, 'Pending'),
(82, 6, '2025-07-15T00:00:00', 110.00, 'Cancelled'),
(83, 7, '2025-08-01T00:00:00', 85.50, 'Delivered'),
(84, 8, '2025-08-10T00:00:00', 75.75, 'Shipped'),
(85, 9, '2025-09-01T00:00:00', 100.25, 'Processing'),
(86, 10, '2025-09-15T00:00:00', 60.00, 'Pending'),
(87, 11, '2025-10-01T00:00:00', 125.50, 'Cancelled'),
(88, 12, '2025-10-10T00:00:00', 90.25, 'Delivered'),
(89, 13, '2025-11-01T00:00:00', 105.00, 'Shipped'),
(90, 14, '2025-11-15T00:00:00', 80.75, 'Processing'),
(91, 15, '2025-12-01T00:00:00', 95.50, 'Pending'),
(92, 16, '2025-12-10T00:00:00', 110.25, 'Cancelled'),
(93, 17, '2026-01-01T00:00:00', 85.00, 'Delivered'),
(94, 18, '2026-01-15T00:00:00', 75.50, 'Shipped'),
(95, 19, '2026-02-01T00:00:00', 100.75, 'Processing');

-- ============================================================================
-- Data seeding - Coupons
-- ============================================================================

INSERT INTO Coupons (TicketID, CustomerID, OrderID, IssueDescription, CreatedDate, ResolvedDate, Status, OSUser) VALUES
(1, 1, 1, 'Item was damaged during shipping', '2022-01-15T00:00:00', '2022-01-20T00:00:00', 'Closed', 'sqladmin'),
(2, 2, 2, 'Order not received yet', '2022-02-25T00:00:00', NULL, 'Open', 'sqladmin'),
(3, 3, 3, 'Wrong item shipped', '2022-03-28T00:00:00', '2022-04-01T00:00:00', 'Closed', 'sqladmin'),
(4, 4, 4, 'Order placed by mistake', '2022-04-16T00:00:00', NULL, 'Open', 'sqladmin'),
(5, 5, 5, 'Change of mind', '2022-05-31T00:00:00', '2022-06-02T00:00:00', 'Closed', 'sqladmin'),
(6, 6, 6, 'Missing parts', '2022-06-10T00:00:00', NULL, 'Open', 'sqladmin'),
(7, 7, 7, 'Defective product', '2022-07-05T00:00:00', '2022-07-12T00:00:00', 'Closed', 'sqladmin'),
(8, 8, 8, 'Late delivery', '2022-08-22T00:00:00', NULL, 'Open', 'sqladmin'),
(9, 9, 9, 'Incorrect order', '2022-09-03T00:00:00', '2022-09-08T00:00:00', 'Closed', 'sqladmin'),
(10, 10, 10, 'Damaged packaging', '2022-10-18T00:00:00', NULL, 'Open', 'sqladmin'),
(11, 11, 11, 'Missing accessories', '2022-11-25T00:00:00', '2022-12-02T00:00:00', 'Closed', 'sqladmin'),
(12, 12, 12, 'Delivery address issue', '2022-12-15T00:00:00', NULL, 'Open', 'sqladmin'),
(13, 13, 13, 'Product not as described', '2023-01-10T00:00:00', NULL, 'Open', 'sqladmin'),
(14, 14, 14, 'Item out of stock', '2023-02-03T00:00:00', '2023-02-08T00:00:00', 'Closed', 'sqladmin'),
(15, 15, 15, 'Billing error', '2023-03-20T00:00:00', NULL, 'Open', 'sqladmin'),
(16, 16, 16, 'Warranty claim', '2023-04-12T00:00:00', NULL, 'Open', 'sqladmin'),
(17, 17, 17, 'Refund request', '2023-05-05T00:00:00', '2023-05-10T00:00:00', 'Closed', 'sqladmin'),
(18, 18, 18, 'Exchange request', '2023-06-22T00:00:00', NULL, 'Open', 'sqladmin'),
(19, 19, 19, 'Delivery delay', '2023-07-15T00:00:00', NULL, 'Open', 'sqladmin'),
(20, 10, 20, 'Technical support needed', '2023-08-08T00:00:00', '2023-08-12T00:00:00', 'Closed', 'sqladmin'),
(21, 11, 21, 'Product compatibility issue', '2023-09-25T00:00:00', NULL, 'Open', 'sqladmin'),
(22, 12, 22, 'Incorrect pricing', '2023-10-18T00:00:00', '2023-10-22T00:00:00', 'Closed', 'sqladmin'),
(23, 13, 23, 'Defective software', '2023-11-10T00:00:00', NULL, 'Open', 'sqladmin'),
(24, 14, 24, 'Shipping cost dispute', '2023-12-03T00:00:00', '2023-12-08T00:00:00', 'Closed', 'sqladmin'),
(25, 15, 25, 'Return policy issue', '2024-01-20T00:00:00', NULL, 'Open', 'sqladmin'),
(26, 16, 26, 'Damaged during transit', '2024-02-12T00:00:00', '2024-02-18T00:00:00', 'Closed', 'sqladmin'),
(27, 17, 27, 'Incorrect quantity received', '2024-03-05T00:00:00', NULL, 'Open', 'sqladmin'),
(28, 18, 28, 'Unauthorized purchase', '2024-04-22T00:00:00', '2024-04-27T00:00:00', 'Closed', 'sqladmin'),
(29, 19, 29, 'Subscription cancellation', '2024-05-15T00:00:00', NULL, 'Open', 'sqladmin'),
(30, 10, 30, 'Installation assistance needed', '2024-06-08T00:00:00', '2024-06-13T00:00:00', 'Closed', 'sqladmin'),
(31, 1, 31, 'Warranty expired', '2024-07-25T00:00:00', NULL, 'Open', 'sqladmin'),
(32, 2, 32, 'Product recall', '2024-08-18T00:00:00', '2024-08-23T00:00:00', 'Closed', 'sqladmin'),
(33, 3, 33, 'Delivery to wrong address', '2024-09-10T00:00:00', NULL, 'Open', 'sqladmin'),
(34, 4, 34, 'Duplicate order', '2024-10-03T00:00:00', '2024-10-08T00:00:00', 'Closed', 'sqladmin'),
(35, 5, 35, 'Missing user manual', '2024-11-20T00:00:00', NULL, 'Open', 'sqladmin'),
(36, 6, 36, 'Damaged during assembly', '2024-12-13T00:00:00', '2024-12-18T00:00:00', 'Closed', 'sqladmin'),
(37, 7, 37, 'Incorrect model received', '2025-01-05T00:00:00', NULL, 'Open', 'sqladmin'),
(38, 8, 38, 'Payment issue', '2025-02-22T00:00:00', '2025-02-27T00:00:00', 'Closed', 'sqladmin'),
(39, 9, 39, 'Missing parts for installation', '2025-03-17T00:00:00', NULL, 'Open', 'sqladmin'),
(40, 10, 40, 'Product defect', '2025-04-09T00:00:00', '2025-04-14T00:00:00', 'Closed', 'sqladmin'),
(41, 11, 41, 'Delayed shipping', '2025-05-26T00:00:00', NULL, 'Open', 'sqladmin'),
(42, 12, 42, 'Accessory not included', '2025-06-19T00:00:00', '2025-06-24T00:00:00', 'Closed', 'sqladmin'),
(43, 13, 43, 'Incorrect color received', '2025-07-12T00:00:00', NULL, 'Open', 'sqladmin'),
(44, 14, 44, 'Damaged during installation', '2025-08-04T00:00:00', '2025-08-09T00:00:00', 'Closed', 'sqladmin'),
(45, 15, 45, 'Refund processing delay', '2025-09-21T00:00:00', NULL, 'Open', 'sqladmin'),
(46, 16, 46, 'Product compatibility question', '2025-10-14T00:00:00', '2025-10-19T00:00:00', 'Closed', 'sqladmin'),
(47, 17, 47, 'Incorrect size received', '2025-11-06T00:00:00', NULL, 'Open', 'sqladmin'),
(48, 18, 48, 'Unauthorized charge', '2025-12-23T00:00:00', '2025-12-28T00:00:00', 'Closed', 'sqladmin'),
(49, 19, 49, 'Delivery address change', '2026-01-16T00:00:00', NULL, 'Open', 'sqladmin'),
(50, 10, 50, 'Missing promotional item', '2026-02-08T00:00:00', '2026-02-13T00:00:00', 'Closed', 'sqladmin'),
(51, 1, 51, 'Incorrect product description', '2026-03-27T00:00:00', NULL, 'Open', 'sqladmin'),
(52, 2, 52, 'Damaged during return', '2026-04-19T00:00:00', '2026-04-24T00:00:00', 'Closed', 'sqladmin'),
(53, 3, 53, 'Unsatisfactory customer service', '2026-05-12T00:00:00', NULL, 'Open', 'sqladmin'),
(54, 4, 54, 'Product discontinued', '2026-06-04T00:00:00', '2026-06-09T00:00:00', 'Closed', 'sqladmin');

-- ============================================================================
-- Sequence resets after data seeding
-- ============================================================================

-- Note: Author, BillOfMaterials, Product sequences are reset after data load
-- from adven.sql. The sequences for application tables are reset here.

-- Reset sequences for tables with explicit ID inserts
-- (sequences will be set after all data is loaded)
