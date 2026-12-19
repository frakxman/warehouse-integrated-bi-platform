# System Architecture

## Overview

Warehouse Integrated BI Platform is an end-to-end Business Intelligence solution designed to transform raw commercial data into actionable business insights.

The solution follows a traditional Business Intelligence architecture composed of data ingestion, ETL, data warehousing, business analytics and visualization.

---

# Architecture

```
                Raw Data Sources
                       │
                       ▼
             Data Extraction (ETL)
                       │
                       ▼
           Data Transformation & Cleaning
                       │
                       ▼
             MySQL Data Warehouse
                       │
                       ▼
             Star Schema Data Model
                       │
                       ▼
             Business Analytics
           (SQL + Python + Pandas)
                       │
                       ▼
             Power BI Dashboard
                       │
                       ▼
              Business Decisions
```

---

# Components

## 1. Data Sources

The project uses commercial datasets containing information related to:

- Sales
- Products
- Customers
- Cities
- Inventory

---

## 2. ETL Process

The ETL layer is responsible for:

- Extracting data.
- Cleaning invalid records.
- Transforming data.
- Standardizing formats.
- Loading the information into the Data Warehouse.

---

## 3. Data Warehouse

The analytical database is built using a dimensional model.

Fact Table

- FactSales

Dimension Tables

- DimTime
- DimProduct
- DimCustomer
- DimCity

---

## 4. Business Analytics

Business analysis is performed using SQL, Python and Pandas.

Current analyses include:

- Revenue Analysis
- Profitability Analysis
- Inventory Analysis
- ABC Classification
- KPI Calculation

---

## 5. Visualization

Power BI provides interactive dashboards for:

- Executive reporting
- Sales analysis
- Product performance
- Inventory monitoring
- KPI tracking

---

# Technology Stack

| Layer | Technology |
|--------|------------|
| Storage | MySQL |
| ETL | SQL |
| Analytics | Python, Pandas |
| Data Warehouse | Star Schema |
| Visualization | Power BI |
| Version Control | Git |

---

# Data Flow

Raw Data

↓

ETL

↓

Data Warehouse

↓

Business Analytics

↓

Power BI

↓

Business Insights