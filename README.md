# Warehouse Integrated BI Platform

Business Intelligence project that transforms commercial data into actionable business insights through an end-to-end analytics workflow.

This project demonstrates practical skills in ETL, Data Warehousing, SQL, Python, Power BI and Business Analytics by integrating sales, inventory and product information into a decision-support platform.

---

# Business Problem

Companies generate large amounts of operational data but often lack a structured process to transform it into reliable information for decision-making.

This project addresses that challenge by implementing a complete Business Intelligence workflow that:

- Integrates data from multiple business sources.
- Validates data quality.
- Builds a dimensional Data Warehouse.
- Calculates business KPIs.
- Analyzes profitability and inventory performance.
- Presents insights through interactive Power BI dashboards.

---

# Project Architecture

Raw Data
↓
ETL
↓
Data Quality
↓
Data Warehouse
↓
Business Analytics
↓
Power BI Dashboard


---

# Technologies

- Python
- Pandas
- NumPy
- SQL
- MySQL
- Power BI
- DAX
- Excel
- Git

---

# Business Analysis

Current analyses include:

- Revenue Analysis
- Gross Profit Analysis
- Margin Analysis
- Inventory Analysis
- Days of Inventory
- Inventory Value
- Inventory Share
- ABC Inventory Classification
- Business KPIs

---

# Data Model

The solution is based on a dimensional model (Star Schema).

Fact Table

- FactSales

Dimensions

- DimTime
- DimProduct
- DimCustomer
- DimCity

---

# Dashboard

The Power BI dashboard includes:

- Executive Summary
- Sales Performance
- Product Analysis
- Regional Analysis
- Inventory Analysis
- KPI Monitoring

---

# Repository Structure

warehouse-integrated-bi-platform/

├── data/
├── docs/
├── images/
├── powerbi/
├── python/
├── sql/
├── README.md


---

# Future Improvements

- Automated ETL pipeline
- Data Quality framework
- Reproducible Python analysis
- Advanced DAX measures
- Cloud deployment