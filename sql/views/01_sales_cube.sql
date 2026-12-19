/*
Warehouse Integrated BI Platform

File: 01_sales_cube.sql

Description:
Creates analytical views used for business reporting.

This view integrates sales transactions with time, product and
geographic dimensions to provide aggregated business metrics.

Business analysis dimensions:
- Month
- Product Subcategory
- Region
- Department
- City

Metrics:
- Quantity Sold
- Total Sales
- Total Cost
- Total Margin
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


CREATE OR REPLACE VIEW vw_sales_cube AS

SELECT

    t.MonthNumber AS Month,

    p.Subcategory,

    c.Region,

    c.Department,

    c.City,

    SUM(f.Quantity) AS QuantitySold,

    SUM(f.TotalSale) AS TotalSales,

    SUM(f.Quantity * f.UnitCost) AS TotalCost,

    SUM(f.TotalMargin) AS TotalMargin

FROM FactSales f

JOIN DimTime t
    ON f.IdTime = t.IdTime

JOIN DimProduct p
    ON f.IdProduct = p.IdProduct

JOIN DimCity c
    ON f.IdCity = c.IdCity

GROUP BY

    t.MonthNumber,

    p.Subcategory,

    c.Region,

    c.Department,

    c.City;