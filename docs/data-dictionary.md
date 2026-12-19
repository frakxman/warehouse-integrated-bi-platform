# Data Dictionary

## Overview

This document describes the datasets, tables and business entities used in the Warehouse Integrated BI Platform.

---

# Data Sources

The platform integrates commercial information related to sales, products, customers, locations and inventory.

---

# Fact Table

## FactSales

Contains transactional sales data.

| Field | Description |
|--------|-------------|
| SaleID | Unique sales transaction identifier |
| Date | Sales transaction date |
| ProductID | Product identifier |
| CustomerID | Customer identifier |
| CityID | City identifier |
| Quantity | Units sold |
| UnitPrice | Product selling price |
| Revenue | Total sales amount |

---

# Dimension Tables

## DimProduct

Contains product master data.

| Field | Description |
|--------|-------------|
| ProductID | Product identifier |
| ProductName | Product name |
| Brand | Product brand |
| Category | Product category |

---

## DimCustomer

Contains customer information.

| Field | Description |
|--------|-------------|
| CustomerID | Customer identifier |
| CustomerName | Customer name |

---

## DimCity

Contains geographical information.

| Field | Description |
|--------|-------------|
| CityID | City identifier |
| City | City name |
| Region | Geographic region |

---

## DimTime

Contains calendar information.

| Field | Description |
|--------|-------------|
| Date | Calendar date |
| Day | Day of month |
| Month | Month |
| Quarter | Quarter |
| Year | Year |

---

# Inventory Dataset

Contains inventory information used for stock analysis.

| Field | Description |
|--------|-------------|
| ProductID | Product identifier |
| ClosingStock | Current inventory units |
| InventoryValue | Monetary value of inventory |
| DaysInventory | Estimated inventory coverage |
| InventoryShare | Percentage of total inventory investment |
| ABCCategory | Inventory classification (A, B or C) |

---

# Business Metrics

The project calculates the following KPIs:

- Total Revenue
- Gross Profit
- Profit Margin
- Units Sold
- Number of Sales
- Average Ticket
- Inventory Value
- Inventory Share
- Days of Inventory
- ABC Classification

---

# Data Quality Rules

The analytical datasets should comply with the following validation rules:

- No duplicated records.
- No null primary keys.
- Referential integrity between fact and dimension tables.
- Valid numeric values for sales and inventory.
- Consistent product identifiers across datasets.