-- ============================================================================
-- bobsusedbooks.sql (PostgreSQL version)
-- Converted from SQL Server to PostgreSQL
-- ============================================================================

-- Drop existing objects if they exist

DROP EVENT TRIGGER IF EXISTS ddlDatabaseTriggerLog;
DROP FUNCTION IF EXISTS ddlDatabaseTriggerLogFunc();

DROP VIEW IF EXISTS "VwTopMembers";
DROP VIEW IF EXISTS "VwOpenCoupons";
DROP VIEW IF EXISTS "VwCustomerShopping";
DROP VIEW IF EXISTS "VwRegionalSales";

DROP FUNCTION IF EXISTS ufnCalculateCustomerLifetimeValue(INT);
DROP FUNCTION IF EXISTS ufnGetAccountingEndDate();
DROP FUNCTION IF EXISTS ufnGetAccountingStartDate();
DROP FUNCTION IF EXISTS ufnGetDocumentStatusText(SMALLINT);
DROP FUNCTION IF EXISTS ufnGetPurchaseOrderStatusText(SMALLINT);
DROP FUNCTION IF EXISTS ufnGetSalesOrderStatusText(SMALLINT);
DROP FUNCTION IF EXISTS ufnLeadingZeros(INT);

DROP PROCEDURE IF EXISTS uspLogError;
DROP PROCEDURE IF EXISTS uspPrintError;
DROP PROCEDURE IF EXISTS uspUpdateAuthorLogin;
DROP PROCEDURE IF EXISTS uspUpdateAuthorPersonalInfo;
DROP PROCEDURE IF EXISTS uspDeleteAuthor;
DROP PROCEDURE IF EXISTS uspDeleteOldCoupons;
DROP PROCEDURE IF EXISTS uspProcessRefunds;
DROP FUNCTION IF EXISTS uspGetBillOfMaterials(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS uspGetAuthorManagers(INT);
DROP FUNCTION IF EXISTS uspGetManagerAuthors(INT);
DROP FUNCTION IF EXISTS uspGetWhereUsedProductID(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS uspGetProductData();
DROP FUNCTION IF EXISTS uspGetTopRegion(INT);
DROP FUNCTION IF EXISTS uspShoppingLevelAmount(INT, NUMERIC);

DROP TABLE IF EXISTS "ShoppingCartItem";
DROP TABLE IF EXISTS "ShoppingCart";
DROP TABLE IF EXISTS "OrderItem";
DROP TABLE IF EXISTS "Order";
DROP TABLE IF EXISTS "Offer";
DROP TABLE IF EXISTS "Book";
DROP TABLE IF EXISTS "Address";
DROP TABLE IF EXISTS "Customer";
DROP TABLE IF EXISTS "ReferenceData";
DROP TABLE IF EXISTS "Members";
DROP TABLE IF EXISTS "Shopping";
DROP TABLE IF EXISTS "Coupons";
DROP TABLE IF EXISTS "ProductSales";
DROP TABLE IF EXISTS "ProductSaleRegions";
DROP TABLE IF EXISTS "Author";
DROP TABLE IF EXISTS "Person";
DROP TABLE IF EXISTS "BillOfMaterials";
DROP TABLE IF EXISTS "Product";
DROP TABLE IF EXISTS "DatabaseLog";
DROP TABLE IF EXISTS "ErrorLog";

-- ============================================================================
-- CREATE FUNCTIONS
-- ============================================================================

CREATE OR REPLACE FUNCTION ufnCalculateCustomerLifetimeValue(p_CustomerID INT)
RETURNS DECIMAL(10, 2)
LANGUAGE plpgsql
AS $$
DECLARE
    total_spent DECIMAL(10, 2);
    first_order_date DATE;
    days_since_first_order INT;
    lifetime_value DECIMAL(10, 2);
BEGIN
    SELECT
        SUM("TotalAmount"),
        MIN("OrderDate")::DATE
    INTO total_spent, first_order_date
    FROM "Shopping"
    WHERE "CustomerID" = p_CustomerID AND TRIM("Status") != 'Refund Requested';

    days_since_first_order := EXTRACT(DAY FROM NOW() - first_order_date)::INT;

    IF days_since_first_order = 0 THEN
        lifetime_value := total_spent;
    ELSE
        lifetime_value := (total_spent / days_since_first_order) * 365.25;
    END IF;

    RETURN lifetime_value;
END;
$$;

CREATE OR REPLACE FUNCTION ufnGetAccountingEndDate()
RETURNS TIMESTAMP
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN TIMESTAMP '2004-07-01' - INTERVAL '2 milliseconds';
END;
$$;

CREATE OR REPLACE FUNCTION ufnGetAccountingStartDate()
RETURNS TIMESTAMP
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN TIMESTAMP '2003-07-01';
END;
$$;

CREATE OR REPLACE FUNCTION ufnGetDocumentStatusText(p_Status SMALLINT)
RETURNS VARCHAR(16)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE p_Status
        WHEN 1 THEN 'Pending approval'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Obsolete'
        ELSE '** Invalid **'
    END;
END;
$$;

CREATE OR REPLACE FUNCTION ufnGetPurchaseOrderStatusText(p_Status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE p_Status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Approved'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Complete'
        ELSE '** Invalid **'
    END;
END;
$$;

CREATE OR REPLACE FUNCTION ufnGetSalesOrderStatusText(p_Status SMALLINT)
RETURNS VARCHAR(15)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN CASE p_Status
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

CREATE OR REPLACE FUNCTION ufnLeadingZeros(p_Value INT)
RETURNS VARCHAR(8)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN LPAD(p_Value::TEXT, 8, '0');
END;
$$;

-- ============================================================================
-- CREATE TABLES
-- ============================================================================

CREATE TABLE "Members"(
    "CustomerID" INT NOT NULL,
    "FirstName" VARCHAR(50) NULL,
    "LastName" VARCHAR(50) NULL,
    "Email" VARCHAR(100) NULL,
    "Phone" VARCHAR(20) NULL,
    "RegistrationDate" DATE NULL,
    "TotalOrderSum" DECIMAL(10, 2) NULL,
    PRIMARY KEY ("CustomerID")
);

CREATE TABLE "Shopping"(
    "OrderID" INT NOT NULL,
    "CustomerID" INT NULL,
    "OrderDate" TIMESTAMP NULL,
    "TotalAmount" DECIMAL(10, 2) NULL,
    "Status" VARCHAR(20) NULL,
    PRIMARY KEY ("OrderID")
);

CREATE TABLE "Coupons"(
    "TicketID" INT NOT NULL,
    "CustomerID" INT NULL,
    "OrderID" INT NULL,
    "IssueDescription" TEXT NULL,
    "CreatedDate" TIMESTAMP NULL,
    "ResolvedDate" TIMESTAMP NULL,
    "Status" VARCHAR(20) NULL,
    "OSUser" VARCHAR(10) NULL,
    PRIMARY KEY ("TicketID")
);

CREATE TABLE "ProductSales"(
    "SaleID" NUMERIC(18, 0) NOT NULL,
    "ProductID" INT NOT NULL,
    "SaleDate" DATE NOT NULL,
    "Quantity" NUMERIC(10, 0) NOT NULL,
    "UnitPrice" NUMERIC(9, 2) NOT NULL,
    "TotalAmount" NUMERIC(11, 2) NOT NULL,
    "CustomerID" INT NOT NULL,
    "SalePrice" NUMERIC(9, 2) NULL,
    "RegionID" NUMERIC(10, 0) NULL
);

CREATE TABLE "ProductSaleRegions"(
    "RegionID" INT NOT NULL,
    "RegionName" VARCHAR(50) NOT NULL
);

CREATE TABLE "Address"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "AddressLine1" TEXT NOT NULL,
    "AddressLine2" TEXT NULL,
    "City" TEXT NOT NULL,
    "State" TEXT NOT NULL,
    "Country" TEXT NOT NULL,
    "ZipCode" TEXT NOT NULL,
    "CustomerId" INT NOT NULL,
    "IsActive" BOOLEAN NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Address" PRIMARY KEY ("Id")
);

CREATE TABLE "Author"(
    "BusinessEntityID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "NationalIDNumber" VARCHAR(15) NOT NULL,
    "LoginID" VARCHAR(256) NOT NULL,
    "OrganizationNode" VARCHAR(50) NULL,
    "JobTitle" VARCHAR(50) NOT NULL,
    "BirthDate" DATE NOT NULL,
    "MaritalStatus" CHAR(1) NOT NULL,
    "Gender" CHAR(1) NOT NULL,
    "HireDate" DATE NOT NULL,
    "VacationHours" SMALLINT NOT NULL,
    "CurrentFlag" BOOLEAN NOT NULL,
    "ModifiedDate" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Author_BusinessEntityID" PRIMARY KEY ("BusinessEntityID")
);

CREATE TABLE "BillOfMaterials"(
    "BillOfMaterialsID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ProductAssemblyID" INT NULL,
    "ComponentID" INT NOT NULL,
    "StartDate" TIMESTAMP NOT NULL,
    "EndDate" TIMESTAMP NULL,
    "UnitMeasureCode" CHAR(3) NOT NULL,
    "BOMLevel" SMALLINT NOT NULL,
    "PerAssemblyQty" DECIMAL(8, 2) NOT NULL,
    "ModifiedDate" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_BillOfMaterials_BillOfMaterialsID" PRIMARY KEY ("BillOfMaterialsID")
);

CREATE TABLE "Book"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Name" TEXT NOT NULL,
    "Author" TEXT NOT NULL,
    "Year" INT NULL,
    "ISBN" TEXT NOT NULL,
    "PublisherId" INT NOT NULL,
    "BookTypeId" INT NOT NULL,
    "GenreId" INT NOT NULL,
    "ConditionId" INT NOT NULL,
    "CoverImageUrl" TEXT NULL,
    "Summary" TEXT NULL,
    "Price" DECIMAL(18, 2) NOT NULL,
    "Quantity" INT NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Book" PRIMARY KEY ("Id")
);

CREATE TABLE "Customer"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Sub" VARCHAR(450) NOT NULL,
    "Username" TEXT NULL,
    "FirstName" TEXT NULL,
    "LastName" TEXT NULL,
    "Email" TEXT NULL,
    "DateOfBirth" TIMESTAMP NULL,
    "Phone" TEXT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Customer" PRIMARY KEY ("Id")
);

