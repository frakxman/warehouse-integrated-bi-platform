/*
Warehouse Integrated BI Platform

File: 02_dimensions.sql

Description:
Creates the dimension tables for the Data Warehouse star schema.

Tables:
- DimTime
- DimCustomer
- DimProduct
- DimCity
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- ============================================================
-- 1. Time Dimension
-- ============================================================

CREATE TABLE IF NOT EXISTS DimTime (

    IdTime INT PRIMARY KEY,

    FullDate DATE NOT NULL,

    DayNumber TINYINT,

    MonthNumber TINYINT,

    QuarterNumber TINYINT,

    YearNumber SMALLINT,

    DayOfWeek VARCHAR(20),

    IsWeekend VARCHAR(10)

)
ENGINE=InnoDB;



-- ============================================================
-- 2. Customer Dimension
-- ============================================================

CREATE TABLE IF NOT EXISTS DimCustomer (

    IdCustomer INT PRIMARY KEY,

    Name VARCHAR(150),

    Email VARCHAR(150),

    Phone VARCHAR(30),

    Segment VARCHAR(50),

    City VARCHAR(100),

    Gender VARCHAR(20),

    Age SMALLINT

)
ENGINE=InnoDB;



-- ============================================================
-- 3. Product Dimension
-- ============================================================

CREATE TABLE IF NOT EXISTS DimProduct (

    IdProduct INT PRIMARY KEY,

    ProductName VARCHAR(150),

    Brand VARCHAR(100),

    Model VARCHAR(100),

    Category VARCHAR(100),

    Subcategory VARCHAR(100),

    Price DECIMAL(12,2)

)
ENGINE=InnoDB;



-- ============================================================
-- 4. City Dimension
-- ============================================================

CREATE TABLE IF NOT EXISTS DimCity (

    IdCity INT PRIMARY KEY,

    City VARCHAR(100) NOT NULL,

    Department VARCHAR(100),

    Region VARCHAR(100)

)
ENGINE=InnoDB;