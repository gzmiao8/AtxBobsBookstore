/*============================================================================
  File:     adven.sql (PostgreSQL version)

  Summary:  Creates additional tables and objects for the workshop.
            Converted from T-SQL to PostgreSQL syntax.
============================================================================*/

-- Step 28: DROP statements converted to PostgreSQL equivalents

DROP FUNCTION IF EXISTS uspupdateauthorlogin(int, varchar, varchar, varchar, timestamp, boolean);
DROP FUNCTION IF EXISTS uspupdateauthorpersonalinfo(int, varchar, varchar, char, char);
DROP FUNCTION IF EXISTS uspgetbillofmaterials(int, timestamp);
DROP FUNCTION IF EXISTS uspgetauthormanagers(int);
DROP FUNCTION IF EXISTS uspgetmanagerauthors(int);
DROP FUNCTION IF EXISTS uspgetwhereuseproductid(int, timestamp);
DROP FUNCTION IF EXISTS usplogError(OUT int);
DROP FUNCTION IF EXISTS uspprinterror();
DROP FUNCTION IF EXISTS uspdeleteauthor(int);
DROP FUNCTION IF EXISTS uspgetproductdata();
DROP FUNCTION IF EXISTS ufngetaccountingenddate();
DROP FUNCTION IF EXISTS ufngetaccountingstartdate();
DROP FUNCTION IF EXISTS ufngetdocumentstatustext(smallint);
DROP FUNCTION IF EXISTS ufngetpurchaseorderstatustext(smallint);
DROP FUNCTION IF EXISTS ufngetsalesorderstatustext(smallint);
DROP FUNCTION IF EXISTS ufnleadingzeros(int);
DROP FUNCTION IF EXISTS ufncalculatecustomerlifetimevalue(int);
DROP FUNCTION IF EXISTS uspdeletecoupons(int);
DROP FUNCTION IF EXISTS uspprocessrefunds();
DROP FUNCTION IF EXISTS uspshoppinglevelamount(int, numeric);
DROP FUNCTION IF EXISTS uspgettopregion(int);

-- Step 34: Drop event trigger (replaces T-SQL DDL trigger)
DROP EVENT TRIGGER IF EXISTS ddldatabasetriggerlog;
DROP FUNCTION IF EXISTS ddldatabasetriggerlog_fn();

-- Drop constraints
ALTER TABLE IF EXISTS "Book" DROP CONSTRAINT IF EXISTS "FK_Book_ReferenceData_BookTypeId";
ALTER TABLE IF EXISTS "Book" DROP CONSTRAINT IF EXISTS "FK_Book_ReferenceData_ConditionId";
ALTER TABLE IF EXISTS "Book" DROP CONSTRAINT IF EXISTS "FK_Book_ReferenceData_GenreId";
ALTER TABLE IF EXISTS "Book" DROP CONSTRAINT IF EXISTS "FK_Book_ReferenceData_PublisherId";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_DaysToManufacture";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_ListPrice";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_ReorderPoint";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_SafetyStockLevel";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_SellEndDate";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_StandardCost";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "CK_Product_Weight";
ALTER TABLE IF EXISTS "Product" DROP CONSTRAINT IF EXISTS "PK_Product_ProductID";
ALTER TABLE IF EXISTS "BillOfMaterials" DROP CONSTRAINT IF EXISTS "PK_BillOfMaterials_BillOfMaterialsID";

-- Step 28: DROP TABLE statements
DROP TABLE IF EXISTS "Author";
DROP TABLE IF EXISTS "Person";
DROP TABLE IF EXISTS "BillOfMaterials";
DROP TABLE IF EXISTS "Product";
DROP TABLE IF EXISTS "DatabaseLog";
DROP TABLE IF EXISTS "ErrorLog";

-- Step 28: DROP DOMAIN statements (replaces DROP TYPE)
DROP DOMAIN IF EXISTS "AccountNumber";
DROP DOMAIN IF EXISTS "Flag";
DROP DOMAIN IF EXISTS "Name";
DROP DOMAIN IF EXISTS "NameStyle";
DROP DOMAIN IF EXISTS "OrderNumber";
DROP DOMAIN IF EXISTS "Phone";

DROP TABLE IF EXISTS "Members";
DROP TABLE IF EXISTS "Shopping";
DROP TABLE IF EXISTS "Coupons";
DROP TABLE IF EXISTS "ProductSaleRegions";
DROP TABLE IF EXISTS "ProductSales";
DROP VIEW IF EXISTS "VwTopMembers";
DROP VIEW IF EXISTS "VwOpenCoupons";
DROP VIEW IF EXISTS "VwCustomerShopping";
DROP VIEW IF EXISTS "VwRegionalSales";

-- Step 28: CREATE DOMAIN statements (replaces CREATE TYPE ... FROM)
CREATE DOMAIN "AccountNumber" AS varchar(30);
CREATE DOMAIN "Flag" AS boolean NOT NULL;
CREATE DOMAIN "Name" AS varchar(100);
CREATE DOMAIN "NameStyle" AS boolean NOT NULL;
CREATE DOMAIN "OrderNumber" AS varchar(50);
CREATE DOMAIN "Phone" AS varchar(50);

-- Step 31: CREATE TABLE DDL - T-SQL types converted to PostgreSQL
-- IDENTITY(1,1) -> GENERATED ALWAYS AS IDENTITY
-- nvarchar/nchar -> varchar/char
-- datetime/datetime2 -> timestamp
-- bit -> boolean
-- money -> numeric(19,4)
-- uniqueidentifier -> uuid
-- COLLATE SQL_Latin1_General_CP1_CI_AS -> removed (use database default)
-- CLUSTERED/NONCLUSTERED -> removed
-- ON [PRIMARY] -> removed
-- WITH (PAD_INDEX=OFF, ...) -> removed

