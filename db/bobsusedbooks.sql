/*============================================================================
  File:     bobsusedbooks.sql (PostgreSQL version)

  Summary:  Complete database schema and data for BobsUsedBookStore.
            Converted from SQL Server T-SQL to PostgreSQL.
============================================================================*/

-- Enable pgcrypto for gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ------------ Drop existing objects -----------

DROP TABLE IF EXISTS "ShoppingCartItem" CASCADE;
DROP TABLE IF EXISTS "ShoppingCart" CASCADE;
DROP TABLE IF EXISTS "OrderItem" CASCADE;
DROP TABLE IF EXISTS "Order" CASCADE;
DROP TABLE IF EXISTS "Address" CASCADE;
DROP TABLE IF EXISTS "Book" CASCADE;
DROP TABLE IF EXISTS "Offer" CASCADE;
DROP TABLE IF EXISTS "Customer" CASCADE;
DROP TABLE IF EXISTS "ReferenceData" CASCADE;
DROP TABLE IF EXISTS "Author" CASCADE;
DROP TABLE IF EXISTS "Person" CASCADE;
DROP TABLE IF EXISTS "BillOfMaterials" CASCADE;
DROP TABLE IF EXISTS "Product" CASCADE;
DROP TABLE IF EXISTS "DatabaseLog" CASCADE;
DROP TABLE IF EXISTS "ErrorLog" CASCADE;
DROP TABLE IF EXISTS "Members" CASCADE;
DROP TABLE IF EXISTS "Shopping" CASCADE;
DROP TABLE IF EXISTS "Coupons" CASCADE;
DROP TABLE IF EXISTS "ProductSaleRegions" CASCADE;
DROP TABLE IF EXISTS "ProductSales" CASCADE;

DROP VIEW IF EXISTS "VwTopMembers";
DROP VIEW IF EXISTS "VwOpenCoupons";
DROP VIEW IF EXISTS "VwCustomerShopping";
DROP VIEW IF EXISTS "VwRegionalSales";

DROP FUNCTION IF EXISTS usp_delete_author(INT);
DROP FUNCTION IF EXISTS usp_delete_old_coupons(INT);
DROP FUNCTION IF EXISTS usp_get_author_managers(INT);
DROP FUNCTION IF EXISTS usp_get_bill_of_materials(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_get_manager_authors(INT);
DROP FUNCTION IF EXISTS usp_get_product_data();
DROP FUNCTION IF EXISTS usp_get_top_region(INT);
DROP FUNCTION IF EXISTS usp_get_where_used_product_id(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_log_error();
DROP FUNCTION IF EXISTS usp_print_error();
DROP FUNCTION IF EXISTS usp_process_refunds();
DROP FUNCTION IF EXISTS usp_shopping_level_amount(INT, NUMERIC);
DROP FUNCTION IF EXISTS usp_update_author_login(INT, VARCHAR, VARCHAR, VARCHAR, TIMESTAMP, BOOLEAN);
DROP FUNCTION IF EXISTS usp_update_author_personal_info(INT, VARCHAR, DATE, CHAR, CHAR);
DROP FUNCTION IF EXISTS ufn_calculate_customer_lifetime_value(INT);
DROP FUNCTION IF EXISTS ufn_get_accounting_end_date();
DROP FUNCTION IF EXISTS ufn_get_accounting_start_date();
DROP FUNCTION IF EXISTS ufn_get_document_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_purchase_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_sales_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_leading_zeros(INT);

-- ------------ Create tables -----------

CREATE TABLE "ReferenceData" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "DataType" INT NOT NULL,
    "Text" VARCHAR NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ReferenceData" PRIMARY KEY ("Id")
);

CREATE TABLE "Customer" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Sub" VARCHAR(450) NOT NULL,
    "Username" VARCHAR NULL,
    "FirstName" VARCHAR NULL,
    "LastName" VARCHAR NULL,
    "Email" VARCHAR NULL,
    "DateOfBirth" TIMESTAMP NULL,
    "Phone" VARCHAR NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Customer" PRIMARY KEY ("Id")
);

CREATE TABLE "Address" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "AddressLine1" VARCHAR NOT NULL,
    "AddressLine2" VARCHAR NULL,
    "City" VARCHAR NOT NULL,
    "State" VARCHAR NOT NULL,
    "Country" VARCHAR NOT NULL,
    "ZipCode" VARCHAR NOT NULL,
    "CustomerId" INT NOT NULL,
    "IsActive" BOOLEAN NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Address" PRIMARY KEY ("Id")
);

CREATE TABLE "Book" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Name" VARCHAR NOT NULL,
    "Author" VARCHAR NOT NULL,
    "Year" INT NULL,
    "ISBN" VARCHAR NOT NULL,
    "PublisherId" INT NOT NULL,
    "BookTypeId" INT NOT NULL,
    "GenreId" INT NOT NULL,
    "ConditionId" INT NOT NULL,
    "CoverImageUrl" VARCHAR NULL,
    "Summary" VARCHAR NULL,
    "Price" DECIMAL(18, 2) NOT NULL,
    "Quantity" INT NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Book" PRIMARY KEY ("Id")
);

CREATE TABLE "Offer" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Author" VARCHAR NOT NULL,
    "ISBN" VARCHAR NOT NULL,
    "BookName" VARCHAR NOT NULL,
    "FrontUrl" VARCHAR NULL,
    "GenreId" INT NOT NULL,
    "ConditionId" INT NOT NULL,
    "PublisherId" INT NOT NULL,
    "BookTypeId" INT NOT NULL,
    "Summary" VARCHAR NULL,
    "OfferStatus" INT NOT NULL,
    "Comment" VARCHAR NULL,
    "CustomerId" INT NOT NULL,
    "BookPrice" DECIMAL(18, 2) NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Offer" PRIMARY KEY ("Id")
);

