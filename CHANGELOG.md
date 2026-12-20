# Changelog

All notable changes to this project are documented in this file.

## [2.0.0] - Portfolio Version - 2024-12-17

### 🎯 Major Transformation: Academic → Professional Portfolio

This release represents the complete transformation of a Spanish-language university project into a professional, English-language portfolio piece suitable for Data Analyst, BI Analyst, and Junior Data Engineer positions.

### ✨ Added

#### **Documentation**
- Comprehensive `README.md` with badges, architecture diagram, and quick start guide
- `docker-compose.yml` for one-command deployment
- Automated setup script (`scripts/setup.sh`)
- Data validation script (`scripts/validate.sh`)
- Teardown script (`scripts/teardown.sh`)
- MIT License
- `.env.example` for configuration
- Screenshots placeholder directory

#### **SQL Enhancements**
- **Staging ETL (`01_load_staging.sql`)**: Column mapping from Spanish CSV headers to English schema
- **Dimension ETL (`02_load_dimensions.sql`)**: DimClient → DimCustomer rename, modern upsert syntax
- **Fact ETL (`03_load_fact_sales.sql`)**: Complete rewrite with correct nomenclature and IdStore → IdCity mapping
- **Schema (`03_fact_tables.sql`)**: Optimized indexes (removed redundancies, added composites)
- **Analytical View (`01_sales_cube.sql`)**: Added YearNumber to prevent cross-year aggregation

#### **Features**
- Re-runnable SQL scripts (idempotent)
- Composite indexes for analytical queries: `(IdTime, IdCity)`, `(IdTime, IdProduct)`
- Data validation queries with expected metrics
- Full pipeline tested and validated with real data

### 🔧 Fixed

#### **Critical Bugs**
- **Nomenclature inconsistency**: DimClient vs DimCustomer throughout ETL
- **Index duplication**: 4 of 5 indexes were redundant with FK auto-indexes
- **Non-idempotent scripts**: Second execution caused errors (1061, 1146)
- **Missing year in aggregations**: vw_sales_cube grouped by month only
- **Hardcoded paths**: `/var/lib/mysql-files/` with subfolder structure
- **CSV header mismatch**: Spanish column names vs English schema

#### **Data Quality**
- Spanish-to-English column mapping during LOAD DATA INFILE
- TRIM and NULLIF transformations for data cleanliness
- Type conversions from VARCHAR staging to proper data types
- IdStore → IdCity derivation (1:1 mapping, not 1-10 hardcoded CASE)

### 📊 Validated Metrics

All business metrics validated against reference data:

| Metric | Value | Status |
|--------|-------|--------|
| Total Sales | 320 | ✅ |
| Units Sold | 462 | ✅ |
| Revenue (COP) | $586,788,412 | ✅ |
| Margin (COP) | $117,357,683 | ✅ |
| Margin % | 20.0% | ✅ |
| Customers | 254 | ✅ |
| Products | 20 | ✅ |
| Time Records | 365 | ✅ |
| Cities | 15 | ✅ |

### 🗑️ Removed
- Hardcoded 10-city CASE statement (replaced with full 15-city data)
- Deprecated `VALUES()` function in upserts (MySQL 8.0.20+)
- Redundant single-column indexes on FK columns

### 🔄 Changed
- **Language**: All SQL, documentation, and naming conventions converted to English
- **Database name**: `dw_etl_unad` (academic) → `warehouse_integrated` (professional)
- **Table names**: `FactVentas`, `DimCliente`, `DimTiempo` → `FactSales`, `DimCustomer`, `DimTime`
- **Power BI**: Duplicated as `Dashboard.pbix` (English) alongside `Informe.pbix` (Spanish)
- **Architecture**: Enhanced with Docker Compose, automated scripts, and validation framework

---

## [1.0.0] - Academic Version - 2026-10-17

### Original UNAD Project Features
- Star schema dimensional model
- MySQL data warehouse
- ETL pipelines for 5 CSV sources
- Power BI dashboard (Spanish)
- 7 analytical reports + Pareto ABC
- DAX measures for business metrics

### Academic Deliverables
- `docs/architecture.md`
- `docs/business-requirements.md`
- `docs/data-dictionary.md`
- `powerbi/Informe.pbix` (Spanish)
- SQL scripts (Spanish nomenclature)

---

## Upgrade Path

**From v1.0.0 (Academic) to v2.0.0 (Portfolio):**

1. Database recreated with English schema
2. ETL scripts rewritten with modern SQL
3. Power BI duplicated and reconnected
4. Docker Compose added for reproducibility
5. Automated validation framework
6. Professional documentation (README, scripts, LICENSE)

**Migration is non-destructive:** Original Spanish version preserved in Git history and separate `.pbix` file.

---

## Future Roadmap

### v2.1.0 (Planned)
- [ ] Python analytics notebooks (Pandas, Matplotlib)
- [ ] Sample data generator (10 rows per table)
- [ ] SQL query examples (`sql/analytics/`)
- [ ] Star schema diagram (visual)

### v2.2.0 (Planned)
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Unit tests for SQL transformations
- [ ] Data quality dashboard
- [ ] Incremental load support

### v3.0.0 (Planned)
- [ ] Cloud deployment (AWS RDS / Azure SQL)
- [ ] dbt integration for transformations
- [ ] Airflow orchestration
- [ ] Real-time data ingestion

---

**Note:** This project is in active development for portfolio presentation. See [Issues](https://github.com/frakxman/warehouse-integrated-bi-platform/issues) for planned enhancements.
