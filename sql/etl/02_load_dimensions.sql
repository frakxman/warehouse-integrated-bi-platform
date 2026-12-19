/*
Warehouse Integrated BI Platform

File: 02_load_dimensions.sql

Description:
Transforms and loads staging data into Data Warehouse dimension tables.

This process performs:
- Data cleaning.
- Data type conversion.
- Data normalization.
- Duplicate handling through upsert operations.

Target tables:
- DimTime
- DimClient
- DimProduct
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- ============================================================
-- Load Time Dimension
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
    CAST(IdTime AS UNSIGNED),
    STR_TO_DATE(TRIM(FullDate), '%e/%c/%Y'),
    CAST(NULLIF(TRIM(DayNumber), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(MonthNumber), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(QuarterNumber), '') AS UNSIGNED),
    CAST(NULLIF(TRIM(YearNumber), '') AS UNSIGNED),
    NULLIF(TRIM(DayOfWeek), ''),
    NULLIF(TRIM(IsWeekend), '')
FROM StgTime

ON DUPLICATE KEY UPDATE
    FullDate = VALUES(FullDate),
    DayNumber = VALUES(DayNumber),
    MonthNumber = VALUES(MonthNumber),
    QuarterNumber = VALUES(QuarterNumber),
    YearNumber = VALUES(YearNumber),
    DayOfWeek = VALUES(DayOfWeek),
    IsWeekend = VALUES(IsWeekend);



-- ============================================================
-- Load Client Dimension
-- ============================================================

INSERT INTO DimClient (
    IdClient,
    Name,
    Email,
    Phone,
    Segment,
    City,
    Gender,
    Age
)
SELECT
    CAST(NULLIF(TRIM(IdClient), '') AS UNSIGNED),

    NULLIF(
        REGEXP_REPLACE(TRIM(Name), '[[:space:]]+', ' '),
        ''
    ),

    NULLIF(LOWER(TRIM(Email)), ''),
    NULLIF(TRIM(Phone), ''),
    NULLIF(TRIM(Segment), ''),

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
    END,

    NULLIF(TRIM(Gender), ''),

    CASE
        WHEN TRIM(Age) REGEXP '^[0-9]+$'
             AND CAST(TRIM(Age) AS UNSIGNED) <= 120
        THEN CAST(TRIM(Age) AS UNSIGNED)
        ELSE NULL
    END

FROM StgClient

ON DUPLICATE KEY UPDATE
    Name = VALUES(Name),
    Email = VALUES(Email),
    Phone = VALUES(Phone),
    Segment = VALUES(Segment),
    City = VALUES(City),
    Gender = VALUES(Gender),
    Age = VALUES(Age);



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
    CAST(IdProduct AS UNSIGNED),
    NULLIF(TRIM(ProductName), ''),
    NULLIF(TRIM(Brand), ''),
    NULLIF(TRIM(Model), ''),
    NULLIF(TRIM(Category), ''),
    NULLIF(TRIM(Subcategory), ''),
    CAST(NULLIF(TRIM(Price), '') AS DECIMAL(12,2))

FROM StgProduct

ON DUPLICATE KEY UPDATE
    ProductName = VALUES(ProductName),
    Brand = VALUES(Brand),
    Model = VALUES(Model),
    Category = VALUES(Category),
    Subcategory = VALUES(Subcategory),
    Price = VALUES(Price);