CREATE TABLE "Author"(
    "BusinessEntityID" int GENERATED ALWAYS AS IDENTITY NOT NULL,
    "NationalIDNumber" varchar(15) NOT NULL,
    "LoginID" varchar(256) NOT NULL,
    "OrganizationNode" varchar(50) NULL,
    "JobTitle" varchar(50) NOT NULL,
    "BirthDate" date NOT NULL,
    "MaritalStatus" char(1) NOT NULL,
    "Gender" char(1) NOT NULL,
    "HireDate" date NOT NULL,
    "VacationHours" smallint NOT NULL DEFAULT 0,
    "CurrentFlag" "Flag" NOT NULL DEFAULT true,
    "ModifiedDate" timestamp NOT NULL DEFAULT NOW()
);

CREATE TABLE "Person"(
    "BusinessEntityID" int NOT NULL,
    "PersonType" char(2) NOT NULL,
    "NameStyle" "NameStyle" NOT NULL DEFAULT false,
    "Title" varchar(8) NULL,
    "FirstName" "Name" NOT NULL,
    "MiddleName" "Name" NULL,
    "LastName" "Name" NOT NULL,
    "Suffix" varchar(10) NULL,
    "EmailPromotion" int NOT NULL DEFAULT 0,
    "AdditionalContactInfo" text NULL,
    "Demographics" text NULL,
    "rowguid" uuid NOT NULL DEFAULT gen_random_uuid(),
    "ModifiedDate" timestamp NOT NULL DEFAULT NOW()
);

CREATE TABLE "BillOfMaterials"(
    "BillOfMaterialsID" int GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ProductAssemblyID" int NULL,
    "ComponentID" int NOT NULL,
    "StartDate" timestamp NOT NULL DEFAULT NOW(),
    "EndDate" timestamp NULL,
    "UnitMeasureCode" char(3) NOT NULL,
    "BOMLevel" smallint NOT NULL,
    "PerAssemblyQty" decimal(8,2) NOT NULL DEFAULT 1.00,
    "ModifiedDate" timestamp NOT NULL DEFAULT NOW()
);

CREATE TABLE "Product"(
    "ProductID" int GENERATED ALWAYS AS IDENTITY NOT NULL,
    "Name" "Name" NOT NULL,
    "ProductNumber" varchar(25) NOT NULL,
    "MakeFlag" "Flag" NOT NULL DEFAULT true,
    "FinishedGoodsFlag" "Flag" NOT NULL DEFAULT true,
    "Color" varchar(15) NULL,
    "SafetyStockLevel" smallint NOT NULL,
    "ReorderPoint" smallint NOT NULL,
    "StandardCost" numeric(19,4) NOT NULL,
    "ListPrice" numeric(19,4) NOT NULL,
    "Size" varchar(5) NULL,
    "SizeUnitMeasureCode" char(3) NULL,
    "WeightUnitMeasureCode" char(3) NULL,
    "Weight" decimal(8,2) NULL,
    "DaysToManufacture" int NOT NULL,
    "ProductLine" char(2) NULL,
    "Class" char(2) NULL,
    "Style" char(2) NULL,
    "ProductSubcategoryID" int NULL,
    "ProductModelID" int NULL,
    "SellStartDate" timestamp NOT NULL,
    "SellEndDate" timestamp NULL,
    "DiscontinuedDate" timestamp NULL,
    "rowguid" uuid NOT NULL DEFAULT gen_random_uuid(),
    "ModifiedDate" timestamp NOT NULL DEFAULT NOW()
);

CREATE TABLE "ErrorLog"(
    "ErrorLogID" int GENERATED ALWAYS AS IDENTITY NOT NULL,
    "ErrorTime" timestamp NOT NULL DEFAULT NOW(),
    "UserName" varchar(128) NOT NULL,
    "ErrorNumber" int NOT NULL,
    "ErrorSeverity" int NULL,
    "ErrorState" int NULL,
    "ErrorProcedure" varchar(126) NULL,
    "ErrorLine" int NULL,
    "ErrorMessage" varchar(4000) NOT NULL
);

CREATE TABLE "DatabaseLog"(
    "DatabaseLogID" int GENERATED ALWAYS AS IDENTITY NOT NULL,
    "PostTime" timestamp NOT NULL,
    "DatabaseUser" varchar(128) NOT NULL,
    "Event" varchar(128) NOT NULL,
    "Schema" varchar(128) NULL,
    "Object" varchar(128) NULL,
    "TSQL" text NOT NULL,
    "XmlEvent" text NOT NULL
);

-- Step 35: CHECK constraints - dateadd/getdate converted to interval arithmetic
ALTER TABLE "Author"
ADD CONSTRAINT "CK_Author_BirthDate" CHECK ("BirthDate" >= '1930-01-01' AND "BirthDate" <= (NOW() - INTERVAL '18 years')::date);

ALTER TABLE "Author"
ADD CONSTRAINT "CK_Author_HireDate" CHECK ("HireDate" >= '1996-07-01' AND "HireDate" <= (NOW() + INTERVAL '1 day')::date);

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

-- Step 36: Index DDL - NONCLUSTERED -> regular indexes, removed WITH options and ON [PRIMARY]
CREATE UNIQUE INDEX "AK_Author_LoginID" ON "Author" ("LoginID");
CREATE UNIQUE INDEX "AK_Author_NationalIDNumber" ON "Author" ("NationalIDNumber");
CREATE UNIQUE INDEX "AK_Person_rowguid" ON "Person" ("rowguid");
CREATE INDEX "IX_Person_LastName_FirstName_MiddleName" ON "Person" ("LastName", "FirstName", "MiddleName");
CREATE INDEX "IX_Author_OrganizationNode" ON "Author" ("OrganizationNode");
CREATE UNIQUE INDEX "AK_BillOfMaterials_ProductAssemblyID_ComponentID_StartDate" ON "BillOfMaterials" ("ProductAssemblyID", "ComponentID", "StartDate");
CREATE INDEX "IX_BillOfMaterials_UnitMeasureCode" ON "BillOfMaterials" ("UnitMeasureCode");
CREATE UNIQUE INDEX "AK_Product_Name" ON "Product" ("Name");
CREATE UNIQUE INDEX "AK_Product_ProductNumber" ON "Product" ("ProductNumber");
CREATE UNIQUE INDEX "AK_Product_rowguid" ON "Product" ("rowguid");

