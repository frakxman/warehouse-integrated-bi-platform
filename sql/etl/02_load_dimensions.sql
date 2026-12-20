/*
Warehouse Integrated BI Platform

File: 02_load_dimensions.sql

Description:
Transforms and loads staging data into Data Warehouse dimension tables.

This process performs:
- Data cleaning.
- Data type conversion.
- Data normalization.
- Duplicate handling through upsert operations (re-runnable).

Target tables:
- DimTime
- DimCustomer   (source: StgClient)
- DimProduct

Notes:
- DimCity is loaded in 03_load_fact_sales.sql, together with FactSales.
- Upserts read from a derived table (alias "src") instead of using
  VALUES(), which is deprecated since MySQL 8.0.20.
- A row with an invalid primary key or an unparseable date makes the
  statement fail (STRICT mode) instead of being silently skipped.
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- ============================================================
-- Load Time Dimension
-- Source date format: d/m/yyyy (e.g. 1/1/2025)
-- IsWeekend arrives as 0/1 and is stored as text (see DimTime DDL).
-- ============================================================

INSERT INTO DimTime (
    IdTime,
    FullDate,
    DayNumber,
    MonthNumber,
    QuarterNumber,
    YearNumber,
    DayOfWeek,
    IsWeekend
)
SELECT
    src.IdTime,
    src.FullDate,
    src.DayNumber,
    src.MonthNumber,
    src.QuarterNumber,
    src.YearNumber,
    src.DayOfWeek,
    src.IsWeekend
FROM (
    SELECT
        CAST(NULLIF(TRIM(IdTime), '') AS UNSIGNED)        AS IdTime,
        STR_TO_DATE(TRIM(FullDate), '%e/%c/%Y')           AS FullDate,
        CAST(NULLIF(TRIM(DayNumber), '') AS UNSIGNED)     AS DayNumber,
        CAST(NULLIF(TRIM(MonthNumber), '') AS UNSIGNED)   AS MonthNumber,
        CAST(NULLIF(TRIM(QuarterNumber), '') AS UNSIGNED) AS QuarterNumber,
        CAST(NULLIF(TRIM(YearNumber), '') AS UNSIGNED)    AS YearNumber,
        NULLIF(TRIM(DayOfWeek), '')                       AS DayOfWeek,
        NULLIF(TRIM(IsWeekend), '')                       AS IsWeekend
    FROM StgTime
) AS src
ON DUPLICATE KEY UPDATE
    FullDate      = src.FullDate,
    DayNumber     = src.DayNumber,
    MonthNumber   = src.MonthNumber,
    QuarterNumber = src.QuarterNumber,
    YearNumber    = src.YearNumber,
    DayOfWeek     = src.DayOfWeek,
    IsWeekend     = src.IsWeekend;



-- ============================================================
-- Load Customer Dimension
-- Source: StgClient (IdClient) -> Target: DimCustomer (IdCustomer)
-- ============================================================

INSERT INTO DimCustomer (
    IdCustomer,
    Name,
    Email,
    Phone,
    Segment,
    City,
    Gender,
    Age
)
SELECT
    src.IdCustomer,
    src.Name,
    src.Email,
    src.Phone,
    src.Segment,
    src.City,
    src.Gender,
    src.Age
FROM (
    SELECT
        CAST(NULLIF(TRIM(IdClient), '') AS UNSIGNED) AS IdCustomer,

        NULLIF(
            REGEXP_REPLACE(TRIM(Name), '[[:space:]]+', ' '),
            ''
        ) AS Name,

        NULLIF(LOWER(TRIM(Email)), '') AS Email,
        NULLIF(TRIM(Phone), '')        AS Phone,
        NULLIF(TRIM(Segment), '')      AS Segment,

        CASE
            WHEN UPPER(TRIM(City)) IN ('BOGOTA', 'BOGOTÁ')
                THEN 'Bogotá'

            WHEN UPPER(TRIM(City)) IN ('MEDELLIN', 'MEDELLÍN')
                THEN 'Medellín'

            WHEN UPPER(TRIM(City)) = 'CALI'
                THEN 'Cali'

            WHEN UPPER(TRIM(City)) = 'BUCARAMANGA'
                THEN 'Bucaramanga'

            WHEN UPPER(TRIM(City)) = 'CARTAGENA'
                THEN 'Cartagena'

            WHEN UPPER(TRIM(City)) IN ('CUCUTA', 'CÚCUTA')
                THEN 'Cúcuta'

            WHEN UPPER(TRIM(City)) IN ('IBAGUE', 'IBAGUÉ')
                THEN 'Ibagué'

            WHEN UPPER(TRIM(City)) = 'MANIZALES'
                THEN 'Manizales'

            WHEN UPPER(TRIM(City)) = 'PEREIRA'
                THEN 'Pereira'

            WHEN UPPER(TRIM(City)) = 'BARRANQUILLA'
                THEN 'Barranquilla'

            ELSE NULLIF(TRIM(City), '')
        END AS City,

        NULLIF(TRIM(Gender), '') AS Gender,

        CASE
            WHEN TRIM(Age) REGEXP '^[0-9]+$'
                 AND CAST(TRIM(Age) AS UNSIGNED) <= 120
            THEN CAST(TRIM(Age) AS UNSIGNED)
            ELSE NULL
        END AS Age

    FROM StgClient
) AS src
ON DUPLICATE KEY UPDATE
    Name    = src.Name,
    Email   = src.Email,
    Phone   = src.Phone,
    Segment = src.Segment,
    City    = src.City,
    Gender  = src.Gender,
    Age     = src.Age;



-- ============================================================
-- Load Product Dimension
-- ============================================================

INSERT INTO DimProduct (
    IdProduct,
    ProductName,
    Brand,
    Model,
    Category,
    Subcategory,
    Price
)
SELECT
    src.IdProduct,
    src.ProductName,
    src.Brand,
    src.Model,
    src.Category,
    src.Subcategory,
    src.Price
FROM (
    SELECT
        CAST(NULLIF(TRIM(IdProduct), '') AS UNSIGNED)   AS IdProduct,
        NULLIF(TRIM(ProductName), '')                   AS ProductName,
        NULLIF(TRIM(Brand), '')                         AS Brand,
        NULLIF(TRIM(Model), '')                         AS Model,
        NULLIF(TRIM(Category), '')                      AS Category,
        NULLIF(TRIM(Subcategory), '')                   AS Subcategory,
        CAST(NULLIF(TRIM(Price), '') AS DECIMAL(12,2))  AS Price
    FROM StgProduct
) AS src
ON DUPLICATE KEY UPDATE
    ProductName = src.ProductName,
    Brand       = src.Brand,
    Model       = src.Model,
    Category    = src.Category,
    Subcategory = src.Subcategory,
    Price       = src.Price;