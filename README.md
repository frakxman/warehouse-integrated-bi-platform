# 📊 Warehouse Integrated BI Platform

> End-to-end Business Intelligence solution transforming raw sales data into actionable insights through dimensional modeling, ETL pipelines, and interactive dashboards.

[![MySQL](https://img.shields.io/badge/MySQL-8.4-4479A1?logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 🎯 Project Overview

**Warehouse Integrated** is a professional BI portfolio project that demonstrates:

- ✅ **ETL Pipeline Development** - Extract, transform, and load processes with data quality checks
- ✅ **Dimensional Modeling** - Star schema implementation with 1 fact table and 4 dimensions
- ✅ **Data Warehouse Architecture** - MySQL-based DW with optimized indexing and analytical views
- ✅ **Business Analytics** - KPI calculation, trend analysis, and Pareto ABC classification
- ✅ **Data Visualization** - Interactive Power BI dashboards with DAX measures

**Use Case**: Transform transactional sales data from multiple Colombian cities into a centralized data warehouse that enables regional performance analysis, product profitability tracking, and customer segmentation.

---

## 📈 Business Metrics

The implemented solution tracks these validated business KPIs:

| Metric | Value | Description |
|--------|-------|-------------|
| **Total Sales** | $586.79M COP | Revenue across all transactions |
| **Total Margin** | $117.36M COP | Gross profit (20% margin) |
| **Units Sold** | 462 | Product units commercialized |
| **Transactions** | 320 | Individual sales operations |
| **Customers** | 254 | Unique active customers |
| **Products** | 20 | SKUs in catalog |
| **Cities** | 15 | Geographic markets served |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        DATA SOURCES (CSV)                       │
│  clients.csv │ products.csv │ sales.csv │ time.csv │ stores.csv │
└───────────────────────────────┬─────────────────────────────────┘
                                │
                    ┌───────────▼───────────┐
                    │   ETL LAYER (MySQL)   │
                    │  ┌─────────────────┐  │
                    │  │ 1. Load Staging │  │
                    │  │ 2. Data Quality │  │
                    │  │ 3. Transform    │  │
                    │  └─────────────────┘  │
                    └───────────┬───────────┘
                                │
        ┌───────────────────────▼────────────────────────┐
        │          DATA WAREHOUSE (MySQL 8.4)            │
        │                                                 │
        │       ┌─────────────────────────────┐          │
        │       │       FactSales (320)       │          │
        │       │  - IdSale, Quantity         │          │
        │       │  - TotalSale, TotalMargin   │          │
        │       └──┬────┬────┬────┬──────────┘          │
        │          │    │    │    │                      │
        │   ┌──────┘    │    │    └────────┐            │
        │   │           │    │              │            │
        │ ┌─▼──────┐ ┌─▼────▼──┐ ┌────────▼──┐ ┌──────▼─┐ │
        │ │DimTime │ │DimCustomer│ │DimProduct│ │DimCity │ │
        │ │  (365) │ │   (254)  │ │   (20)   │ │  (15)  │ │
        │ └────────┘ └──────────┘ └──────────┘ └────────┘ │
        │                                                  │
        │            Analytical Views: vw_sales_cube       │
        └────────────────────────┬─────────────────────────┘
                                 │
                     ┌───────────▼───────────┐
                     │   POWER BI DASHBOARD  │
                     │  - Executive Summary  │
                     │  - Sales Analysis     │
                     │  - Regional Performance│
                     │  - Pareto ABC         │
                     └───────────────────────┘
```

---

## 🗂️ Data Model

**Star Schema** design optimized for analytical queries. See [detailed diagram](docs/star-schema-diagram.md).

### **Fact Table: FactSales**
- `IdSale` (PK)
- `IdTime`, `IdCustomer`, `IdProduct`, `IdCity` (FKs)
- `IdStoreOrigin`, `Quantity`
- `UnitPrice`, `TotalSale`, `UnitCost`, `UnitMargin`, `TotalMargin`

**Indexes**: Composite indexes on `(IdTime, IdCity)` and `(IdTime, IdProduct)` for fast time-series aggregations.

### **Dimension Tables**

| Dimension | Rows | Key Attributes |
|-----------|------|----------------|
| **DimTime** | 365 | Date, Year, Month, Quarter, DayOfWeek, IsWeekend |
| **DimCustomer** | 254 | Name, Email, City, Gender, Age, Segment |
| **DimProduct** | 20 | ProductName, Brand, Category, Subcategory, Price |
| **DimCity** | 15 | City, Department, Region |

---

## 🚀 Quick Start

### **Prerequisites**
- Docker Desktop (Windows/Mac) or Docker Engine (Linux)
- Git
- (Optional) MySQL Workbench or DBeaver for database inspection
- (Optional) Power BI Desktop for dashboard visualization

### **1. Clone the Repository**
```bash
git clone https://github.com/frakxman/warehouse-integrated-bi-platform.git
cd warehouse-integrated-bi-platform
```

### **2. Start MySQL Container**
```bash
docker start mysql-etl-unad
# Or if container doesn't exist yet:
docker run -d --name mysql-etl-unad \
  -e MYSQL_ROOT_PASSWORD=UnadETL2026_Seguro \
  -e MYSQL_DATABASE=warehouse_integrated \
  -p 3306:3306 \
  -v dw_etl_data:/var/lib/mysql \
  mysql:8.4
```

### **3. Copy CSV Data to Container**
```bash
docker cp data/raw/customers/clients.csv mysql-etl-unad:/var/lib/mysql-files/clients.csv
docker cp data/raw/products/products.csv mysql-etl-unad:/var/lib/mysql-files/products.csv
docker cp data/raw/sales/sales.csv mysql-etl-unad:/var/lib/mysql-files/sales.csv
docker cp data/raw/time/time.csv mysql-etl-unad:/var/lib/mysql-files/time.csv
docker cp data/raw/stores/stores.csv mysql-etl-unad:/var/lib/mysql-files/cities.csv
```

### **4. Execute ETL Pipeline**
```bash
# Create schema
cat sql/schema/*.sql | docker exec -i mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated

# Load staging
cat sql/etl/01_load_staging.sql | docker exec -i mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated

# Load dimensions
cat sql/etl/02_load_dimensions.sql | docker exec -i mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated

# Load fact table
cat sql/etl/03_load_fact_sales.sql | docker exec -i mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated

# Create analytical views
cat sql/views/01_sales_cube.sql | docker exec -i mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated
```

### **5. Validate Data Load**
```bash
docker exec mysql-etl-unad mysql -u root -pUnadETL2026_Seguro warehouse_integrated -e "
SELECT 'FactSales' AS table_name, COUNT(*) AS row_count FROM FactSales
UNION ALL SELECT 'DimTime', COUNT(*) FROM DimTime
UNION ALL SELECT 'DimCustomer', COUNT(*) FROM DimCustomer
UNION ALL SELECT 'DimProduct', COUNT(*) FROM DimProduct
UNION ALL SELECT 'DimCity', COUNT(*) FROM DimCity;
"
```

**Expected output:**
```
table_name    | row_count
--------------+----------
FactSales     | 320
DimTime       | 365
DimCustomer   | 254
DimProduct    | 20
DimCity       | 15
```

### **6. Connect Power BI (Optional)**
1. Open `powerbi/Dashboard.pbix` in Power BI Desktop
2. When prompted for credentials:
   - **Server**: `localhost:3306`
   - **Database**: `warehouse_integrated`
   - **Username**: `root`
   - **Password**: `UnadETL2026_Seguro`

---

## 📂 Repository Structure

```
warehouse-integrated-bi-platform/
├── data/
│   └── raw/                    # Source CSV files (gitignored)
│       ├── customers/
│       ├── products/
│       ├── sales/
│       ├── stores/
│       └── time/
├── docs/
│   ├── architecture.md         # Technical architecture details
│   ├── business-requirements.md
│   └── data-dictionary.md      # Complete data catalog
├── powerbi/
│   ├── Dashboard.pbix          # English BI dashboard (portfolio)
│   └── Informe.pbix            # Spanish BI report (academic)
├── sql/
│   ├── schema/                 # DDL scripts
│   │   ├── 01_create_database.sql
│   │   ├── 02_dimensions.sql
│   │   ├── 03_fact_tables.sql
│   │   └── 04_staging_tables.sql
│   ├── etl/                    # Data loading scripts
│   │   ├── 01_load_staging.sql
│   │   ├── 02_load_dimensions.sql
│   │   └── 03_load_fact_sales.sql
│   └── views/                  # Analytical views
│       └── 01_sales_cube.sql
├── screenshots/                # Dashboard previews (coming soon)
│   ├── executive-summary.png
│   ├── sales-analysis.png
│   └── pareto-abc.png
└── README.md
```

---

## 🔍 Key Features

### **ETL Pipeline**
- **Data Validation**: Column mapping from Spanish CSV headers to English schema
- **Type Safety**: Staging tables use VARCHAR, final tables enforce proper data types
- **Idempotency**: All scripts are re-runnable with `CREATE IF NOT EXISTS` and `ON DUPLICATE KEY UPDATE`
- **Data Quality**: TRIM, NULLIF, and CAST transformations during load

### **SQL Optimization**
- Composite indexes on common query patterns (`time + dimension`)
- Explicit index naming for maintenance clarity
- Star schema eliminates redundant JOINs in analytical queries

### **Business Logic**
- Store-to-city mapping via business rules (IdStore → IdCity)
- SCD Type 1 (overwrite) for dimensions
- Derived metrics: margin %, unit economics

---

## 📊 Dashboard Previews

> **Coming soon**: Screenshots of executive summary, regional analysis, and Pareto ABC classification

### Executive Summary
![Executive Summary](screenshots/executive-summary.png)
*KPI cards, monthly trend, regional distribution, and top products*

### Sales Analysis by Region
![Regional Analysis](screenshots/revenue-by-region.png)
*Revenue comparison across 10 Colombian regions*

### Pareto ABC Classification
![Pareto ABC](screenshots/pareto-abc.png)
*80/20 rule applied to product portfolio*

---

## 🛠️ Technologies Used

| Category | Technology | Purpose |
|----------|-----------|---------|
| **Database** | MySQL 8.4 | Data warehouse engine |
| **Containerization** | Docker | Reproducible environment |
| **ETL** | SQL | Data pipelines |
| **BI Tool** | Power BI Desktop | Interactive dashboards |
| **Query Language** | DAX | Business calculations |
| **Version Control** | Git/GitHub | Source control |

---

## 📚 Documentation

- **[Architecture Overview](docs/architecture.md)** - Technical design decisions
- **[Business Requirements](docs/business-requirements.md)** - Use cases and KPIs
- **[Data Dictionary](docs/data-dictionary.md)** - Complete schema reference

---

## 🎓 Skills Demonstrated

This project showcases competencies relevant to **Data Analyst**, **BI Analyst**, and **Junior Data Engineer** roles:

- ✅ **SQL Proficiency**: Complex JOINs, window functions, CTEs, aggregate queries
- ✅ **Data Modeling**: Dimensional modeling (Kimball methodology)
- ✅ **ETL Development**: Extract, transform, load processes with quality checks
- ✅ **Business Intelligence**: KPI definition, metric calculation, trend analysis
- ✅ **Data Visualization**: Dashboard design, storytelling with data
- ✅ **Technical Documentation**: Architecture diagrams, data dictionaries, README
- ✅ **Version Control**: Git workflow, structured commits
- ✅ **Problem Solving**: Debugging data issues, optimizing queries

---

## 🔮 Future Enhancements

- [ ] **Automated Setup**: `docker-compose.yml` for one-command deployment
- [ ] **Python Analytics**: Pandas/Matplotlib notebooks for advanced analysis
- [ ] **Data Quality Dashboard**: Monitor completeness, accuracy, timeliness
- [ ] **Incremental Loads**: Change data capture instead of full refresh
- [ ] **Testing Framework**: Unit tests for SQL transformations
- [ ] **CI/CD Pipeline**: Automated validation on each commit

---

## 👤 Author

**Fabián Rivera Restrepo**

- GitHub: [@frakxman](https://github.com/frakxman)
- LinkedIn: [Fabián Rivera](https://linkedin.com/in/fabian-rivera-restrepo)
- Portfolio: [github.com/frakxman/warehouse-integrated-bi-platform](https://github.com/frakxman/warehouse-integrated-bi-platform)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

This project evolved from an academic Business Intelligence course at Universidad Nacional Abierta y a Distancia (UNAD) into a professional portfolio piece, transforming Spanish-language coursework into an English-language showcase of data engineering and analytics capabilities.

---

**⭐ If you find this project useful, please give it a star on GitHub!**
