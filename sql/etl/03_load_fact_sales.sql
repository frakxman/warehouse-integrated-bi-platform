/*
Warehouse Integrated BI Platform

File: 03_load_fact_sales.sql

Description:
Transforms and loads geographic data and sales transactions from staging
tables into the Data Warehouse.

This process loads:
- DimCity
- FactSales

The geographic relationship follows the original business rule:
Store identifier from source data is mapped to the city dimension.

Features:
- Data cleaning.
- Type conversion.
- Idempotent loading using UPSERT logic.
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- ============================================================
-- Load City Dimension
-- ============================================================

INSERT INTO DimCity (
    IdCity,
    City,
    Department,
    Region
)
SELECT
    CAST(NULLIF(TRIM(IdCity), '') AS UNSIGNED),
    NULLIF(TRIM(City), ''),
    NULLIF(TRIM(Department), ''),
    NULLIF(TRIM(REPLACE(Region, '\r', '')), '')

FROM StgCity

ON DUPLICATE KEY UPDATE
    City = VALUES(City),
    Department = VALUES(Department),
    Region = VALUES(Region);



-- ============================================================
-- Load Sales Fact Table
-- ============================================================

INSERT INTO FactSales (
    IdSale,
    IdTime,
    IdClient,
    IdProduct,
    IdCity,
    IdStoreOrigin,
    Quantity,
    UnitPrice,
    TotalSale,
    UnitCost,
    UnitMargin,
    TotalMargin
)

SELECT
    CAST(NULLIF(TRIM(IdSale), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(IdTime), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(IdClient), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(IdProduct), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(IdStore), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(IdStore), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(Quantity), '') AS UNSIGNED),

    CAST(NULLIF(TRIM(UnitPrice), '') AS DECIMAL(14,2)),

    CAST(NULLIF(TRIM(TotalSale), '') AS DECIMAL(16,2)),

    CAST(NULLIF(TRIM(UnitCost), '') AS DECIMAL(14,2)),

    CAST(NULLIF(TRIM(UnitMargin), '') AS DECIMAL(14,2)),

    CAST(NULLIF(TRIM(TotalMargin), '') AS DECIMAL(16,2))

FROM StgSale


ON DUPLICATE KEY UPDATE

    IdTime = VALUES(IdTime),
    IdClient = VALUES(IdClient),
    IdProduct = VALUES(IdProduct),
    IdCity = VALUES(IdCity),
    IdStoreOrigin = VALUES(IdStoreOrigin),

    Quantity = VALUES(Quantity),
    UnitPrice = VALUES(UnitPrice),
    TotalSale = VALUES(TotalSale),
    UnitCost = VALUES(UnitCost),
    UnitMargin = VALUES(UnitMargin),
    TotalMargin = VALUES(TotalMargin);