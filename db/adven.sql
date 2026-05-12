/*============================================================================
  File:     adven.sql (PostgreSQL version)

  Summary:  Creates additional tables and objects for the workshop.
            Converted from SQL Server T-SQL to PostgreSQL.
============================================================================*/

-- ------------ Drop functions/procedures if they exist -----------

DROP FUNCTION IF EXISTS usp_update_author_login(INT, VARCHAR, VARCHAR, VARCHAR, TIMESTAMP, BOOLEAN);
DROP FUNCTION IF EXISTS usp_update_author_personal_info(INT, VARCHAR, DATE, CHAR, CHAR);
DROP FUNCTION IF EXISTS usp_get_bill_of_materials(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_get_author_managers(INT);
DROP FUNCTION IF EXISTS usp_get_manager_authors(INT);
DROP FUNCTION IF EXISTS usp_get_where_used_product_id(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS usp_log_error();
DROP FUNCTION IF EXISTS usp_print_error();
DROP FUNCTION IF EXISTS usp_search_candidate_resumes();
DROP FUNCTION IF EXISTS usp_delete_author(INT);
DROP FUNCTION IF EXISTS usp_get_product_data();
DROP FUNCTION IF EXISTS ufn_get_accounting_end_date();
DROP FUNCTION IF EXISTS ufn_get_accounting_start_date();
DROP FUNCTION IF EXISTS ufn_get_document_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_product_dealer_price(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS ufn_get_product_list_price(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS ufn_get_product_standard_cost(INT, TIMESTAMP);
DROP FUNCTION IF EXISTS ufn_get_purchase_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_sales_order_status_text(SMALLINT);
DROP FUNCTION IF EXISTS ufn_get_stock(INT);
DROP FUNCTION IF EXISTS ufn_leading_zeros(INT);
DROP FUNCTION IF EXISTS ufn_get_contact_information(INT);

-- Drop foreign key constraints if they exist
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'fk_book_referencedata_booktypeid') THEN
        ALTER TABLE "Book" DROP CONSTRAINT fk_book_referencedata_booktypeid;
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'fk_book_referencedata_conditionid') THEN
        ALTER TABLE "Book" DROP CONSTRAINT fk_book_referencedata_conditionid;
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'fk_book_referencedata_genreid') THEN
        ALTER TABLE "Book" DROP CONSTRAINT fk_book_referencedata_genreid;
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'fk_book_referencedata_publisherid') THEN
        ALTER TABLE "Book" DROP CONSTRAINT fk_book_referencedata_publisherid;
    END IF;
END $$;

-- ------------ Drop tables if they exist -----------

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
DROP FUNCTION IF EXISTS usp_delete_old_coupons(INT);
DROP FUNCTION IF EXISTS usp_process_refunds();
DROP FUNCTION IF EXISTS usp_shopping_level_amount(INT, NUMERIC);
DROP FUNCTION IF EXISTS usp_get_top_region(INT);
DROP FUNCTION IF EXISTS ufn_calculate_customer_lifetime_value(INT);

-- ------------ Create tables -----------