CREATE TABLE "DatabaseLog"(
    "DatabaseLogID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "PostTime" TIMESTAMP NOT NULL,
    "DatabaseUser" VARCHAR(128) NOT NULL,
    "Event" VARCHAR(128) NOT NULL,
    "Schema" VARCHAR(128) NULL,
    "Object" VARCHAR(128) NULL,
    "TSQL" TEXT NOT NULL,
    "XmlEvent" TEXT NOT NULL,
    CONSTRAINT "PK_DatabaseLog_DatabaseLogID" PRIMARY KEY ("DatabaseLogID")
);

CREATE TABLE "ErrorLog"(
    "ErrorLogID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ErrorTime" TIMESTAMP NOT NULL,
    "UserName" VARCHAR(128) NOT NULL,
    "ErrorNumber" INT NOT NULL,
    "ErrorSeverity" INT NULL,
    "ErrorState" INT NULL,
    "ErrorProcedure" VARCHAR(126) NULL,
    "ErrorLine" INT NULL,
    "ErrorMessage" VARCHAR(4000) NOT NULL,
    CONSTRAINT "PK_ErrorLog_ErrorLogID" PRIMARY KEY ("ErrorLogID")
);

CREATE TABLE "Offer"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Author" TEXT NOT NULL,
    "ISBN" TEXT NOT NULL,
    "BookName" TEXT NOT NULL,
    "FrontUrl" TEXT NULL,
    "GenreId" INT NOT NULL,
    "ConditionId" INT NOT NULL,
    "PublisherId" INT NOT NULL,
    "BookTypeId" INT NOT NULL,
    "Summary" TEXT NULL,
    "OfferStatus" INT NOT NULL,
    "Comment" TEXT NULL,
    "CustomerId" INT NOT NULL,
    "BookPrice" DECIMAL(18, 2) NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Offer" PRIMARY KEY ("Id")
);

