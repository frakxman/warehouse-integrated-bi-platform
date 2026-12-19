/*
Warehouse Integrated BI Platform

File: 01_load_staging.sql

Description:
Loads raw CSV files into staging tables during the extraction phase
of the ETL process.

The staging layer stores raw source data before validation,
transformation and loading into the Data Warehouse.

Source files:
- Time
- Clients
- Cities
- Products
- Sales
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- Clean staging tables before loading new data
TRUNCATE TABLE StgTime;
TRUNCATE TABLE StgClient;
TRUNCATE TABLE StgCity;
TRUNCATE TABLE StgProduct;
TRUNCATE TABLE StgSale;


-- ============================================================
-- Time data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/time.csv'
INTO TABLE StgTime
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdTime,
    FullDate,
    DayNumber,
    MonthNumber,
    QuarterNumber,
    YearNumber,
    DayOfWeek,
    IsWeekend
);


-- ============================================================
-- Client data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/clients.csv'
INTO TABLE StgClient
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdClient,
    Name,
    Email,
    Phone,
    Segment,
    City,
    Gender,
    Age
);


-- ============================================================
-- City data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/cities.csv'
INTO TABLE StgCity
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdCity,
    City,
    Department,
    Region
);


-- ============================================================
-- Product data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/products.csv'
INTO TABLE StgProduct
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdProduct,
    ProductName,
    Brand,
    Model,
    Category,
    Subcategory,
    Price
);


-- ============================================================
-- Sales data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/sales.csv'
INTO TABLE StgSale
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdSale,
    IdTime,
    IdClient,
    IdProduct,
    IdStore,
    Quantity,
    UnitPrice,
    TotalSale,
    UnitCost,
    UnitMargin,
    TotalMargin
);