CREATE TABLE "Author" (
    "BusinessEntityID" SERIAL NOT NULL,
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
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW()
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
    "BillOfMaterialsID" SERIAL NOT NULL,
    "ProductAssemblyID" INT NULL,
    "ComponentID" INT NOT NULL,
    "StartDate" TIMESTAMP NOT NULL DEFAULT NOW(),
    "EndDate" TIMESTAMP NULL,
    "UnitMeasureCode" CHAR(3) NOT NULL,
    "BOMLevel" SMALLINT NOT NULL,
    "PerAssemblyQty" DECIMAL(8,2) NOT NULL DEFAULT 1.00,
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE "Product" (
    "ProductID" SERIAL NOT NULL,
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
    "ModifiedDate" TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE "ErrorLog" (
    "ErrorLogID" SERIAL NOT NULL,
    "ErrorTime" TIMESTAMP NOT NULL DEFAULT NOW(),
    "UserName" VARCHAR(128) NOT NULL,
    "ErrorNumber" INT NOT NULL,
    "ErrorSeverity" INT NULL,
    "ErrorState" INT NULL,
    "ErrorProcedure" VARCHAR(126) NULL,
    "ErrorLine" INT NULL,
    "ErrorMessage" VARCHAR(4000) NOT NULL
);

CREATE TABLE "DatabaseLog" (
    "DatabaseLogID" SERIAL NOT NULL,
    "PostTime" TIMESTAMP NOT NULL,
    "DatabaseUser" VARCHAR(128) NOT NULL,
    "Event" VARCHAR(128) NOT NULL,
    "Schema" VARCHAR(128) NULL,
    "Object" VARCHAR(128) NULL,
    "TSQL" TEXT NOT NULL,
    "XmlEvent" TEXT NOT NULL
);

-- ------------ Add constraints -----------

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_BirthDate" CHECK ("BirthDate" >= '1930-01-01' AND "BirthDate" <= (NOW() - INTERVAL '18 years')::DATE);

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_HireDate" CHECK ("HireDate" >= '1996-07-01' AND "HireDate" <= (NOW() + INTERVAL '1 day')::DATE);

ALTER TABLE "Author"
    ADD CONSTRAINT "CK_Author_VacationHours" CHECK ("VacationHours" >= -40 AND "VacationHours" <= 240);

ALTER TABLE "Author"
    ADD CONSTRAINT "PK_Author_BusinessEntityID" PRIMARY KEY ("BusinessEntityID");

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_EndDate" CHECK ("EndDate" > "StartDate" OR "EndDate" IS NULL);

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_PerAssemblyQty" CHECK ("PerAssemblyQty" >= 1.00);

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "CK_BillOfMaterials_ProductAssemblyID" CHECK ("ProductAssemblyID" <> "ComponentID");

ALTER TABLE "BillOfMaterials"
    ADD CONSTRAINT "PK_BillOfMaterials_BillOfMaterialsID" PRIMARY KEY ("BillOfMaterialsID");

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

ALTER TABLE "Product"
    ADD CONSTRAINT "PK_Product_ProductID" PRIMARY KEY ("ProductID");

ALTER TABLE "DatabaseLog"
    ADD CONSTRAINT "PK_DatabaseLog_DatabaseLogID" PRIMARY KEY ("DatabaseLogID");

ALTER TABLE "ErrorLog"
    ADD CONSTRAINT "PK_ErrorLog_ErrorLogID" PRIMARY KEY ("ErrorLogID");

-- ------------ Create indexes -----------

CREATE UNIQUE INDEX "AK_Author_LoginID" ON "Author" ("LoginID");
CREATE UNIQUE INDEX "AK_Author_NationalIDNumber" ON "Author" ("NationalIDNumber");
CREATE UNIQUE INDEX "AK_Person_rowguid" ON "Person" ("rowguid");
CREATE INDEX "IX_Person_LastName_FirstName_MiddleName" ON "Person" ("LastName", "FirstName", "MiddleName");
CREATE INDEX "IX_Author_OrganizationNode" ON "Author" ("OrganizationNode");
CREATE UNIQUE INDEX "AK_BillOfMaterials_ProductAssemblyID_ComponentID_StartDate"
    ON "BillOfMaterials" ("ProductAssemblyID", "ComponentID", "StartDate");
CREATE INDEX "IX_BillOfMaterials_UnitMeasureCode" ON "BillOfMaterials" ("UnitMeasureCode");
CREATE UNIQUE INDEX "AK_Product_Name" ON "Product" ("Name");
CREATE UNIQUE INDEX "AK_Product_ProductNumber" ON "Product" ("ProductNumber");
CREATE UNIQUE INDEX "AK_Product_rowguid" ON "Product" ("rowguid");

-- ------------ Create stored procedures as PostgreSQL functions -----------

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
EXCEPTION WHEN OTHERS THEN
    RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_delete_author(
    p_business_entity_id INT
) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    v_rows_affected INT;
BEGIN
    DELETE FROM "Author"
    WHERE "BusinessEntityID" = p_business_entity_id;

    GET DIAGNOSTICS v_rows_affected = ROW_COUNT;

    IF v_rows_affected = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID.';
    END IF;
EXCEPTION WHEN OTHERS THEN
    RAISE;
END;
$$;

CREATE OR REPLACE FUNCTION usp_get_product_data()
RETURNS TABLE (
    "ProductID" INT,
    "Name" VARCHAR(100),
    "ProductNumber" VARCHAR(25),
    "SafetyStockLevel" SMALLINT
) LANGUAGE sql AS $$
    SELECT
        "ProductID",
        "Name",
        "ProductNumber",
        "SafetyStockLevel"
    FROM "Product";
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
RETURNS VARCHAR(15) LANGUAGE plpgsql AS $$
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
RETURNS VARCHAR(15) LANGUAGE plpgsql AS $$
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

-- ------------ Create additional tables -----------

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

-- ------------ Create additional procedures -----------

CREATE OR REPLACE FUNCTION usp_get_top_region(p_percent INT)
RETURNS TABLE (
    "RegionID" INT,
    "RegionName" VARCHAR(50),
    "NumberOfSales" BIGINT,
    "TotalSalesAmount" NUMERIC,
    "NumberOfMembers" BIGINT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    WITH half_year_sales AS (
        SELECT
            psr."RegionID",
            psr."RegionName",
            COUNT(ps."SaleID") AS "NumberOfSales",
            SUM(ps."TotalAmount") AS "TotalSalesAmount",
            COUNT(DISTINCT ps."CustomerID") AS "NumberOfMembers"
        FROM "ProductSaleRegions" psr
        LEFT JOIN "ProductSales" ps ON psr."RegionID" = ps."RegionID"
        WHERE ps."SaleDate" >= (NOW() - INTERVAL '6 months')::DATE
        GROUP BY psr."RegionID", psr."RegionName"
    )
    SELECT *
    FROM half_year_sales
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
        DELETE FROM "Coupons" t
        USING coupons_to_delete d
        WHERE t."TicketID" = d."TicketID";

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

    UPDATE "Shopping" o
    SET "Status" = 'Refunded'
    FROM refund_requests r
    WHERE o."OrderID" = r."OrderID";

    INSERT INTO "Coupons" ("TicketID", "CustomerID", "OrderID", "IssueDescription", "CreatedDate", "Status")
    SELECT
        v_max_id + ROW_NUMBER() OVER (ORDER BY "OrderID"),
        "CustomerID",
        "OrderID",
        'Refund processed for $' || CAST("TotalAmount" AS VARCHAR(20)),
        NOW(),
        'Closed'
    FROM refund_requests;

    GET DIAGNOSTICS v_refund_count = ROW_COUNT;
    RAISE NOTICE 'Processed % refunds.', v_refund_count;

    DROP TABLE IF EXISTS refund_requests;
END;
$$;

CREATE OR REPLACE FUNCTION usp_shopping_level_amount(p_percent INT, p_amount NUMERIC)
RETURNS TABLE ("OrderID" INT, "AmountLevel" TEXT) LANGUAGE sql AS $$
    SELECT
        "OrderID",
        '|' || CASE
            WHEN p_percent > 100 THEN
                CASE
                    WHEN "TotalAmount" > p_amount THEN 'more than'
                    ELSE 'less than'
                END
        END || '|' AS "AmountLevel"
    FROM "Shopping";
$$;

CREATE OR REPLACE FUNCTION ufn_calculate_customer_lifetime_value(p_customer_id INT)
RETURNS DECIMAL(10,2) LANGUAGE plpgsql AS $$
DECLARE
    v_total_spent DECIMAL(10,2);
    v_first_order_date DATE;
    v_days_since_first_order INT;
    v_lifetime_value DECIMAL(10,2);
BEGIN
    SELECT
        SUM("TotalAmount"),
        MIN("OrderDate"::DATE)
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

CREATE OR REPLACE FUNCTION ufn_leading_zeros(p_value INT)
RETURNS VARCHAR(8) LANGUAGE plpgsql AS $$
DECLARE
    v_return_value VARCHAR(8);
BEGIN
    v_return_value := CAST(p_value AS VARCHAR(8));
    v_return_value := REPEAT('0', 8 - LENGTH(v_return_value)) || v_return_value;
    RETURN v_return_value;
END;
$$;