CREATE TABLE "Order"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "CustomerId" INT NOT NULL,
    "AddressId" INT NOT NULL,
    "DeliveryDate" TIMESTAMP NOT NULL,
    "OrderStatus" INT NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Order" PRIMARY KEY ("Id")
);

CREATE TABLE "OrderItem"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "OrderId" INT NOT NULL,
    "BookId" INT NOT NULL,
    "Quantity" INT NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_OrderItem" PRIMARY KEY ("Id")
);

CREATE TABLE "Person"(
    "BusinessEntityID" INT NOT NULL,
    "PersonType" CHAR(2) NOT NULL,
    "NameStyle" BOOLEAN NOT NULL,
    "Title" VARCHAR(8) NULL,
    "FirstName" VARCHAR(100) NOT NULL,
    "MiddleName" VARCHAR(100) NULL,
    "LastName" VARCHAR(100) NOT NULL,
    "Suffix" VARCHAR(10) NULL,
    "EmailPromotion" INT NOT NULL,
    "AdditionalContactInfo" TEXT NULL,
    "Demographics" TEXT NULL,
    "rowguid" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ModifiedDate" TIMESTAMP NOT NULL
);

CREATE TABLE "Product"(
    "ProductID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Name" VARCHAR(100) NOT NULL,
    "ProductNumber" VARCHAR(25) NOT NULL,
    "MakeFlag" BOOLEAN NOT NULL,
    "FinishedGoodsFlag" BOOLEAN NOT NULL,
    "Color" VARCHAR(15) NULL,
    "SafetyStockLevel" SMALLINT NOT NULL,
    "ReorderPoint" SMALLINT NOT NULL,
    "StandardCost" NUMERIC(19,4) NOT NULL,
    "ListPrice" NUMERIC(19,4) NOT NULL,
    "Size" VARCHAR(5) NULL,
    "SizeUnitMeasureCode" CHAR(3) NULL,
    "WeightUnitMeasureCode" CHAR(3) NULL,
    "Weight" DECIMAL(8, 2) NULL,
    "DaysToManufacture" INT NOT NULL,
    "ProductLine" CHAR(2) NULL,
    "Class" CHAR(2) NULL,
    "Style" CHAR(2) NULL,
    "ProductSubcategoryID" INT NULL,
    "ProductModelID" INT NULL,
    "SellStartDate" TIMESTAMP NOT NULL,
    "SellEndDate" TIMESTAMP NULL,
    "DiscontinuedDate" TIMESTAMP NULL,
    "rowguid" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ModifiedDate" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Product_ProductID" PRIMARY KEY ("ProductID")
);

