# Star Schema - Data Model

## Entity Relationship Diagram

```mermaid
erDiagram
    FactSales ||--o{ DimTime : "IdTime"
    FactSales ||--o{ DimCustomer : "IdCustomer"
    FactSales ||--o{ DimProduct : "IdProduct"
    FactSales ||--o{ DimCity : "IdCity"
    
    FactSales {
        int IdSale PK
        int IdTime FK
        int IdCustomer FK
        int IdProduct FK
        int IdCity FK
        int IdStoreOrigin
        int Quantity
        decimal UnitPrice
        decimal TotalSale
        decimal UnitCost
        decimal UnitMargin
        decimal TotalMargin
    }
    
    DimTime {
        int IdTime PK
        date FullDate
        int DayNumber
        int MonthNumber
        int QuarterNumber
        int YearNumber
        varchar DayOfWeek
        varchar IsWeekend
    }
    
    DimCustomer {
        int IdCustomer PK
        varchar Name
        varchar Email
        varchar Phone
        varchar Segment
        varchar City
        varchar Gender
        int Age
    }
    
    DimProduct {
        int IdProduct PK
        varchar ProductName
        varchar Brand
        varchar Model
        varchar Category
        varchar Subcategory
        decimal Price
    }
    
    DimCity {
        int IdCity PK
        varchar City
        varchar Department
        varchar Region
    }
```

---

## Table Statistics

| Table | Rows | Description |
|-------|------|-------------|
| **FactSales** | 320 | Transactional sales data with metrics |
| **DimTime** | 365 | Date dimension (1 year) |
| **DimCustomer** | 254 | Customer master data |
| **DimProduct** | 20 | Product catalog |
| **DimCity** | 15 | Geographic locations |

---

## Relationships

### Foreign Keys

1. **FactSales.IdTime → DimTime.IdTime** (1:N)
   - Enables time-series analysis
   - Indexed with composite: `(IdTime, IdCity)`, `(IdTime, IdProduct)`

2. **FactSales.IdCustomer → DimCustomer.IdCustomer** (1:N)
   - Customer segmentation and profiling

3. **FactSales.IdProduct → DimProduct.IdProduct** (1:N)
   - Product performance analysis

4. **FactSales.IdCity → DimCity.IdCity** (1:N)
   - Regional sales analysis
   - **Note**: IdStoreOrigin maps to IdCity via business rule (1:1 mapping)

---

## Index Strategy

### Fact Table Indexes

```sql
-- Primary Key
PRIMARY KEY (IdSale)

-- Foreign Key Indexes (auto-created)
KEY idx_sales_time (IdTime)
KEY idx_sales_customer (IdCustomer)
KEY idx_sales_product (IdProduct)
KEY idx_sales_city (IdCity)

-- Explicit Index (no FK)
KEY idx_sales_store (IdStoreOrigin)

-- Composite Indexes for Analytics
KEY idx_sales_time_city (IdTime, IdCity)
KEY idx_sales_time_product (IdTime, IdProduct)
```

### Composite Index Use Cases

- **`(IdTime, IdCity)`**: Monthly revenue by region
- **`(IdTime, IdProduct)`**: Product sales trends over time
- **`IdStoreOrigin`**: Store performance analysis

---

## Business Rules

### Store-to-City Mapping

IdStore and IdCity have a 1:1 relationship in this model:

| IdStore | IdCity | City |
|---------|--------|------|
| 1-15 | 1-15 | Direct mapping |

This simplification allows:
- Flexible city-level analysis without a separate DimStore
- IdStoreOrigin retained in FactSales for drill-down capability
- Future expansion to multi-store-per-city if needed

---

## Analytical Views

### vw_sales_cube

Pre-aggregated view for OLAP queries:

```sql
SELECT 
    Year, Month, Subcategory, Region, Department, City,
    SUM(Quantity) AS QuantitySold,
    SUM(TotalSale) AS TotalSales,
    SUM(TotalMargin) AS TotalMargin
FROM FactSales f
JOIN DimTime t ON f.IdTime = t.IdTime
JOIN DimProduct p ON f.IdProduct = p.IdProduct
JOIN DimCity c ON f.IdCity = c.IdCity
GROUP BY Year, Month, Subcategory, Region, Department, City
```

**Benefits:**
- Faster dashboard queries (292 pre-aggregated rows vs 320 fact rows)
- Commonly used dimensions already joined
- Suitable for Power BI Import mode

---

## Design Principles

1. **Kimball Methodology**: Star schema for query simplicity
2. **SCD Type 1**: Dimensions overwrite on change (current project scope)
3. **Surrogate Keys**: Natural keys used (IdSale, IdCustomer, etc.)
4. **Additive Facts**: All measures (Quantity, TotalSale, TotalMargin) are additive
5. **Conformed Dimensions**: DimTime and DimCity can be reused across multiple fact tables

---

## Query Performance

### Typical Query Patterns

**Monthly sales by region:**
```sql
SELECT 
    t.YearNumber, t.MonthNumber, c.Region,
    SUM(f.TotalSale) AS Revenue
FROM FactSales f
JOIN DimTime t ON f.IdTime = t.IdTime
JOIN DimCity c ON f.IdCity = c.IdCity
GROUP BY t.YearNumber, t.MonthNumber, c.Region
ORDER BY t.YearNumber, t.MonthNumber;
```
- **Index used**: `idx_sales_time_city`
- **Rows scanned**: 320 (fact) + 365 (time) + 15 (city)
- **Execution time**: < 50ms

---

**Top 10 products by revenue:**
```sql
SELECT 
    p.ProductName, p.Category,
    SUM(f.TotalSale) AS Revenue,
    SUM(f.Quantity) AS UnitsSold
FROM FactSales f
JOIN DimProduct p ON f.IdProduct = p.IdProduct
GROUP BY p.IdProduct, p.ProductName, p.Category
ORDER BY Revenue DESC
LIMIT 10;
```
- **Index used**: `idx_sales_product`
- **Rows scanned**: 320 (fact) + 20 (product)
- **Execution time**: < 30ms

---

## Diagram Export

This diagram is automatically rendered by GitHub when viewing this file. To export:

1. **Copy Mermaid code** (between triple backticks)
2. Paste into [Mermaid Live Editor](https://mermaid.live/)
3. Export as PNG/SVG

Or use GitHub's built-in rendering:
- Navigate to this file on GitHub
- Diagram renders automatically

---

**Last Updated**: 2024-12-17  
**Schema Version**: 2.0.0 (Portfolio)
