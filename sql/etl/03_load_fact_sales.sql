/*
Warehouse Integrated BI Platform

File: 03_load_fact_sales.sql

Description:
Loads the FactSales table from staging data with transformations
and foreign key lookups.

Dependencies:
- DimTime, DimCustomer, DimProduct must be loaded (02_load_dimensions.sql)
- DimCity will be loaded first in this script
- StgSale, StgCity must contain data (01_load_staging.sql)

Notes:
- Uses INSERT ... ON DUPLICATE KEY UPDATE (upsert) for idempotency
- Derives IdCity from IdStoreOrigin using business rules
- SCD Type 1: updates overwrite existing records
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- =====================================================
-- Load DimCity from StgCity
-- =====================================================

INSERT INTO DimCity (
    IdCity,
    City,
    Department,
    Region
)
SELECT
    CAST(IdCity AS UNSIGNED) AS IdCity,
    TRIM(City) AS City,
    TRIM(Department) AS Department,
    TRIM(Region) AS Region
FROM StgCity
ON DUPLICATE KEY UPDATE
    City       = VALUES(City),
    Department = VALUES(Department),
    Region     = VALUES(Region);


-- =====================================================
-- Load FactSales from StgSale
-- =====================================================

INSERT INTO FactSales (
    IdSale,
    IdTime,
    IdCustomer,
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
    CAST(s.IdSale AS UNSIGNED) AS IdSale,
    
    -- Foreign key lookups
    COALESCE(t.IdTime, 0) AS IdTime,
    COALESCE(c.IdCustomer, 0) AS IdCustomer,
    COALESCE(p.IdProduct, 0) AS IdProduct,
    
    -- Derive IdCity from IdStore (business rule: IdStore = IdCity)
    CAST(s.IdStore AS UNSIGNED) AS IdCity,
    
    CAST(s.IdStore AS UNSIGNED) AS IdStoreOrigin,
    CAST(s.Quantity AS UNSIGNED) AS Quantity,
    
    -- Financial metrics
    CAST(s.UnitPrice AS DECIMAL(14,2)) AS UnitPrice,
    CAST(s.TotalSale AS DECIMAL(16,2)) AS TotalSale,
    CAST(s.UnitCost AS DECIMAL(14,2)) AS UnitCost,
    CAST(s.UnitMargin AS DECIMAL(14,2)) AS UnitMargin,
    CAST(s.TotalMargin AS DECIMAL(16,2)) AS TotalMargin

FROM StgSale s

-- Join to dimensions to validate foreign keys exist
LEFT JOIN DimTime t
    ON CAST(s.IdTime AS UNSIGNED) = t.IdTime

LEFT JOIN DimCustomer c
    ON CAST(s.IdClient AS UNSIGNED) = c.IdCustomer

LEFT JOIN DimProduct p
    ON CAST(s.IdProduct AS UNSIGNED) = p.IdProduct

ON DUPLICATE KEY UPDATE
    IdTime        = VALUES(IdTime),
    IdCustomer    = VALUES(IdCustomer),
    IdProduct     = VALUES(IdProduct),
    IdCity        = VALUES(IdCity),
    IdStoreOrigin = VALUES(IdStoreOrigin),
    Quantity      = VALUES(Quantity),
    UnitPrice     = VALUES(UnitPrice),
    TotalSale     = VALUES(TotalSale),
    UnitCost      = VALUES(UnitCost),
    UnitMargin    = VALUES(UnitMargin),
    TotalMargin   = VALUES(TotalMargin);