CREATE TABLE "ReferenceData"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "DataType" INT NOT NULL,
    "Text" TEXT NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ReferenceData" PRIMARY KEY ("Id")
);

CREATE TABLE "ShoppingCart"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "CorrelationId" TEXT NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ShoppingCart" PRIMARY KEY ("Id")
);

CREATE TABLE "ShoppingCartItem"(
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ShoppingCartId" INT NOT NULL,
    "BookId" INT NOT NULL,
    "Quantity" INT NOT NULL,
    "WantToBuy" BOOLEAN NOT NULL,
    "CreatedBy" TEXT NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ShoppingCartItem" PRIMARY KEY ("Id")
);

-- ============================================================================
-- CREATE VIEWS
-- ============================================================================

CREATE VIEW "VwTopMembers" AS
SELECT *
FROM (
    SELECT
        c."CustomerID",
        c."FirstName",
        c."LastName",
        SUM(o."TotalAmount") AS "TotalSpent",
        NTILE(2) OVER (ORDER BY SUM(o."TotalAmount") DESC) AS ntile_group
    FROM "Members" c
    JOIN "Shopping" o ON c."CustomerID" = o."CustomerID"
    GROUP BY c."CustomerID", c."FirstName", c."LastName"
) sub
WHERE ntile_group = 1;

CREATE VIEW "VwOpenCoupons" AS
SELECT
    t."TicketID",
    c."FirstName",
    c."LastName",
    t."IssueDescription",
    t."CreatedDate",
    EXTRACT(DAY FROM NOW() - t."CreatedDate")::INT AS "DaysOpen"
FROM "Coupons" t
JOIN "Members" c ON t."CustomerID" = c."CustomerID"
WHERE t."Status" = 'Open' AND t."OSUser" = CURRENT_USER;

CREATE VIEW "VwCustomerShopping" AS
SELECT
    o."OrderID",
    c."FirstName" || ' ' || c."LastName" AS "CustomerName",
    o."OrderDate",
    o."TotalAmount",
    o."Status",
    FORMAT('Hi, %s! Your order #%s for $%s will be shipped shortly. Thank you!',
        c."FirstName",
        o."OrderID"::TEXT,
        o."TotalAmount"::TEXT
    ) AS "GreetingMessage"
FROM "Shopping" o
JOIN "Members" c ON c."CustomerID" = o."CustomerID";

