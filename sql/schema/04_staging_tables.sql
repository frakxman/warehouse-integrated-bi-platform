/*
Warehouse Integrated BI Platform

File: 04_staging_tables.sql

Description:
Creates staging tables used during the ETL extraction phase.

The staging layer temporarily stores raw data extracted from source files
before validation, transformation and loading into the Data Warehouse.

Tables:
- StgTime
- StgClient
- StgCity
- StgProduct
- StgSale
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- 1. Time staging table
CREATE TABLE IF NOT EXISTS StgTime (
    IdTime VARCHAR(30),
    FullDate VARCHAR(30),
    DayNumber VARCHAR(30),
    MonthNumber VARCHAR(30),
    QuarterNumber VARCHAR(30),
    YearNumber VARCHAR(30),
    DayOfWeek VARCHAR(50),
    IsWeekend VARCHAR(30)
)
ENGINE=InnoDB;


-- 2. Client staging table
CREATE TABLE IF NOT EXISTS StgClient (
    IdClient VARCHAR(30),
    Name VARCHAR(200),
    Email VARCHAR(200),
    Phone VARCHAR(50),
    Segment VARCHAR(100),
    City VARCHAR(150),
    Gender VARCHAR(30),
    Age VARCHAR(30)
)
ENGINE=InnoDB;


-- 3. City staging table
CREATE TABLE IF NOT EXISTS StgCity (
    IdCity VARCHAR(30),
    City VARCHAR(150),
    Department VARCHAR(150),
    Region VARCHAR(100)
)
ENGINE=InnoDB;


-- 4. Product staging table
CREATE TABLE IF NOT EXISTS StgProduct (
    IdProduct VARCHAR(30),
    ProductName VARCHAR(200),
    Brand VARCHAR(100),
    Model VARCHAR(100),
    Category VARCHAR(100),
    Subcategory VARCHAR(100),
    Price VARCHAR(50)
)
ENGINE=InnoDB;


-- 5. Sales staging table
CREATE TABLE IF NOT EXISTS StgSale (
    IdSale VARCHAR(30),
    IdTime VARCHAR(30),
    IdClient VARCHAR(30),
    IdProduct VARCHAR(30),
    IdStore VARCHAR(30),
    Quantity VARCHAR(30),
    UnitPrice VARCHAR(50),
    TotalSale VARCHAR(50),
    UnitCost VARCHAR(50),
    UnitMargin VARCHAR(50),
    TotalMargin VARCHAR(50)
)
ENGINE=InnoDB;