CREATE TABLE "Order" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "CustomerId" INT NOT NULL,
    "AddressId" INT NOT NULL,
    "DeliveryDate" TIMESTAMP NOT NULL,
    "OrderStatus" INT NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_Order" PRIMARY KEY ("Id")
);

CREATE TABLE "OrderItem" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "OrderId" INT NOT NULL,
    "BookId" INT NOT NULL,
    "Quantity" INT NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_OrderItem" PRIMARY KEY ("Id")
);

CREATE TABLE "ShoppingCart" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "CorrelationId" VARCHAR NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ShoppingCart" PRIMARY KEY ("Id")
);

CREATE TABLE "ShoppingCartItem" (
    "Id" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ShoppingCartId" INT NOT NULL,
    "BookId" INT NOT NULL,
    "Quantity" INT NOT NULL,
    "WantToBuy" BOOLEAN NOT NULL,
    "CreatedBy" VARCHAR NOT NULL,
    "CreatedOn" TIMESTAMP NOT NULL,
    "UpdatedOn" TIMESTAMP NOT NULL,
    CONSTRAINT "PK_ShoppingCartItem" PRIMARY KEY ("Id")
);

CREATE TABLE "Author" (
    "BusinessEntityID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "NationalIDNumber" VARCHAR(15) NOT NULL,
    "LoginID" VARCHAR(256) NOT NULL,
    "OrganizationNode" VARCHAR(50) NULL,
    "JobTitle" VARCHAR(50) NOT NULL,
    "BirthDate" DATE NOT NULL,
    "MaritalStatus" CHAR(1) NOT NULL,
    "Gender" CHAR(1) NOT NULL,
    "HireDate" DATE NOT NULL,
    "VacationHours" SMALLINT NOT NULL DEFAULT 0,
    "CurrentFlag" BOOLEAN NOT NULL DEFAULT TRUE,
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT "PK_Author_BusinessEntityID" PRIMARY KEY ("BusinessEntityID")
);