CREATE VIEW "VwRegionalSales" ("RegionName", "RegionSalesSum") AS
SELECT
    CASE "RegionID"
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
    END AS "RegionName",
    SUM("Quantity" * "SalePrice") AS "RegionSalesSum"
FROM "ProductSales"
GROUP BY "RegionID";

-- ============================================================================
-- CREATE STORED PROCEDURES AND FUNCTIONS
-- ============================================================================

CREATE OR REPLACE PROCEDURE uspPrintError()
LANGUAGE plpgsql
AS $$
DECLARE
    v_sqlstate TEXT;
    v_message TEXT;
BEGIN
    GET STACKED DIAGNOSTICS
        v_sqlstate = RETURNED_SQLSTATE,
        v_message = MESSAGE_TEXT;
    RAISE NOTICE 'Error SQLSTATE: %, Message: %', v_sqlstate, v_message;
END;
$$;

CREATE OR REPLACE PROCEDURE uspLogError(INOUT p_ErrorLogID INT DEFAULT 0)
LANGUAGE plpgsql
AS $$
DECLARE
    v_sqlstate TEXT;
    v_message TEXT;
BEGIN
    p_ErrorLogID := 0;

    BEGIN
        INSERT INTO "ErrorLog"
            ("UserName", "ErrorNumber", "ErrorSeverity", "ErrorState",
             "ErrorProcedure", "ErrorLine", "ErrorMessage")
        VALUES
            (CURRENT_USER, 0, NULL, NULL, NULL, NULL, 'Error logged');

        p_ErrorLogID := LASTVAL();
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            v_sqlstate = RETURNED_SQLSTATE,
            v_message = MESSAGE_TEXT;
        RAISE NOTICE 'An error occurred in stored procedure uspLogError: % %', v_sqlstate, v_message;
    END;
END;
$$;