-- Step 34: Event trigger (replaces T-SQL DDL trigger ON DATABASE)
CREATE OR REPLACE FUNCTION ddldatabasetriggerlog_fn()
RETURNS event_trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_eventtype text;
BEGIN
    v_eventtype := TG_TAG;

    INSERT INTO "DatabaseLog" (
        "PostTime",
        "DatabaseUser",
        "Event",
        "Schema",
        "Object",
        "TSQL",
        "XmlEvent"
    )
    VALUES (
        NOW(),
        CAST(CURRENT_USER AS text),
        v_eventtype,
        NULL,
        NULL,
        v_eventtype,
        v_eventtype
    );
END;
$$;

CREATE EVENT TRIGGER ddldatabasetriggerlog
    ON ddl_command_end
    EXECUTE FUNCTION ddldatabasetriggerlog_fn();

-- Step 29: Stored procedures converted to PL/pgSQL functions

-- uspGetBillOfMaterials - RECURSIVE CTE, ISNULL->COALESCE, OPTION MAXRECURSION removed
CREATE OR REPLACE FUNCTION uspgetbillofmaterials(p_startproductid int, p_checkdate timestamp)
RETURNS TABLE(
    "ProductAssemblyID" int,
    "ComponentID" int,
    "ComponentDesc" varchar,
    "TotalQuantity" decimal,
    "StandardCost" numeric,
    "ListPrice" numeric,
    "BOMLevel" smallint,
    "RecursionLevel" int
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE "BOM_cte"("ProductAssemblyID", "ComponentID", "ComponentDesc", "PerAssemblyQty", "StandardCost", "ListPrice", "BOMLevel", "RecursionLevel")
    AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name"::varchar, b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0
        FROM "BillOfMaterials" b
            INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE b."ProductAssemblyID" = p_startproductid
            AND p_checkdate >= b."StartDate"
            AND p_checkdate <= COALESCE(b."EndDate", p_checkdate)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name"::varchar, b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM "BOM_cte" cte
            INNER JOIN "BillOfMaterials" b ON b."ProductAssemblyID" = cte."ComponentID"
            INNER JOIN "Product" p ON b."ComponentID" = p."ProductID"
        WHERE p_checkdate >= b."StartDate"
            AND p_checkdate <= COALESCE(b."EndDate", p_checkdate)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc", SUM(b."PerAssemblyQty") AS "TotalQuantity",
        b."StandardCost", b."ListPrice", b."BOMLevel", b."RecursionLevel"
    FROM "BOM_cte" b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel", b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

-- uspGetAuthorManagers - RECURSIVE CTE, LEFT/LEN->LEFT/LENGTH, OPTION MAXRECURSION removed
CREATE OR REPLACE FUNCTION uspgetauthormanagers(p_businessentityid int)
RETURNS TABLE(
    "RecursionLevel" int,
    "BusinessEntityID" int,
    "FirstName" varchar,
    "LastName" varchar,
    "OrganizationNode" varchar,
    "ManagerFirstName" varchar,
    "ManagerLastName" varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE "EMP_cte"("BusinessEntityID", "OrganizationNode", "FirstName", "LastName", "JobTitle", "RecursionLevel")
    AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", 0
        FROM "Author" e
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_businessentityid
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", e."JobTitle", cte."RecursionLevel" + 1
        FROM "Author" e
            INNER JOIN "EMP_cte" cte
            ON LEFT(e."OrganizationNode", LENGTH(e."OrganizationNode") - 1) = cte."OrganizationNode"
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."BusinessEntityID", cte."FirstName", cte."LastName",
        cte."OrganizationNode",
        p."FirstName" AS "ManagerFirstName",
        p."LastName" AS "ManagerLastName"
    FROM "EMP_cte" cte
        INNER JOIN "Author" e
        ON LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1) = e."OrganizationNode"
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

-- uspGetManagerAuthors - RECURSIVE CTE, LEFT/LEN->LEFT/LENGTH
CREATE OR REPLACE FUNCTION uspgetmanagerauthors(p_businessentityid int)
RETURNS TABLE(
    "RecursionLevel" int,
    "OrganizationNode" varchar,
    "ManagerFirstName" varchar,
    "ManagerLastName" varchar,
    "BusinessEntityID" int,
    "FirstName" varchar,
    "LastName" varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE "EMP_cte"("BusinessEntityID", "OrganizationNode", "FirstName", "LastName", "RecursionLevel")
    AS (
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", 0
        FROM "Author" e
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
        WHERE e."BusinessEntityID" = p_businessentityid
        UNION ALL
        SELECT e."BusinessEntityID", e."OrganizationNode", p."FirstName", p."LastName", cte."RecursionLevel" + 1
        FROM "Author" e
            INNER JOIN "EMP_cte" cte
            ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
            INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    )
    SELECT cte."RecursionLevel", cte."OrganizationNode",
        p."FirstName" AS "ManagerFirstName",
        p."LastName" AS "ManagerLastName",
        cte."BusinessEntityID", cte."FirstName", cte."LastName"
    FROM "EMP_cte" cte
        INNER JOIN "Author" e
        ON e."OrganizationNode" = LEFT(cte."OrganizationNode", LENGTH(cte."OrganizationNode") - 1)
        INNER JOIN "Person" p ON p."BusinessEntityID" = e."BusinessEntityID"
    ORDER BY cte."RecursionLevel", cte."OrganizationNode";
END;
$$;

-- uspGetWhereUsedProductID - RECURSIVE CTE, ISNULL->COALESCE
CREATE OR REPLACE FUNCTION uspgetwhereuseproductid(p_startproductid int, p_checkdate timestamp)
RETURNS TABLE(
    "ProductAssemblyID" int,
    "ComponentID" int,
    "ComponentDesc" varchar,
    "TotalQuantity" decimal,
    "StandardCost" numeric,
    "ListPrice" numeric,
    "BOMLevel" smallint,
    "RecursionLevel" int
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE "BOM_cte"("ProductAssemblyID", "ComponentID", "ComponentDesc", "PerAssemblyQty", "StandardCost", "ListPrice", "BOMLevel", "RecursionLevel")
    AS (
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name"::varchar, b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", 0
        FROM "BillOfMaterials" b
            INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE b."ComponentID" = p_startproductid
            AND p_checkdate >= b."StartDate"
            AND p_checkdate <= COALESCE(b."EndDate", p_checkdate)
        UNION ALL
        SELECT b."ProductAssemblyID", b."ComponentID", p."Name"::varchar, b."PerAssemblyQty", p."StandardCost", p."ListPrice", b."BOMLevel", cte."RecursionLevel" + 1
        FROM "BOM_cte" cte
            INNER JOIN "BillOfMaterials" b ON cte."ProductAssemblyID" = b."ComponentID"
            INNER JOIN "Product" p ON b."ProductAssemblyID" = p."ProductID"
        WHERE p_checkdate >= b."StartDate"
            AND p_checkdate <= COALESCE(b."EndDate", p_checkdate)
    )
    SELECT b."ProductAssemblyID", b."ComponentID", b."ComponentDesc", SUM(b."PerAssemblyQty") AS "TotalQuantity",
        b."StandardCost", b."ListPrice", b."BOMLevel", b."RecursionLevel"
    FROM "BOM_cte" b
    GROUP BY b."ComponentID", b."ComponentDesc", b."ProductAssemblyID", b."BOMLevel", b."RecursionLevel", b."StandardCost", b."ListPrice"
    ORDER BY b."BOMLevel", b."ProductAssemblyID", b."ComponentID";
END;
$$;

-- Step 30: uspPrintError - ERROR_* functions converted to PL/pgSQL equivalents
CREATE OR REPLACE FUNCTION uspprinterror()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE NOTICE 'Error SQLSTATE: %, Message: %', SQLSTATE, SQLERRM;
END;
$$;

-- Step 30: uspLogError - ERROR_NUMBER/SEVERITY/STATE/PROCEDURE/LINE/MESSAGE/SUSER_SNAME/SCOPE_IDENTITY converted
CREATE OR REPLACE FUNCTION usplogError(OUT p_errorlogid int)
RETURNS int
LANGUAGE plpgsql
AS $$
BEGIN
    p_errorlogid := 0;

    INSERT INTO "ErrorLog" (
        "UserName",
        "ErrorNumber",
        "ErrorSeverity",
        "ErrorState",
        "ErrorProcedure",
        "ErrorLine",
        "ErrorMessage"
    )
    VALUES (
        SESSION_USER,
        0,
        NULL,
        NULL,
        NULL,
        NULL,
        SQLERRM
    );

    p_errorlogid := lastval();
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'An error occurred in function uspLogError: %', SQLERRM;
END;
$$;

-- Step 29: uspUpdateAuthorLogin - EXECUTE AS CALLER removed, BEGIN TRY/CATCH->EXCEPTION WHEN OTHERS
CREATE OR REPLACE FUNCTION uspupdateauthorlogin(
    p_businessentityid int,
    p_organizationnode varchar(4000),
    p_loginid varchar(256),
    p_jobtitle varchar(50),
    p_hiredate timestamp,
    p_currentflag boolean
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE "Author"
    SET "OrganizationNode" = p_organizationnode,
        "LoginID" = p_loginid,
        "JobTitle" = p_jobtitle,
        "HireDate" = p_hiredate,
        "CurrentFlag" = p_currentflag
    WHERE "BusinessEntityID" = p_businessentityid;
EXCEPTION WHEN OTHERS THEN
    PERFORM usplogError();
    RAISE;
END;
$$;

-- uspUpdateAuthorPersonalInfo - already converted in original file, re-creating cleanly
CREATE OR REPLACE FUNCTION uspupdateauthorpersonalinfo(
    p_businessentityid int,
    p_nationalidnumber varchar(15),
    p_birthdate timestamp,
    p_maritalstatus char(1),
    p_gender char(1)
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE "Author"
    SET "NationalIDNumber" = p_nationalidnumber,
        "BirthDate" = p_birthdate,
        "MaritalStatus" = p_maritalstatus,
        "Gender" = p_gender
    WHERE "BusinessEntityID" = p_businessentityid;
EXCEPTION WHEN OTHERS THEN
    PERFORM usplogError();
    RAISE;
END;
$$;

-- uspDeleteAuthor - already converted, re-creating cleanly
CREATE OR REPLACE FUNCTION uspdeleteauthor(p_businessentityid int)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_rowcount int;
BEGIN
    DELETE FROM "Author"
    WHERE "BusinessEntityID" = p_businessentityid;

    GET DIAGNOSTICS v_rowcount = ROW_COUNT;

    IF v_rowcount = 0 THEN
        RAISE EXCEPTION 'No author found with the provided BusinessEntityID.';
    END IF;
EXCEPTION WHEN OTHERS THEN
    PERFORM usplogError();
    RAISE;
END;
$$;

-- uspGetProductData - cursor-based procedure converted to RETURNS TABLE
CREATE OR REPLACE FUNCTION uspgetproductdata()
RETURNS TABLE(
    "ProductID" int,
    "Name" varchar,
    "ProductNumber" varchar,
    "SafetyStockLevel" smallint
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT p."ProductID", p."Name"::varchar, p."ProductNumber", p."SafetyStockLevel"
    FROM "Product" p;
END;
$$;

-- Step 30: Scalar UDFs converted to PL/pgSQL

CREATE OR REPLACE FUNCTION ufngetaccountingenddate()
RETURNS timestamp
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN TIMESTAMP '2004-07-01' - INTERVAL '2 milliseconds';
END;
$$;

CREATE OR REPLACE FUNCTION ufngetaccountingstartdate()
RETURNS timestamp
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN TIMESTAMP '2003-07-01';
END;
$$;

CREATE OR REPLACE FUNCTION ufngetdocumentstatustext(p_status smallint)
RETURNS varchar(16)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret varchar(16);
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

CREATE OR REPLACE FUNCTION ufngetpurchaseorderstatustext(p_status smallint)
RETURNS varchar(15)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret varchar(15);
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

CREATE OR REPLACE FUNCTION ufngetsalesorderstatustext(p_status smallint)
RETURNS varchar(15)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ret varchar(15);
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

-- ufnLeadingZeros - REPLICATE/DATALENGTH converted to LPAD/OCTET_LENGTH
CREATE OR REPLACE FUNCTION ufnleadingzeros(p_value int)
RETURNS varchar(8)
LANGUAGE plpgsql
AS $$
DECLARE
    v_returnvalue varchar(8);
BEGIN
    v_returnvalue := CAST(p_value AS varchar(8));
    v_returnvalue := LPAD(v_returnvalue, 8, '0');
    RETURN v_returnvalue;
END;
$$;

-- Step 31: Additional tables
CREATE TABLE "Members"(
    "CustomerID" int PRIMARY KEY,
    "FirstName" varchar(50),
    "LastName" varchar(50),
    "Email" varchar(100),
    "Phone" varchar(20),
    "RegistrationDate" date,
    "TotalOrderSum" decimal(10,2)
);

CREATE TABLE "Shopping"(
    "OrderID" int PRIMARY KEY,
    "CustomerID" int,
    "OrderDate" timestamp,
    "TotalAmount" decimal(10,2),
    "Status" varchar(20)
);

CREATE TABLE "Coupons"(
    "TicketID" int PRIMARY KEY,
    "CustomerID" int,
    "OrderID" int,
    "IssueDescription" text,
    "CreatedDate" timestamp,
    "ResolvedDate" timestamp,
    "Status" varchar(20),
    "OSUser" varchar(10)
);

CREATE TABLE "ProductSaleRegions"(
    "RegionID" int NOT NULL,
    "RegionName" varchar(50) NOT NULL
);

CREATE TABLE "ProductSales"(
    "SaleID" numeric NOT NULL,
    "ProductID" int NOT NULL,
    "SaleDate" date NOT NULL,
    "Quantity" numeric(10,0) NOT NULL,
    "UnitPrice" numeric(9,2) NOT NULL,
    "TotalAmount" numeric(11,2) NOT NULL,
    "CustomerID" int NOT NULL,
    "SalePrice" numeric(9,2),
    "RegionID" numeric(10,0)
);

-- Step 32: Views converted to PostgreSQL syntax

-- VwTopMembers - TOP 50 PERCENT converted using NTILE
CREATE VIEW "VwTopMembers" AS
SELECT "CustomerID", "FirstName", "LastName", "TotalSpent"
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

-- VwOpenCoupons - DATEDIFF/GETDATE converted
CREATE VIEW "VwOpenCoupons" AS
SELECT
    t."TicketID",
    c."FirstName",
    c."LastName",
    t."IssueDescription",
    t."CreatedDate",
    (CURRENT_DATE - t."CreatedDate"::date) AS "DaysOpen"
FROM "Coupons" t
JOIN "Members" c ON t."CustomerID" = c."CustomerID"
WHERE t."Status" = 'Open' AND t."OSUser" = CURRENT_USER;

-- VwCustomerShopping - string concat and FORMATMESSAGE converted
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
        CAST(o."OrderID" AS text),
        CAST(o."TotalAmount" AS text)
    ) AS "GreetingMessage"
FROM "Shopping" o
JOIN "Members" c ON c."CustomerID" = o."CustomerID";

-- VwRegionalSales - CHOOSE converted to CASE
CREATE VIEW "VwRegionalSales" ("RegionName", "RegionSalesSum") AS
SELECT
    CASE "RegionID"::int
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
GROUP BY CASE "RegionID"::int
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

-- Step 33: Remaining stored procedures

-- uspGetTopRegion - DATEADD->interval, TOP PERCENT->ROW_NUMBER
CREATE OR REPLACE FUNCTION uspgettopregion(p_percent int)
RETURNS TABLE(
    "RegionID" int,
    "RegionName" varchar,
    "NumberOfSales" bigint,
    "TotalSalesAmount" numeric,
    "NumberOfMembers" bigint
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH "HalfYearSales" AS (
        SELECT
            psr."RegionID",
            psr."RegionName",
            COUNT(ps."SaleID") AS "NumberOfSales",
            SUM(ps."TotalAmount") AS "TotalSalesAmount",
            COUNT(DISTINCT ps."CustomerID") AS "NumberOfMembers"
        FROM "ProductSaleRegions" psr
        LEFT JOIN "ProductSales" ps ON psr."RegionID" = ps."RegionID"::int
        WHERE ps."SaleDate" >= NOW() - INTERVAL '6 months'
        GROUP BY psr."RegionID", psr."RegionName"
    ),
    "Ranked" AS (
        SELECT *,
            ROW_NUMBER() OVER (ORDER BY "NumberOfSales" DESC) AS rn,
            COUNT(*) OVER () AS total_count
        FROM "HalfYearSales"
    )
    SELECT r."RegionID", r."RegionName", r."NumberOfSales", r."TotalSalesAmount", r."NumberOfMembers"
    FROM "Ranked" r
    WHERE r.rn <= CEIL(r.total_count * p_percent::numeric / 100)
    ORDER BY r."NumberOfSales" DESC, r."TotalSalesAmount" DESC;
END;
$$;

-- uspDeleteOldCoupons - temp table, DATEADD->interval, @@ROWCOUNT->GET DIAGNOSTICS, PRINT->RAISE NOTICE
CREATE OR REPLACE FUNCTION uspdeletecoupons(p_daysold int)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_deletedcount int := 0;
    v_couponscount int;
BEGIN
    CREATE TEMP TABLE couponstodelete AS
    SELECT "TicketID", "CreatedDate"
    FROM "Coupons"
    WHERE TRIM("Status") = 'Closed' AND "ResolvedDate" <= NOW() - (p_daysold * INTERVAL '1 day');

    SELECT COUNT(*) INTO v_couponscount FROM couponstodelete;

    IF v_couponscount > 0 THEN
        DELETE FROM "Coupons" t
        USING couponstodelete d
        WHERE t."TicketID" = d."TicketID";

        GET DIAGNOSTICS v_deletedcount = ROW_COUNT;
        RAISE NOTICE 'Deleted % coupons.', v_deletedcount;
    ELSE
        RAISE NOTICE 'No coupons found matching the criteria.';
    END IF;

    DROP TABLE IF EXISTS couponstodelete;
END;
$$;

-- uspProcessRefunds - temp table, GETDATE->NOW(), @@ROWCOUNT->GET DIAGNOSTICS, PRINT->RAISE NOTICE
CREATE OR REPLACE FUNCTION uspprocessrefunds()
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_refundcount int := 0;
    v_maxid int;
BEGIN
    SELECT MAX("TicketID") INTO v_maxid FROM "Coupons";

    CREATE TEMP TABLE refundrequests AS
    SELECT "OrderID", "CustomerID", "TotalAmount"
    FROM "Shopping"
    WHERE TRIM("Status") = 'Refund Requested';

    UPDATE "Shopping" o
    SET "Status" = 'Refunded'
    FROM refundrequests r
    WHERE o."OrderID" = r."OrderID";

    INSERT INTO "Coupons" ("TicketID", "CustomerID", "OrderID", "IssueDescription", "CreatedDate", "Status")
    SELECT
        v_maxid + ROW_NUMBER() OVER (ORDER BY "OrderID"),
        "CustomerID",
        "OrderID",
        'Refund processed for $' || CAST("TotalAmount" AS text),
        NOW(),
        'Closed'
    FROM refundrequests;

    GET DIAGNOSTICS v_refundcount = ROW_COUNT;

    RAISE NOTICE 'Processed % refunds.', v_refundcount;

    DROP TABLE IF EXISTS refundrequests;
END;
$$;

-- uspShoppingLevelAmount - CASE expression is compatible with PostgreSQL
CREATE OR REPLACE FUNCTION uspshoppinglevelamount(p_percent int, p_amount numeric)
RETURNS TABLE("OrderID" int, "AmountLevel" text)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        s."OrderID",
        '|' || CASE
            WHEN p_percent > 100 THEN
                CASE
                    WHEN s."TotalAmount" > p_amount THEN 'more than'
                    ELSE 'less than'
                END
        END || '|' AS "AmountLevel"
    FROM "Shopping" s;
END;
$$;

-- ufnCalculateCustomerLifetimeValue - DATEDIFF/GETDATE converted
CREATE OR REPLACE FUNCTION ufncalculatecustomerlifetimevalue(p_customerid int)
RETURNS NUMERIC(10, 2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_totalspent NUMERIC(10, 2);
    v_firstorderdate DATE;
    v_dayssincefirstorder INT;
    v_lifetimevalue NUMERIC(10, 2);
BEGIN
    SELECT
        SUM("TotalAmount"),
        MIN("OrderDate"::date)
    INTO v_totalspent, v_firstorderdate
    FROM "Shopping"
    WHERE "CustomerID" = p_customerid AND TRIM("Status") != 'Refund Requested';

    v_dayssincefirstorder := (CURRENT_DATE - v_firstorderdate);

    IF v_dayssincefirstorder = 0 OR v_dayssincefirstorder IS NULL THEN
        v_lifetimevalue := v_totalspent;
    ELSE
        v_lifetimevalue := (v_totalspent / v_dayssincefirstorder) * 365.25;
    END IF;

    RETURN v_lifetimevalue;
END;
$$;

-- ============================================================================
-- DATA INSERTS
-- ============================================================================

INSERT INTO "Author" (
    "NationalIDNumber", "LoginID", "OrganizationNode",
    "JobTitle", "BirthDate", "MaritalStatus", "Gender",
    "HireDate", "VacationHours", "CurrentFlag",
    "ModifiedDate"
) VALUES
    ('295847284', 'adventure-works\ken0', NULL, 'Chief Executive Officer', '1969-01-29', 'S', 'M', '2009-01-14', 99, true, '2014-06-30'),
    ('245797967', 'adventure-works\terri0', '58', 'Vice President of Engineering', '1971-08-01', 'S', 'F', '2008-01-31', 1, true, '2014-06-30'),
    ('509647174', 'adventure-works\roberto0', '5AC0', 'Engineering Manager', '1974-11-12', 'M', 'M', '2007-11-11', 2, true, '2014-06-30'),
    ('112457891', 'adventure-works\rob0', '5AD6', 'Senior Tool Designer', '1974-12-23', 'S', 'M', '2007-12-05', 48, true, '2014-06-30'),
    ('695256908', 'adventure-works\gail0', '5ADA', 'Design Engineer', '1952-09-27', 'M', 'F', '2008-01-06', 5, true, '2014-06-30'),
    ('998320692', 'adventure-works\jossef0', '5ADE', 'Design Engineer', '1959-03-11', 'M', 'M', '2008-01-24', 6, true, '2014-06-30'),
    ('134969118', 'adventure-works\dylan0', '5AE1', 'Research and Development Manager', '1987-02-24', 'M', 'M', '2009-02-08', 61, true, '2014-06-30'),
    ('811994146', 'adventure-works\diane1', '5AE158', 'Research and Development Engineer', '1986-06-05', 'S', 'F', '2008-12-29', 62, true, '2014-06-30'),
    ('658797903', 'adventure-works\gigi0', '5AE168', 'Research and Development Engineer', '1979-01-21', 'M', 'F', '2009-01-16', 63, true, '2014-06-30'),
    ('879342154', 'adventure-works\michael6', '5AE178', 'Research and Development Manager', '1984-11-30', 'M', 'M', '2009-05-03', 16, true, '2014-06-30');

-- Members data
INSERT INTO "Members" (
    "CustomerID", "FirstName", "LastName", "Email", "Phone", "RegistrationDate"
) VALUES
(1, 'Alice', 'Cooper', 'alice.cooper@example.com', '1112223333', '2022-06-01'),
(2, 'Bob', 'Marley', 'bob.marley@example.com', '4445556666', '2022-06-02'),
(3, 'Charlie', 'Brown', 'charlie.brown@example.com', '7778889999', '2022-06-03'),
(4, 'David', 'Bowie', 'david.bowie@example.com', '1234567890', '2022-06-04'),
(5, 'Eve', 'Jackson', 'eve.jackson@example.com', '9876543210', '2022-06-05'),
(6, 'Frank', 'Sinatra', 'frank.sinatra@example.com', '5555555555', '2022-06-06'),
(7, 'Grace', 'Kelly', 'grace.kelly@example.com', '1112223333', '2022-06-07'),
(8, 'Harry', 'Potter', 'harry.potter@example.com', '4445556666', '2022-06-08'),
(9, 'Ivy', 'Smith', 'ivy.smith@example.com', '7778889999', '2022-06-09'),
(10, 'Jack', 'Nicholson', 'jack.nicholson@example.com', '1234567890', '2022-06-10'),
(11, 'Kate', 'Winslet', 'kate.winslet@example.com', '9876543210', '2022-06-11'),
(12, 'Leo', 'DiCaprio', 'leo.dicaprio@example.com', '5555555555', '2022-06-12'),
(13, 'Meryl', 'Streep', 'meryl.streep@example.com', '1112223333', '2022-06-13'),
(14, 'Natalie', 'Portman', 'natalie.portman@example.com', '4445556666', '2022-06-14'),
(15, 'Oprah', 'Winfrey', 'oprah.winfrey@example.com', '7778889999', '2022-06-15'),
(16, 'Paul', 'Newman', 'paul.newman@example.com', '1234567890', '2022-06-16'),
(17, 'Queen', 'Elizabeth', 'queen.elizabeth@example.com', '9876543210', '2022-06-17'),
(18, 'Robert', 'DeNiro', 'robert.deniro@example.com', '5555555555', '2022-06-18'),
(19, 'Scarlett', 'Johansson', 'scarlett.johansson@example.com', '1112223333', '2022-06-19'),
(20, 'Tom', 'Hanks', 'tom.hanks@example.com', '4445556666', '2022-06-20');

-- Shopping data
INSERT INTO "Shopping" (
    "OrderID", "CustomerID", "OrderDate", "TotalAmount", "Status"
) VALUES
    (1, 1, '2022-01-10', 100.00, 'Delivered'),
    (2, 2, '2022-02-20', 75.50, 'Shipped'),
    (3, 3, '2022-03-25', 200.75, 'Processing'),
    (4, 4, '2022-04-15', 50.25, 'Pending'),
    (5, 5, '2022-05-30', 125.00, 'Cancelled'),
    (6, 6, '2022-06-05', 80.00, 'Delivered'),
    (7, 7, '2022-06-10', 90.00, 'Refund Requested'),
    (8, 8, '2022-07-01', 120.50, 'Delivered'),
    (9, 9, '2022-07-15', 65.75, 'Shipped'),
    (10, 10, '2022-08-10', 180.25, 'Processing'),
    (11, 11, '2022-08-20', 95.00, 'Pending'),
    (12, 12, '2022-09-05', 110.50, 'Cancelled'),
    (13, 13, '2022-09-15', 75.25, 'Delivered'),
    (14, 14, '2022-10-01', 85.00, 'Shipped'),
    (15, 15, '2022-10-10', 95.75, 'Processing'),
    (16, 16, '2022-11-01', 60.50, 'Pending'),
    (17, 17, '2022-11-15', 125.25, 'Cancelled'),
    (18, 18, '2022-12-01', 90.00, 'Delivered'),
    (19, 19, '2022-12-10', 105.50, 'Shipped'),
    (20, 1, '2022-12-20', 80.75, 'Processing'),
    (21, 2, '2023-01-05', 65.25, 'Pending'),
    (22, 3, '2023-01-15', 110.00, 'Cancelled'),
    (23, 4, '2023-02-01', 95.50, 'Refund Requested'),
    (24, 5, '2023-02-10', 85.75, 'Shipped'),
    (25, 6, '2023-03-01', 120.25, 'Processing'),
    (26, 7, '2023-03-15', 75.00, 'Pending'),
    (27, 8, '2023-04-01', 105.50, 'Cancelled'),
    (28, 9, '2023-04-10', 90.25, 'Delivered'),
    (29, 10, '2023-05-01', 80.00, 'Shipped'),
    (30, 11, '2023-05-15', 95.75, 'Processing'),
    (31, 12, '2023-06-01', 65.50, 'Pending'),
    (32, 13, '2023-06-10', 110.25, 'Cancelled'),
    (33, 14, '2023-07-01', 85.00, 'Delivered'),
    (34, 15, '2023-07-15', 75.50, 'Shipped'),
    (35, 16, '2023-08-01', 100.75, 'Processing'),
    (36, 17, '2023-08-10', 60.25, 'Pending'),
    (37, 18, '2023-09-01', 125.00, 'Cancelled'),
    (38, 19, '2023-09-15', 90.50, 'Refund Requested'),
    (39, 1, '2023-10-01', 105.75, 'Shipped'),
    (40, 2, '2023-10-10', 80.25, 'Processing'),
    (41, 3, '2023-11-01', 95.00, 'Pending'),
    (42, 4, '2023-11-15', 110.50, 'Cancelled'),
    (43, 5, '2023-12-01', 85.25, 'Delivered'),
    (44, 6, '2023-12-10', 75.00, 'Shipped'),
    (45, 7, '2024-01-01', 100.75, 'Processing'),
    (46, 8, '2024-01-15', 65.50, 'Pending'),
    (47, 9, '2024-02-01', 120.25, 'Cancelled'),
    (48, 10, '2024-02-10', 90.00, 'Delivered'),
    (49, 11, '2024-03-01', 105.50, 'Shipped'),
    (50, 12, '2024-03-15', 80.75, 'Processing'),
    (51, 13, '2024-04-01', 95.25, 'Pending'),
    (52, 14, '2024-04-10', 110.00, 'Cancelled'),
    (53, 15, '2024-05-01', 85.50, 'Delivered'),
    (54, 16, '2024-05-15', 75.75, 'Shipped'),
    (55, 17, '2024-06-01', 100.25, 'Processing'),
    (56, 18, '2024-06-10', 60.00, 'Pending'),
    (57, 19, '2024-07-01', 125.50, 'Cancelled'),
    (58, 1, '2024-07-15', 90.25, 'Delivered'),
    (59, 2, '2024-08-01', 105.00, 'Shipped'),
    (60, 3, '2024-08-10', 80.75, 'Processing'),
    (61, 4, '2024-09-01', 95.50, 'Pending'),
    (62, 5, '2024-09-15', 110.25, 'Cancelled'),
    (63, 6, '2024-10-01', 85.00, 'Delivered'),
    (64, 7, '2024-10-10', 75.50, 'Shipped'),
    (65, 8, '2024-11-01', 100.75, 'Processing'),
    (66, 9, '2024-11-15', 65.25, 'Pending'),
    (67, 10, '2024-12-01', 120.00, 'Cancelled'),
    (68, 11, '2024-12-10', 90.50, 'Delivered'),
    (69, 12, '2025-01-01', 105.75, 'Shipped'),
    (70, 13, '2025-01-15', 80.25, 'Processing'),
    (71, 14, '2025-02-01', 95.00, 'Pending'),
    (72, 15, '2025-02-10', 110.50, 'Cancelled'),
    (73, 16, '2025-03-01', 85.25, 'Delivered'),
    (74, 17, '2025-03-15', 75.00, 'Shipped'),
    (75, 18, '2025-04-01', 100.75, 'Processing'),
    (76, 19, '2025-04-10', 65.50, 'Pending'),
    (77, 1, '2025-05-01', 120.25, 'Cancelled'),
    (78, 2, '2025-05-15', 90.00, 'Delivered'),
    (79, 3, '2025-06-01', 105.50, 'Shipped'),
    (80, 4, '2025-06-10', 80.75, 'Processing'),
    (81, 5, '2025-07-01', 95.25, 'Pending'),
    (82, 6, '2025-07-15', 110.00, 'Cancelled'),
    (83, 7, '2025-08-01', 85.50, 'Delivered'),
    (84, 8, '2025-08-10', 75.75, 'Shipped'),
    (85, 9, '2025-09-01', 100.25, 'Processing'),
    (86, 10, '2025-09-15', 60.00, 'Pending'),
    (87, 11, '2025-10-01', 125.50, 'Cancelled'),
    (88, 12, '2025-10-10', 90.25, 'Delivered'),
    (89, 13, '2025-11-01', 105.00, 'Shipped'),
    (90, 14, '2025-11-15', 80.75, 'Processing'),
    (91, 15, '2025-12-01', 95.50, 'Pending'),
    (92, 16, '2025-12-10', 110.25, 'Cancelled'),
    (93, 17, '2026-01-01', 85.00, 'Delivered'),
    (94, 18, '2026-01-15', 75.50, 'Shipped'),
    (95, 19, '2026-02-01', 100.75, 'Processing');

-- Coupons data
INSERT INTO "Coupons" (
    "TicketID", "CustomerID", "OrderID", "IssueDescription", "CreatedDate", "ResolvedDate", "Status", "OSUser"
) VALUES
(1, 1, 1, 'Item was damaged during shipping', '2022-01-15', '2022-01-20', 'Closed', CURRENT_USER),
(2, 2, 2, 'Order not received yet', '2022-02-25', NULL, 'Open', CURRENT_USER),
(3, 3, 3, 'Wrong item shipped', '2022-03-28', '2022-04-01', 'Closed', CURRENT_USER),
(4, 4, 4, 'Order placed by mistake', '2022-04-16', NULL, 'Open', CURRENT_USER),
(5, 5, 5, 'Change of mind', '2022-05-31', '2022-06-02', 'Closed', CURRENT_USER),
(6, 6, 6, 'Missing parts', '2022-06-10', NULL, 'Open', CURRENT_USER),
(7, 7, 7, 'Defective product', '2022-07-05', '2022-07-12', 'Closed', CURRENT_USER),
(8, 8, 8, 'Late delivery', '2022-08-22', NULL, 'Open', CURRENT_USER),
(9, 9, 9, 'Incorrect order', '2022-09-03', '2022-09-08', 'Closed', CURRENT_USER),
(10, 10, 10, 'Damaged packaging', '2022-10-18', NULL, 'Open', CURRENT_USER);

-- ProductSaleRegions data
INSERT INTO "ProductSaleRegions" (
    "RegionID", "RegionName"
) VALUES
    (1, 'North America'),
    (2, 'Europe'),
    (3, 'Asia'),
    (4, 'South America'),
    (5, 'Africa'),
    (6, 'Australia'),
    (7, 'Middle East'),
    (8, 'Central America'),
    (9, 'Eastern Europe'),
    (10, 'Western Europe');

-- ProductSales data
INSERT INTO "ProductSales" (
    "SaleID", "ProductID", "SaleDate", "Quantity", "UnitPrice", "TotalAmount", "CustomerID", "SalePrice", "RegionID"
) VALUES
    (334, 229, '2004-07-24', 3, 399.99, 3142.85, 385, 416.03, 8),
    (335, 219, '2023-08-24', 1, 1299.73, 1267.45, 336, 1425.85, 5),
    (336, 247, '2024-09-01', 3, 339.99, 336.62, 362, 361.74, 8),
    (337, 257, '2024-06-20', 2, 84.95, 733.41, 233, 83.68, 4),
    (338, 218, '2024-09-26', 9, 1388.89, 8497.62, 748, 1459.98, 1),
    (339, 220, '2023-05-15', 4, 899.99, 3599.96, 400, 912.00, 2),
    (340, 221, '2024-02-28', 2, 1199.99, 2399.98, 401, 1224.00, 3),
    (341, 222, '2022-11-30', 6, 499.99, 2999.94, 402, 528.00, 4),
    (342, 223, '2023-09-01', 3, 699.99, 2099.97, 403, 720.00, 5),
    (343, 224, '2024-04-15', 5, 399.99, 1999.95, 404, 416.00, 6),
    (344, 225, '2022-12-25', 8, 249.99, 1999.92, 405, 264.00, 7),
    (345, 226, '2023-07-10', 7, 349.99, 2449.93, 406, 368.00, 8),
    (346, 227, '2024-03-20', 4, 599.99, 2399.96, 407, 624.00, 9),
    (347, 228, '2022-10-05', 9, 199.99, 1799.91, 408, 216.00, 10),
    (348, 229, '2023-06-18', 6, 399.99, 2399.94, 409, 416.00, 1);