CREATE TABLE "Person" (
    "BusinessEntityID" INT NOT NULL,
    "PersonType" CHAR(2) NOT NULL,
    "NameStyle" BOOLEAN NOT NULL DEFAULT FALSE,
    "Title" VARCHAR(8) NULL,
    "FirstName" VARCHAR(100) NOT NULL,
    "MiddleName" VARCHAR(100) NULL,
    "LastName" VARCHAR(100) NOT NULL,
    "Suffix" VARCHAR(10) NULL,
    "EmailPromotion" INT NOT NULL DEFAULT 0,
    "AdditionalContactInfo" TEXT NULL,
    "Demographics" TEXT NULL,
    "rowguid" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE "BillOfMaterials" (
    "BillOfMaterialsID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ProductAssemblyID" INT NULL,
    "ComponentID" INT NOT NULL,
    "StartDate" TIMESTAMP NOT NULL DEFAULT NOW(),
    "EndDate" TIMESTAMP NULL,
    "UnitMeasureCode" CHAR(3) NOT NULL,
    "BOMLevel" SMALLINT NOT NULL,
    "PerAssemblyQty" DECIMAL(8,2) NOT NULL DEFAULT 1.00,
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT "PK_BillOfMaterials_BillOfMaterialsID" PRIMARY KEY ("BillOfMaterialsID")
);

CREATE TABLE "Product" (
    "ProductID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Name" VARCHAR(100) NOT NULL,
    "ProductNumber" VARCHAR(25) NOT NULL,
    "MakeFlag" BOOLEAN NOT NULL DEFAULT TRUE,
    "FinishedGoodsFlag" BOOLEAN NOT NULL DEFAULT TRUE,
    "Color" VARCHAR(15) NULL,
    "SafetyStockLevel" SMALLINT NOT NULL,
    "ReorderPoint" SMALLINT NOT NULL,
    "StandardCost" NUMERIC(19,4) NOT NULL,
    "ListPrice" NUMERIC(19,4) NOT NULL,
    "Size" VARCHAR(5) NULL,
    "SizeUnitMeasureCode" CHAR(3) NULL,
    "WeightUnitMeasureCode" CHAR(3) NULL,
    "Weight" DECIMAL(8,2) NULL,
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
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT "PK_Product_ProductID" PRIMARY KEY ("ProductID")
);

CREATE TABLE "DatabaseLog" (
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

CREATE TABLE "ErrorLog" (
    "ErrorLogID" INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ErrorTime" TIMESTAMP NOT NULL DEFAULT NOW(),
    "UserName" VARCHAR(128) NOT NULL,
    "ErrorNumber" INT NOT NULL,
    "ErrorSeverity" INT NULL,
    "ErrorState" INT NULL,
    "ErrorProcedure" VARCHAR(126) NULL,
    "ErrorLine" INT NULL,
    "ErrorMessage" VARCHAR(4000) NOT NULL,
    CONSTRAINT "PK_ErrorLog_ErrorLogID" PRIMARY KEY ("ErrorLogID")
);

CREATE TABLE "Members" (
    "CustomerID" INT NOT NULL,
    "FirstName" VARCHAR(50) NULL,
    "LastName" VARCHAR(50) NULL,
    "Email" VARCHAR(100) NULL,
    "Phone" VARCHAR(20) NULL,
    "RegistrationDate" DATE NULL,
    "TotalOrderSum" DECIMAL(10,2) NULL,
    PRIMARY KEY ("CustomerID")
);

CREATE TABLE "Shopping" (
    "OrderID" INT NOT NULL,
    "CustomerID" INT NULL,
    "OrderDate" TIMESTAMP NULL,
    "TotalAmount" DECIMAL(10,2) NULL,
    "Status" VARCHAR(20) NULL,
    PRIMARY KEY ("OrderID")
);

CREATE TABLE "Coupons" (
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

CREATE TABLE "ProductSaleRegions" (
    "RegionID" INT NOT NULL,
    "RegionName" VARCHAR(50) NOT NULL
);

CREATE TABLE "ProductSales" (
    "SaleID" NUMERIC(18,0) NOT NULL,
    "ProductID" INT NOT NULL,
    "SaleDate" DATE NOT NULL,
    "Quantity" NUMERIC(10,0) NOT NULL,
    "UnitPrice" NUMERIC(9,2) NOT NULL,
    "TotalAmount" NUMERIC(11,2) NOT NULL,
    "CustomerID" INT NOT NULL,
    "SalePrice" NUMERIC(9,2) NULL,
    "RegionID" NUMERIC(10,0) NULL
);

-- ------------ Add constraints -----------

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_BirthDate" CHECK ("BirthDate" >= '1930-01-01' AND "BirthDate" <= (NOW() - INTERVAL '18 years')::DATE);

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_HireDate" CHECK ("HireDate" >= '1996-07-01' AND "HireDate" <= (NOW() + INTERVAL '1 day')::DATE);

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_VacationHours" CHECK ("VacationHours" >= -40 AND "VacationHours" <= 240);

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_EndDate" CHECK ("EndDate" > "StartDate" OR "EndDate" IS NULL);

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_PerAssemblyQty" CHECK ("PerAssemblyQty" >= 1.00);

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_ProductAssemblyID" CHECK ("ProductAssemblyID" <> "ComponentID");

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_DaysToManufacture" CHECK ("DaysToManufacture" >= 0);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_ListPrice" CHECK ("ListPrice" >= 0.00);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_ReorderPoint" CHECK ("ReorderPoint" > 0);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_SafetyStockLevel" CHECK ("SafetyStockLevel" > 0);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_SellEndDate" CHECK ("SellEndDate" >= "SellStartDate" OR "SellEndDate" IS NULL);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_StandardCost" CHECK ("StandardCost" >= 0.00);

ALTER TABLE "Product"
    ADD CONSTRAINT "CK_Product_Weight" CHECK ("Weight" > 0.00);

-- ------------ Add foreign keys -----------

ALTER TABLE "Address"
    ADD CONSTRAINT "FK_Address_Customer_CustomerId" FOREIGN KEY ("CustomerId") REFERENCES "Customer" ("Id") ON DELETE CASCADE;

ALTER TABLE "Offer"
    ADD CONSTRAINT "FK_Offer_Customer_CustomerId" FOREIGN KEY ("CustomerId") REFERENCES "Customer" ("Id") ON DELETE CASCADE;

ALTER TABLE "Offer"
    ADD CONSTRAINT "FK_Offer_ReferenceData_BookTypeId" FOREIGN KEY ("BookTypeId") REFERENCES "ReferenceData" ("Id");

ALTER TABLE "Offer"
    ADD CONSTRAINT "FK_Offer_ReferenceData_ConditionId" FOREIGN KEY ("ConditionId") REFERENCES "ReferenceData" ("Id");

ALTER TABLE "Offer"
    ADD CONSTRAINT "FK_Offer_ReferenceData_GenreId" FOREIGN KEY ("GenreId") REFERENCES "ReferenceData" ("Id");

ALTER TABLE "Offer"
    ADD CONSTRAINT "FK_Offer_ReferenceData_PublisherId" FOREIGN KEY ("PublisherId") REFERENCES "ReferenceData" ("Id");

ALTER TABLE "Order"
    ADD CONSTRAINT "FK_Order_Address_AddressId" FOREIGN KEY ("AddressId") REFERENCES "Address" ("Id") ON DELETE CASCADE;

ALTER TABLE "Order"
    ADD CONSTRAINT "FK_Order_Customer_CustomerId" FOREIGN KEY ("CustomerId") REFERENCES "Customer" ("Id");

ALTER TABLE "OrderItem"
    ADD CONSTRAINT "FK_OrderItem_Book_BookId" FOREIGN KEY ("BookId") REFERENCES "Book" ("Id") ON DELETE CASCADE;

ALTER TABLE "OrderItem"
    ADD CONSTRAINT "FK_OrderItem_Order_OrderId" FOREIGN KEY ("OrderId") REFERENCES "Order" ("Id") ON DELETE CASCADE;

ALTER TABLE "ShoppingCartItem"
    ADD CONSTRAINT "FK_ShoppingCartItem_Book_BookId" FOREIGN KEY ("BookId") REFERENCES "Book" ("Id") ON DELETE CASCADE;

ALTER TABLE "ShoppingCartItem"
    ADD CONSTRAINT "FK_ShoppingCartItem_ShoppingCart_ShoppingCartId" FOREIGN KEY ("ShoppingCartId") REFERENCES "ShoppingCart" ("Id") ON DELETE CASCADE;

-- ------------ Create indexes -----------

CREATE INDEX "IX_Address_CustomerId" ON "Address" ("CustomerId");
CREATE UNIQUE INDEX "AK_Author_LoginID" ON "Author" ("LoginID");
CREATE UNIQUE INDEX "AK_Author_NationalIDNumber" ON "Author" ("NationalIDNumber");
CREATE INDEX "IX_Author_OrganizationNode" ON "Author" ("OrganizationNode");
CREATE UNIQUE INDEX "AK_BillOfMaterials_ProductAssemblyID_ComponentID_StartDate"
    ON "BillOfMaterials" ("ProductAssemblyID", "ComponentID", "StartDate");
CREATE INDEX "IX_BillOfMaterials_UnitMeasureCode" ON "BillOfMaterials" ("UnitMeasureCode");
CREATE INDEX "IX_Book_BookTypeId" ON "Book" ("BookTypeId");
CREATE INDEX "IX_Book_ConditionId" ON "Book" ("ConditionId");
CREATE INDEX "IX_Book_GenreId" ON "Book" ("GenreId");
CREATE INDEX "IX_Book_PublisherId" ON "Book" ("PublisherId");
CREATE UNIQUE INDEX "IX_Customer_Sub" ON "Customer" ("Sub");
CREATE INDEX "IX_Offer_BookTypeId" ON "Offer" ("BookTypeId");
CREATE INDEX "IX_Offer_ConditionId" ON "Offer" ("ConditionId");
CREATE INDEX "IX_Offer_CustomerId" ON "Offer" ("CustomerId");
CREATE INDEX "IX_Offer_GenreId" ON "Offer" ("GenreId");
CREATE INDEX "IX_Offer_PublisherId" ON "Offer" ("PublisherId");
CREATE INDEX "IX_Order_AddressId" ON "Order" ("AddressId");
CREATE INDEX "IX_Order_CustomerId" ON "Order" ("CustomerId");
CREATE INDEX "IX_OrderItem_BookId" ON "OrderItem" ("BookId");
CREATE INDEX "IX_OrderItem_OrderId" ON "OrderItem" ("OrderId");
CREATE UNIQUE INDEX "AK_Person_rowguid" ON "Person" ("rowguid");
CREATE INDEX "IX_Person_LastName_FirstName_MiddleName" ON "Person" ("LastName", "FirstName", "MiddleName");
CREATE UNIQUE INDEX "AK_Product_Name" ON "Product" ("Name");
CREATE UNIQUE INDEX "AK_Product_ProductNumber" ON "Product" ("ProductNumber");
CREATE UNIQUE INDEX "AK_Product_rowguid" ON "Product" ("rowguid");
CREATE INDEX "IX_ShoppingCartItem_BookId" ON "ShoppingCartItem" ("BookId");
CREATE INDEX "IX_ShoppingCartItem_ShoppingCartId" ON "ShoppingCartItem" ("ShoppingCartId");

-- ------------ Create views -----------

CREATE VIEW "VwTopMembers" AS
SELECT *
FROM (
    SELECT
        c."CustomerID",
        c."FirstName",
        c."LastName",
        SUM(o."TotalAmount") AS "TotalSpent"
    FROM "Members" c
    JOIN "Shopping" o ON c."CustomerID" = o."CustomerID"
    GROUP BY c."CustomerID", c."FirstName", c."LastName"
    ORDER BY "TotalSpent" DESC
    FETCH FIRST 50 PERCENT ROWS ONLY
) sub;

CREATE VIEW "VwOpenCoupons" AS
SELECT
    t."TicketID",
    c."FirstName",
    c."LastName",
    t."IssueDescription",
    t."CreatedDate",
    (CURRENT_DATE - t."CreatedDate"::DATE) AS "DaysOpen"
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
    FORMAT(
        'Hi, %s! Your order #%s for $%s will be shipped shortly. Thank you!',
        c."FirstName",
        CAST(o."OrderID" AS VARCHAR),
        CAST(o."TotalAmount" AS VARCHAR)
    ) AS "GreetingMessage"
FROM "Shopping" o
JOIN "Members" c ON c."CustomerID" = o."CustomerID";

CREATE VIEW "VwRegionalSales" ("RegionName", "RegionSalesSum") AS
SELECT
    CASE "RegionID"::INT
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
        ELSE NULL
    END AS "RegionName",
    SUM("Quantity" * "SalePrice") AS "RegionSalesSum"
FROM "ProductSales"
GROUP BY CASE "RegionID"::INT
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
    ELSE NULL
END;

-- ------------ Create functions -----------

CREATE OR REPLACE FUNCTION ufn_calculate_customer_lifetime_value(p_customer_id INT)
RETURNS DECIMAL(10,2) LANGUAGE plpgsql AS $$
DECLARE
    v_total_spent DECIMAL(10,2);
    v_first_order_date DATE;
    v_days_since_first_order INT;
    v_lifetime_value DECIMAL(10,2);
BEGIN
    SELECT SUM("TotalAmount"), MIN("OrderDate"::DATE)
    INTO v_total_spent, v_first_order_date
    FROM "Shopping"
    WHERE "CustomerID" = p_customer_id AND TRIM("Status") != 'Refund Requested';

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
RETURNS TIMESTAMP LANGUAGE sql AS $$
    SELECT TIMESTAMP '2004-07-01' - INTERVAL '2 milliseconds';
$$;

CREATE OR REPLACE FUNCTION ufn_get_accounting_start_date()
RETURNS TIMESTAMP LANGUAGE sql AS $$
    SELECT TIMESTAMP '2003-07-01';
$$;

CREATE OR REPLACE FUNCTION ufn_get_document_status_text(p_status SMALLINT)
RETURNS VARCHAR(16) LANGUAGE plpgsql AS $$
DECLARE v_ret VARCHAR(16);
BEGIN
    v_ret := CASE p_status WHEN 1 THEN 'Pending approval' WHEN 2 THEN 'Approved' WHEN 3 THEN 'Obsolete' ELSE '** Invalid **' END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_purchase_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15) LANGUAGE plpgsql AS $$
DECLARE v_ret VARCHAR(15);
BEGIN
    v_ret := CASE p_status WHEN 1 THEN 'Pending' WHEN 2 THEN 'Approved' WHEN 3 THEN 'Rejected' WHEN 4 THEN 'Complete' ELSE '** Invalid **' END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_get_sales_order_status_text(p_status SMALLINT)
RETURNS VARCHAR(15) LANGUAGE plpgsql AS $$
DECLARE v_ret VARCHAR(15);
BEGIN
    v_ret := CASE p_status WHEN 1 THEN 'In process' WHEN 2 THEN 'Approved' WHEN 3 THEN 'Backordered' WHEN 4 THEN 'Rejected' WHEN 5 THEN 'Shipped' WHEN 6 THEN 'Cancelled' ELSE '** Invalid **' END;
    RETURN v_ret;
END;
$$;

CREATE OR REPLACE FUNCTION ufn_leading_zeros(p_value INT)
RETURNS VARCHAR(8) LANGUAGE plpgsql AS $$
DECLARE v_return_value VARCHAR(8);
BEGIN
    v_return_value := CAST(p_value AS VARCHAR(8));
    v_return_value := REPEAT('0', 8 - LENGTH(v_return_value)) || v_return_value;
    RETURN v_return_value;
END;
$$;

CREATE OR REPLACE FUNCTION usp_update_author_personal_info(
    p_business_entity_id INT,
    p_national_id_number VARCHAR(15),
    p_birth_date DATE,
    p_marital_status CHAR(1),
    p_gender CHAR(1)
) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    UPDATE "Author"
    SET "NationalIDNumber" = p_national_id_number,
        "BirthDate" = p_birth_date,
        "MaritalStatus" = p_marital_status,
        "Gender" = p_gender
    WHERE "BusinessEntityID" = p_business_entity_id;
EXCEPTION WHEN OTHERS THEN RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_delete_author(p_business_entity_id INT)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_rows_affected INT;
BEGIN
    DELETE FROM "Author" WHERE "BusinessEntityID" = p_business_entity_id;
    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;
    IF v_rows_affected = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID.';
    END IF;
EXCEPTION WHEN OTHERS THEN RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_product_data()
RETURNS TABLE ("ProductID" INT, "Name" VARCHAR(100), "ProductNumber" VARCHAR(25), "SafetyStockLevel" SMALLINT)
LANGUAGE sql AS $$
    SELECT "ProductID", "Name", "ProductNumber", "SafetyStockLevel" FROM "Product";
$$;

CREATE OR REPLACE FUNCTION usp_update_author_login(
    p_business_entity_id INT,
    p_organization_node VARCHAR,
    p_login_id VARCHAR(256),
    p_job_title VARCHAR(50),
    p_hire_date TIMESTAMP,
    p_current_flag BOOLEAN
) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    UPDATE "Author"
    SET "OrganizationNode" = p_organization_node,
        "LoginID" = p_login_id,
        "JobTitle" = p_job_title,
        "HireDate" = p_hire_date::DATE,
        "CurrentFlag" = p_current_flag
    WHERE "BusinessEntityID" = p_business_entity_id;
EXCEPTION WHEN OTHERS THEN RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_log_error()
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    -- PostgreSQL error logging placeholder
    RAISE NOTICE 'Error logged';
END;
$$;

CREATE OR REPLACE FUNCTION usp_print_error()
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    RAISE NOTICE 'Error occurred';
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_bill_of_materials(p_start_product_id INT, p_check_date TIMESTAMP)
RETURNS TABLE (
    "ProductAssemblyID" INT, "ComponentID" INT, "ComponentDesc" VARCHAR(100),
    "TotalQuantity" DECIMAL, "StandardCost" NUMERIC, "ListPrice" NUMERIC,
    "BOMLevel" SMALLINT, "RecursionLevel" INT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE bom_cte AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name" AS "ComponentDesc",
               b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0 AS "RecursionLevel"
        FROM "BillOfMaterials" b
        INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE b."ProductAssemblyID" = p_start_product_id
          AND p_check_date >= b."StartDate"
          AND p_check_date <= COALESCE(b."EndDate", p_check_date)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name",
               b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM bom_cte cte
        INNER JOIN "BillOfMaterials" b ON b."ProductAssemblyID" = cte."ComponentID"
        INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE p_check_date >= b."StartDate"
          AND p_check_date <= COALESCE(b."EndDate", p_check_date)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc",
           SUM(b."PerAssemblyQty") AS "TotalQuantity", b."StandardCost", b."ListPrice",
           b."BOMLevel", b."RecursionLevel"
    FROM bom_cte b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel",
             b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_author_managers(p_business_entity_id INT)
RETURNS TABLE (
    "RecursionLevel" INT, "BusinessEntityID" INT, "FirstName" VARCHAR(100),
    "LastName" VARCHAR(100), "OrganizationNode" VARCHAR(50),
    "ManagerFirstName" VARCHAR(100), "ManagerLastName" VARCHAR(100)
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE emp_cte AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", 0 AS "RecursionLevel"
        FROM "Author" e
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_business_entity_id
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", cte."RecursionLevel" + 1
        FROM "Author" e
        INNER JOIN emp_cte cte ON LEFT(e."OrganizationNode", LENGTH(e."OrganizationNode") - 1) = cte."OrganizationNode"
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."BusinessEntityID", cte."FirstName", cte."LastName",
           cte."OrganizationNode", p."FirstName" AS "ManagerFirstName", p."LastName" AS "ManagerLastName"
    FROM emp_cte cte
    INNER JOIN "Author" e ON LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1) = e."OrganizationNode"
    INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_manager_authors(p_business_entity_id INT)
RETURNS TABLE (
    "RecursionLevel" INT, "OrganizationNode" VARCHAR(50),
    "ManagerFirstName" VARCHAR(100), "ManagerLastName" VARCHAR(100),
    "BusinessEntityID" INT, "FirstName" VARCHAR(100), "LastName" VARCHAR(100)
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE emp_cte AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", 0 AS "RecursionLevel"
        FROM "Author" e
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_business_entity_id
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", cte."RecursionLevel" + 1
        FROM "Author" e
        INNER JOIN emp_cte cte ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."OrganizationNode",
           p."FirstName" AS "ManagerFirstName", p."LastName" AS "ManagerLastName",
           cte."BusinessEntityID", cte."FirstName", cte."LastName"
    FROM emp_cte cte
    INNER JOIN "Author" e ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
    INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_where_used_product_id(p_start_product_id INT, p_check_date TIMESTAMP)
RETURNS TABLE (
    "ProductAssemblyID" INT, "ComponentID" INT, "ComponentDesc" VARCHAR(100),
    "TotalQuantity" DECIMAL, "StandardCost" NUMERIC, "ListPrice" NUMERIC,
    "BOMLevel" SMALLINT, "RecursionLevel" INT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE bom_cte AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name" AS "ComponentDesc",
               b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0 AS "RecursionLevel"
        FROM "BillOfMaterials" b
        INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE b."ComponentID" = p_start_product_id
          AND p_check_date >= b."StartDate"
          AND p_check_date <= COALESCE(b."EndDate", p_check_date)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name",
               b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM bom_cte cte
        INNER JOIN "BillOfMaterials" b ON cte."ProductAssemblyID" = b."ComponentID"
        INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE p_check_date >= b."StartDate"
          AND p_check_date <= COALESCE(b."EndDate", p_check_date)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc",
           SUM(b."PerAssemblyQty") AS "TotalQuantity", b."StandardCost", b."ListPrice",
           b."BOMLevel", b."RecursionLevel"
    FROM bom_cte b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel",
             b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_top_region(p_percent INT)
RETURNS TABLE (
    "RegionID" INT, "RegionName" VARCHAR(50), "NumberOfSales" BIGINT,
    "TotalSalesAmount" NUMERIC, "NumberOfMembers" BIGINT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH half_year_sales AS (
        SELECT psr."RegionID", psr."RegionName",
               COUNT(ps."SaleID") AS "NumberOfSales",
               SUM(ps."TotalAmount") AS "TotalSalesAmount",
               COUNT(DISTINCT ps."CustomerID") AS "NumberOfMembers"
        FROM "ProductSaleRegions" psr
        LEFT JOIN "ProductSales" ps ON psr."RegionID" = ps."RegionID"
        WHERE ps."SaleDate" >= (NOW() - INTERVAL '6 months')::DATE
        GROUP BY psr."RegionID", psr."RegionName"
    )
    SELECT * FROM half_year_sales
    ORDER BY "NumberOfSales" DESC
    LIMIT (SELECT CEIL(COUNT(*) * p_percent / 100.0) FROM half_year_sales);
END;
$$;

CREATE OR REPLACE FUNCTION usp_delete_old_coupons(p_days_old INT)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    v_deleted_count INT := 0;
    v_coupons_count INT;
BEGIN
    CREATE TEMP TABLE coupons_to_delete AS
    SELECT "TicketID", "CreatedDate"
    FROM "Coupons"
    WHERE TRIM("Status") = 'Closed' AND "ResolvedDate" <= (NOW() - (p_days_old || ' days')::INTERVAL);

    SELECT COUNT(*) INTO v_coupons_count FROM coupons_to_delete;

    IF v_coupons_count > 0 THEN
        DELETE FROM "Coupons" t USING coupons_to_delete d WHERE t."TicketID" = d."TicketID";
        GET DIAGNOSTICS v_deleted_count = ROW_COUNT;
        RAISE NOTICE 'Deleted % coupons.', v_deleted_count;
    ELSE
        RAISE NOTICE 'No coupons found matching the criteria.';
    END IF;

    DROP TABLE IF EXISTS coupons_to_delete;
END;
$$;

CREATE OR REPLACE FUNCTION usp_process_refunds()
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    v_refund_count INT := 0;
    v_max_id INT;
BEGIN
    SELECT MAX("TicketID") INTO v_max_id FROM "Coupons";

    CREATE TEMP TABLE refund_requests AS
    SELECT "OrderID", "CustomerID", "TotalAmount"
    FROM "Shopping"
    WHERE TRIM("Status") = 'Refund Requested';

    UPDATE "Shopping" o SET "Status" = 'Refunded'
    FROM refund_requests r WHERE o."OrderID" = r."OrderID";

    INSERT INTO "Coupons" ("TicketID", "CustomerID", "OrderID", "IssueDescription", "CreatedDate", "Status")
    SELECT v_max_id + ROW_NUMBER() OVER (ORDER BY "OrderID"),
           "CustomerID", "OrderID",
           'Refund processed for $' || CAST("TotalAmount" AS VARCHAR(20)),
           NOW(), 'Closed'
    FROM refund_requests;

    GET DIAGNOSTICS v_refund_count = ROW_COUNT;
    RAISE NOTICE 'Processed % refunds.', v_refund_count;

    DROP TABLE IF EXISTS refund_requests;
END;
$$;

CREATE OR REPLACE FUNCTION usp_shopping_level_amount(p_percent INT, p_amount NUMERIC)
RETURNS TABLE ("OrderID" INT, "AmountLevel" TEXT) LANGUAGE sql AS $$
    SELECT "OrderID",
           '|' || CASE WHEN p_percent > 100 THEN
               CASE WHEN "TotalAmount" > p_amount THEN 'more than' ELSE 'less than' END
           END || '|' AS "AmountLevel"
    FROM "Shopping";
$$;

-- ------------ Seed data -----------

-- ReferenceData
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (1, 2, 'Hardcover', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (2, 2, 'Trade Paperback', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (3, 2, 'Mass Market Paperback', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (4, 1, 'New', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (5, 1, 'Like New', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (6, 1, 'Good', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (7, 1, 'Acceptable', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (8, 3, 'Biographies', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (9, 3, 'Children''s Books', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (10, 3, 'History', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (11, 3, 'Literature & Fiction', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (12, 3, 'Mystery, Thriller & Suspense', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (13, 3, 'Science Fiction & Fantasy', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (14, 3, 'Travel', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (15, 0, 'Arcadia Books', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (16, 0, 'Astral Publishing', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (17, 0, 'Moonlight Publishing', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (18, 0, 'Dreamscape Press', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (19, 0, 'Enchanted Library', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (20, 0, 'Fantasia House', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (21, 0, 'Horizon Books', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (22, 0, 'Infinity Press', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (23, 0, 'Paradigm Publishing', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');
INSERT INTO "ReferenceData" OVERRIDING SYSTEM VALUE ("Id", "DataType", "Text", "CreatedBy", "CreatedOn", "UpdatedOn") VALUES (24, 0, 'Aurora Publishing', 'System', '2025-08-25T01:52:39.660', '2025-08-25T01:52:39.660');

-- Reset sequence for ReferenceData
SELECT setval(pg_get_serial_sequence('"ReferenceData"', 'Id'), (SELECT MAX("Id") FROM "ReferenceData"));

-- ProductSaleRegions
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (1, 'North America');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (2, 'Europe');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (3, 'Asia');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (4, 'South America');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (5, 'Africa');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (6, 'Australia');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (7, 'Middle East');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (8, 'Central America');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (9, 'Eastern Europe');
INSERT INTO "ProductSaleRegions" ("RegionID", "RegionName") VALUES (10, 'Western Europe');

-- Shopping data
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (1, 1, TIMESTAMP '2022-01-10T00:00:00', 100.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (2, 2, TIMESTAMP '2022-02-20T00:00:00', 75.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (3, 3, TIMESTAMP '2022-03-25T00:00:00', 200.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (4, 4, TIMESTAMP '2022-04-15T00:00:00', 50.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (5, 5, TIMESTAMP '2022-05-30T00:00:00', 125.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (6, 6, TIMESTAMP '2022-06-05T00:00:00', 80.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (7, 7, TIMESTAMP '2022-06-10T00:00:00', 90.00, 'Refund Requested');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (8, 8, TIMESTAMP '2022-07-01T00:00:00', 120.50, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (9, 9, TIMESTAMP '2022-07-15T00:00:00', 65.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (10, 10, TIMESTAMP '2022-08-10T00:00:00', 180.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (11, 11, TIMESTAMP '2022-08-20T00:00:00', 95.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (12, 12, TIMESTAMP '2022-09-05T00:00:00', 110.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (13, 13, TIMESTAMP '2022-09-15T00:00:00', 75.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (14, 14, TIMESTAMP '2022-10-01T00:00:00', 85.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (15, 15, TIMESTAMP '2022-10-10T00:00:00', 95.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (16, 16, TIMESTAMP '2022-11-01T00:00:00', 60.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (17, 17, TIMESTAMP '2022-11-15T00:00:00', 125.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (18, 18, TIMESTAMP '2022-12-01T00:00:00', 90.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (19, 19, TIMESTAMP '2022-12-10T00:00:00', 105.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (20, 1, TIMESTAMP '2022-12-20T00:00:00', 80.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (21, 2, TIMESTAMP '2023-01-05T00:00:00', 65.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (22, 3, TIMESTAMP '2023-01-15T00:00:00', 110.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (23, 4, TIMESTAMP '2023-02-01T00:00:00', 95.50, 'Refund Requested');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (24, 5, TIMESTAMP '2023-02-10T00:00:00', 85.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (25, 6, TIMESTAMP '2023-03-01T00:00:00', 120.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (26, 7, TIMESTAMP '2023-03-15T00:00:00', 75.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (27, 8, TIMESTAMP '2023-04-01T00:00:00', 105.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (28, 9, TIMESTAMP '2023-04-10T00:00:00', 90.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (29, 10, TIMESTAMP '2023-05-01T00:00:00', 80.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (30, 11, TIMESTAMP '2023-05-15T00:00:00', 95.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (31, 12, TIMESTAMP '2023-06-01T00:00:00', 65.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (32, 13, TIMESTAMP '2023-06-10T00:00:00', 110.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (33, 14, TIMESTAMP '2023-07-01T00:00:00', 85.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (34, 15, TIMESTAMP '2023-07-15T00:00:00', 75.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (35, 16, TIMESTAMP '2023-08-01T00:00:00', 100.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (36, 17, TIMESTAMP '2023-08-10T00:00:00', 60.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (37, 18, TIMESTAMP '2023-09-01T00:00:00', 125.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (38, 19, TIMESTAMP '2023-09-15T00:00:00', 90.50, 'Refund Requested');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (39, 1, TIMESTAMP '2023-10-01T00:00:00', 105.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (40, 2, TIMESTAMP '2023-10-10T00:00:00', 80.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (41, 3, TIMESTAMP '2023-11-01T00:00:00', 95.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (42, 4, TIMESTAMP '2023-11-15T00:00:00', 110.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (43, 5, TIMESTAMP '2023-12-01T00:00:00', 85.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (44, 6, TIMESTAMP '2023-12-10T00:00:00', 75.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (45, 7, TIMESTAMP '2024-01-01T00:00:00', 100.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (46, 8, TIMESTAMP '2024-01-15T00:00:00', 65.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (47, 9, TIMESTAMP '2024-02-01T00:00:00', 120.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (48, 10, TIMESTAMP '2024-02-10T00:00:00', 90.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (49, 11, TIMESTAMP '2024-03-01T00:00:00', 105.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (50, 12, TIMESTAMP '2024-03-15T00:00:00', 80.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (51, 13, TIMESTAMP '2024-04-01T00:00:00', 95.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (52, 14, TIMESTAMP '2024-04-10T00:00:00', 110.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (53, 15, TIMESTAMP '2024-05-01T00:00:00', 85.50, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (54, 16, TIMESTAMP '2024-05-15T00:00:00', 75.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (55, 17, TIMESTAMP '2024-06-01T00:00:00', 100.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (56, 18, TIMESTAMP '2024-06-10T00:00:00', 60.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (57, 19, TIMESTAMP '2024-07-01T00:00:00', 125.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (58, 1, TIMESTAMP '2024-07-15T00:00:00', 90.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (59, 2, TIMESTAMP '2024-08-01T00:00:00', 105.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (60, 3, TIMESTAMP '2024-08-10T00:00:00', 80.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (61, 4, TIMESTAMP '2024-09-01T00:00:00', 95.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (62, 5, TIMESTAMP '2024-09-15T00:00:00', 110.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (63, 6, TIMESTAMP '2024-10-01T00:00:00', 85.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (64, 7, TIMESTAMP '2024-10-10T00:00:00', 75.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (65, 8, TIMESTAMP '2024-11-01T00:00:00', 100.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (66, 9, TIMESTAMP '2024-11-15T00:00:00', 65.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (67, 10, TIMESTAMP '2024-12-01T00:00:00', 120.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (68, 11, TIMESTAMP '2024-12-10T00:00:00', 90.50, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (69, 12, TIMESTAMP '2025-01-01T00:00:00', 105.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (70, 13, TIMESTAMP '2025-01-15T00:00:00', 80.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (71, 14, TIMESTAMP '2025-02-01T00:00:00', 95.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (72, 15, TIMESTAMP '2025-02-10T00:00:00', 110.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (73, 16, TIMESTAMP '2025-03-01T00:00:00', 85.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (74, 17, TIMESTAMP '2025-03-15T00:00:00', 75.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (75, 18, TIMESTAMP '2025-04-01T00:00:00', 100.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (76, 19, TIMESTAMP '2025-04-10T00:00:00', 65.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (77, 1, TIMESTAMP '2025-05-01T00:00:00', 120.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (78, 2, TIMESTAMP '2025-05-15T00:00:00', 90.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (79, 3, TIMESTAMP '2025-06-01T00:00:00', 105.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (80, 4, TIMESTAMP '2025-06-10T00:00:00', 80.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (81, 5, TIMESTAMP '2025-07-01T00:00:00', 95.25, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (82, 6, TIMESTAMP '2025-07-15T00:00:00', 110.00, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (83, 7, TIMESTAMP '2025-08-01T00:00:00', 85.50, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (84, 8, TIMESTAMP '2025-08-10T00:00:00', 75.75, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (85, 9, TIMESTAMP '2025-09-01T00:00:00', 100.25, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (86, 10, TIMESTAMP '2025-09-15T00:00:00', 60.00, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (87, 11, TIMESTAMP '2025-10-01T00:00:00', 125.50, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (88, 12, TIMESTAMP '2025-10-10T00:00:00', 90.25, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (89, 13, TIMESTAMP '2025-11-01T00:00:00', 105.00, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (90, 14, TIMESTAMP '2025-11-15T00:00:00', 80.75, 'Processing');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (91, 15, TIMESTAMP '2025-12-01T00:00:00', 95.50, 'Pending');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (92, 16, TIMESTAMP '2025-12-10T00:00:00', 110.25, 'Cancelled');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (93, 17, TIMESTAMP '2026-01-01T00:00:00', 85.00, 'Delivered');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (94, 18, TIMESTAMP '2026-01-15T00:00:00', 75.50, 'Shipped');
INSERT INTO "Shopping" ("OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status") VALUES (95, 19, TIMESTAMP '2026-02-01T00:00:00', 100.75, 'Processing');

-- ProductSales data
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (334, 229, DATE '2004-07-24', 3, 399.99, 3142.85, 385, 416.03, 8);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (335, 219, DATE '2023-08-24', 1, 1299.73, 1267.45, 336, 1425.85, 5);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (336, 247, DATE '2024-09-01', 3, 339.99, 336.62, 362, 361.74, 8);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (337, 257, DATE '2024-06-20', 2, 84.95, 733.41, 233, 83.68, 4);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (338, 218, DATE '2024-09-26', 9, 1388.89, 8497.62, 748, 1459.98, 1);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (339, 220, DATE '2023-05-15', 4, 899.99, 3599.96, 400, 912.00, 2);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (340, 221, DATE '2024-02-28', 2, 1199.99, 2399.98, 401, 1224.00, 3);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (341, 222, DATE '2022-11-30', 6, 499.99, 2999.94, 402, 528.00, 4);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (342, 223, DATE '2023-09-01', 3, 699.99, 2099.97, 403, 720.00, 5);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (343, 224, DATE '2024-04-15', 5, 399.99, 1999.95, 404, 416.00, 6);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (344, 225, DATE '2022-12-25', 8, 249.99, 1999.92, 405, 264.00, 7);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (345, 226, DATE '2023-07-10', 7, 349.99, 2449.93, 406, 368.00, 8);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (346, 227, DATE '2024-03-20', 4, 599.99, 2399.96, 407, 624.00, 9);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (347, 228, DATE '2022-10-05', 9, 199.99, 1799.91, 408, 216.00, 10);
INSERT INTO "ProductSales" ("SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID") VALUES (348, 229, DATE '2023-06-18', 6, 399.99, 2399.94, 409, 416.00, 1);

-- Note: Author, Person, BillOfMaterials, and Product data from the original SQL Server dump
-- are preserved in the adven.sql file and should be loaded separately.
-- The application tables (Customer, Address, Book, Order, etc.) will be populated
-- by the EF Core migrations and application seed data.