CREATE OR REPLACE PROCEDURE uspUpdateAuthorLogin(
    p_BusinessEntityID INT,
    p_OrganizationNode VARCHAR(4000),
    p_LoginID VARCHAR(256),
    p_JobTitle VARCHAR(50),
    p_HireDate TIMESTAMP,
    p_CurrentFlag BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE "Author"
    SET "OrganizationNode" = p_OrganizationNode,
        "LoginID" = p_LoginID,
        "JobTitle" = p_JobTitle,
        "HireDate" = p_HireDate,
        "CurrentFlag" = p_CurrentFlag
    WHERE "BusinessEntityID" = p_BusinessEntityID;
EXCEPTION WHEN OTHERS THEN
    CALL uspLogError();
END;
$$;

CREATE OR REPLACE PROCEDURE uspUpdateAuthorPersonalInfo(
    p_BusinessEntityID INT,
    p_NationalIDNumber VARCHAR(15),
    p_BirthDate TIMESTAMP,
    p_MaritalStatus CHAR(1),
    p_Gender CHAR(1)
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE "Author"
    SET "NationalIDNumber" = p_NationalIDNumber,
        "BirthDate" = p_BirthDate,
        "MaritalStatus" = p_MaritalStatus,
        "Gender" = p_Gender
    WHERE "BusinessEntityID" = p_BusinessEntityID;
EXCEPTION WHEN OTHERS THEN
    CALL uspLogError();
END;
$$;

CREATE OR REPLACE PROCEDURE uspDeleteAuthor(p_BusinessEntityID INT)
LANGUAGE plpgsql
AS $$
DECLARE
    row_count INT;
BEGIN
    DELETE FROM "Author"
    WHERE "BusinessEntityID" = p_BusinessEntityID;

    GET DIAGNOSTICS row_count = ROW_COUNT;

    IF row_count = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID.';
    END IF;
EXCEPTION WHEN OTHERS THEN
    CALL uspLogError();
    RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION uspGetProductData()
RETURNS SETOF "Product"
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT "ProductID", "Name", "ProductNumber", "MakeFlag", "FinishedGoodsFlag",
           "Color", "SafetyStockLevel", "ReorderPoint", "StandardCost", "ListPrice",
           "Size", "SizeUnitMeasureCode", "WeightUnitMeasureCode", "Weight",
           "DaysToManufacture", "ProductLine", "Class", "Style", "ProductSubcategoryID",
           "ProductModelID", "SellStartDate", "SellEndDate", "DiscontinuedDate",
           "rowguid", "ModifiedDate"
    FROM "Product";
END;
$$;

CREATE OR REPLACE FUNCTION uspGetTopRegion(p_Percent INT)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH HalfYearSales AS (
        SELECT
            psr."RegionID",
            psr."RegionName",
            COUNT(ps."SaleID") AS "NumberOfSales",
            SUM(ps."TotalAmount") AS "TotalSalesAmount",
            COUNT(DISTINCT ps."CustomerID") AS "NumberOfMembers"
        FROM "ProductSaleRegions" psr
        LEFT JOIN "ProductSales" ps ON psr."RegionID" = ps."RegionID"
        WHERE ps."SaleDate" >= NOW() - INTERVAL '6 months'
        GROUP BY psr."RegionID", psr."RegionName"
    )
    SELECT *
    FROM HalfYearSales
    ORDER BY "NumberOfSales" DESC, "TotalSalesAmount" DESC
    LIMIT GREATEST(1, (SELECT COUNT(*) * p_Percent / 100 FROM HalfYearSales));
END;
$$;

CREATE OR REPLACE PROCEDURE uspDeleteOldCoupons(p_DaysOld INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_DeletedCount INT := 0;
    v_CouponsCount INT;
BEGIN
    CREATE TEMP TABLE CouponsToDelete AS
    SELECT "TicketID", "CreatedDate"
    FROM "Coupons"
    WHERE TRIM("Status") = 'Closed' AND "ResolvedDate" <= NOW() - (p_DaysOld * INTERVAL '1 day');

    SELECT COUNT(*) INTO v_CouponsCount FROM CouponsToDelete;

    IF v_CouponsCount > 0 THEN
        DELETE FROM "Coupons" t
        USING CouponsToDelete d
        WHERE t."TicketID" = d."TicketID";

        GET DIAGNOSTICS v_DeletedCount = ROW_COUNT;
        RAISE NOTICE 'Deleted % coupons.', v_DeletedCount;
    ELSE
        RAISE NOTICE 'No coupons found matching the criteria.';
    END IF;

    DROP TABLE IF EXISTS CouponsToDelete;
END;
$$;

CREATE OR REPLACE PROCEDURE uspProcessRefunds()
LANGUAGE plpgsql
AS $$
DECLARE
    v_RefundCount INT := 0;
    v_MaxID INT;
BEGIN
    SELECT MAX("TicketID") INTO v_MaxID FROM "Coupons";

    CREATE TEMP TABLE RefundRequests AS
    SELECT "OrderID", "CustomerID", "TotalAmount"
    FROM "Shopping"
    WHERE TRIM("Status") = 'Refund Requested';

    UPDATE "Shopping" o
    SET "Status" = 'Refunded'
    FROM RefundRequests r
    WHERE o."OrderID" = r."OrderID";

    INSERT INTO "Coupons" ("TicketID", "CustomerID", "OrderID", "IssueDescription", "CreatedDate", "Status")
    SELECT
        v_MaxID + ROW_NUMBER() OVER (ORDER BY "OrderID"),
        "CustomerID",
        "OrderID",
        'Refund processed for $' || "TotalAmount"::TEXT,
        NOW(),
        'Closed'
    FROM RefundRequests;

    GET DIAGNOSTICS v_RefundCount = ROW_COUNT;
    RAISE NOTICE 'Processed % refunds.', v_RefundCount;

    DROP TABLE IF EXISTS RefundRequests;
END;
$$;

CREATE OR REPLACE FUNCTION uspShoppingLevelAmount(p_Percent INT, p_Amount NUMERIC)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        "OrderID",
        '|' || CASE
                WHEN "TotalAmount" > p_Amount THEN 'more than'
                ELSE 'less than'
              END || '|' AS "AmountLevel"
    FROM "Shopping";
END;
$$;

CREATE OR REPLACE FUNCTION uspGetBillOfMaterials(
    p_StartProductID INT,
    p_CheckDate TIMESTAMP
)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE BOM_cte("ProductAssemblyID", "ComponentID", "ComponentDesc", "PerAssemblyQty", "StandardCost", "ListPrice", "BOMLevel", "RecursionLevel")
    AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name", b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0
        FROM "BillOfMaterials" b
            INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE b."ProductAssemblyID" = p_StartProductID
            AND p_CheckDate >= b."StartDate"
            AND p_CheckDate <= COALESCE(b."EndDate", p_CheckDate)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name", b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM BOM_cte cte
            INNER JOIN "BillOfMaterials" b ON b."ProductAssemblyID" = cte."ComponentID"
            INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE p_CheckDate >= b."StartDate"
            AND p_CheckDate <= COALESCE(b."EndDate", p_CheckDate)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc", SUM(b."PerAssemblyQty") AS "TotalQuantity", b."StandardCost", b."ListPrice", b."BOMLevel", b."RecursionLevel"
    FROM BOM_cte b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel", b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

CREATE OR REPLACE FUNCTION uspGetAuthorManagers(p_BusinessEntityID INT)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE EMP_cte("BusinessEntityID", "OrganizationNode", "FirstName", "LastName", "JobTitle", "RecursionLevel")
    AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", 0
        FROM "Author" e
            INNER JOIN "Person" AS p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_BusinessEntityID
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", cte."RecursionLevel" + 1
        FROM "Author" e
            INNER JOIN EMP_cte cte ON LEFT(e."OrganizationNode", LENGTH(e."OrganizationNode") - 1) = cte."OrganizationNode"
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."BusinessEntityID", cte."FirstName", cte."LastName",
        cte."OrganizationNode" AS "OrganizationNode", p."FirstName" AS "ManagerFirstName", p."LastName" AS "ManagerLastName"
    FROM EMP_cte cte
        INNER JOIN "Author" e ON LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1) = e."OrganizationNode"
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

CREATE OR REPLACE FUNCTION uspGetManagerAuthors(p_BusinessEntityID INT)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE EMP_cte("BusinessEntityID", "OrganizationNode", "FirstName", "LastName", "RecursionLevel")
    AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", 0
        FROM "Author" e
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_BusinessEntityID
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", cte."RecursionLevel" + 1
        FROM "Author" e
            INNER JOIN EMP_cte cte ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."OrganizationNode" AS "OrganizationNode",
           p."FirstName" AS "ManagerFirstName", p."LastName" AS "ManagerLastName",
           cte."BusinessEntityID", cte."FirstName", cte."LastName"
    FROM EMP_cte cte
        INNER JOIN "Author" e ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

CREATE OR REPLACE FUNCTION uspGetWhereUsedProductID(
    p_StartProductID INT,
    p_CheckDate TIMESTAMP
)
RETURNS SETOF RECORD
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE BOM_cte("ProductAssemblyID", "ComponentID", "ComponentDesc", "PerAssemblyQty", "StandardCost", "ListPrice", "BOMLevel", "RecursionLevel")
    AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name", b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0
        FROM "BillOfMaterials" b
            INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE b."ComponentID" = p_StartProductID
            AND p_CheckDate >= b."StartDate"
            AND p_CheckDate <= COALESCE(b."EndDate", p_CheckDate)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name", b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM BOM_cte cte
            INNER JOIN "BillOfMaterials" b ON cte."ProductAssemblyID" = b."ComponentID"
            INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE p_CheckDate >= b."StartDate"
            AND p_CheckDate <= COALESCE(b."EndDate", p_CheckDate)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc", SUM(b."PerAssemblyQty") AS "TotalQuantity", b."StandardCost", b."ListPrice", b."BOMLevel", b."RecursionLevel"
    FROM BOM_cte b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel", b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

-- ============================================================================
-- EVENT TRIGGER FOR DDL LOGGING
-- ============================================================================

CREATE OR REPLACE FUNCTION ddlDatabaseTriggerLogFunc()
RETURNS event_trigger
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "DatabaseLog"
        ("PostTime", "DatabaseUser", "Event", "Schema", "Object", "TSQL", "XmlEvent")
    VALUES
        (NOW(), CURRENT_USER, tg_event, tg_tag, '', '', '');
END;
$$;

CREATE EVENT TRIGGER ddlDatabaseTriggerLog
    ON ddl_command_end
    EXECUTE FUNCTION ddlDatabaseTriggerLogFunc();

-- ============================================================================
-- NOTE: Data INSERT statements from the original bobsusedbooks.sql have been
-- omitted from this PostgreSQL version. The data should be loaded separately
-- using PostgreSQL-compatible INSERT statements or via pg_restore/COPY commands.
-- The original data used SQL Server-specific syntax (N'' prefix, CAST AS DateTime,
-- IDENTITY INSERT, etc.) that requires transformation before loading.
-- ============================================================================
