/*
Warehouse Integrated BI Platform

File: 03_fact_tables.sql

Description:
Creates fact tables for the Data Warehouse star schema.

Tables:
- FactSales

Notes:
- Indexes are declared inside CREATE TABLE (KEY ...) for re-runnability.
  MySQL does not support CREATE INDEX IF NOT EXISTS, so separate statements
  fail with error 1061 (Duplicate key name) on the second execution.
  
- Explicit indexes are defined for all foreign key columns. While InnoDB can
  create indexes automatically for FKs, declaring them explicitly ensures
  consistent naming, control over index order, and clarity for developers.
  
- Composite indexes are included for common analytical query patterns:
  time-based aggregations by city or product (covering IdTime + dimension).
  
- IdStoreOrigin has no FK constraint (there is no DimStore table; store-to-city
  mapping is handled in the ETL via business rules), so an explicit index is
  provided for queries filtering or grouping by store.

- This file is re-runnable: CREATE TABLE IF NOT EXISTS leaves an existing
  table and its indexes untouched.
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- Fact Sales Table
CREATE TABLE IF NOT EXISTS FactSales (
    IdSale INT PRIMARY KEY,

    -- Foreign Keys
    IdTime INT NOT NULL,
    IdCustomer INT NOT NULL,
    IdProduct INT NOT NULL,
    IdCity INT NOT NULL,

    -- Transaction Information
    IdStoreOrigin INT NOT NULL,
    Quantity INT NOT NULL,

    -- Financial Metrics
    UnitPrice DECIMAL(14,2),
    TotalSale DECIMAL(16,2),
    UnitCost DECIMAL(14,2),
    UnitMargin DECIMAL(14,2),
    TotalMargin DECIMAL(16,2),

    -- Explicit indexes for foreign key columns
    KEY idx_sales_time (IdTime),
    KEY idx_sales_customer (IdCustomer),
    KEY idx_sales_product (IdProduct),
    KEY idx_sales_city (IdCity),
    
    -- Index for IdStoreOrigin (no FK, no auto-index)
    KEY idx_sales_store (IdStoreOrigin),
    
    -- Composite indexes for common analytical queries
    KEY idx_sales_time_city (IdTime, IdCity),
    KEY idx_sales_time_product (IdTime, IdProduct),

    -- Foreign key constraints
    CONSTRAINT fk_sales_time
        FOREIGN KEY (IdTime)
        REFERENCES DimTime(IdTime),

    CONSTRAINT fk_sales_customer
        FOREIGN KEY (IdCustomer)
        REFERENCES DimCustomer(IdCustomer),

    CONSTRAINT fk_sales_product
        FOREIGN KEY (IdProduct)
        REFERENCES DimProduct(IdProduct),

    CONSTRAINT fk_sales_city
        FOREIGN KEY (IdCity)
        REFERENCES DimCity(IdCity)
)
ENGINE=InnoDB;
