/*
Warehouse Integrated BI Platform

File: run_pipeline.sql

Description:
Defines the execution order for building and loading the Data Warehouse.

Execution flow:
1. Create database schema
2. Create staging tables
3. Load raw data into staging
4. Transform and load dimensions
5. Load fact tables
6. Create analytical views

Each SQL process is separated into independent files
to improve maintainability and deployment.
*/


-- ============================================================
-- Schema creation
-- ============================================================

SOURCE schema/01_create_database.sql;
SOURCE schema/02_dimensions.sql;
SOURCE schema/03_fact_tables.sql;
SOURCE schema/04_staging_tables.sql;


-- ============================================================
-- ETL execution
-- ============================================================

SOURCE etl/01_load_staging.sql;
SOURCE etl/02_load_dimensions.sql;
SOURCE etl/03_load_fact_sales.sql;


-- ============================================================
-- Analytical layer
-- ============================================================

SOURCE views/01_sales_cube.sql;