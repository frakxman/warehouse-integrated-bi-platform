/*
Warehouse Integrated BI Platform

File: 03_fact_tables.sql

Description:
Creates fact tables for the Data Warehouse star schema.

Tables:
- FactSales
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

    -- Relationships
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


-- Indexes for analytical queries

CREATE INDEX idx_sales_time
    ON FactSales(IdTime);

CREATE INDEX idx_sales_customer
    ON FactSales(IdCustomer);

CREATE INDEX idx_sales_product
    ON FactSales(IdProduct);

CREATE INDEX idx_sales_city
    ON FactSales(IdCity);

CREATE INDEX idx_sales_store
    ON FactSales(IdStoreOrigin);