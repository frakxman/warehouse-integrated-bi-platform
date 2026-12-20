/*
Warehouse Integrated BI Platform

File: 01_load_staging.sql

Description:
Loads raw CSV files into staging tables during the extraction phase
of the ETL process.

The staging layer stores raw source data before validation,
transformation and loading into the Data Warehouse.

Source files (server-side paths, flat structure):
- /var/lib/mysql-files/time.csv
- /var/lib/mysql-files/clients.csv
- /var/lib/mysql-files/cities.csv     (source: stores.csv)
- /var/lib/mysql-files/products.csv
- /var/lib/mysql-files/sales.csv

Notes:
- The folder /var/lib/mysql-files/ is the secure_file_priv directory of
  the official MySQL Docker image. The CSV files must be copied there, for example:
      docker cp data/raw/time/time.csv <container>:/var/lib/mysql-files/time.csv
      docker cp data/raw/stores/stores.csv <container>:/var/lib/mysql-files/cities.csv
- Files are UTF-8 without BOM, delimited by ';' and terminated by CRLF.
- stores.csv (IdCiudad;Ciudad;Departamento;Region) feeds StgCity.
*/

SET NAMES utf8mb4;

USE warehouse_integrated;


-- Clean staging tables before loading new data
TRUNCATE TABLE StgTime;
TRUNCATE TABLE StgClient;
TRUNCATE TABLE StgCity;
TRUNCATE TABLE StgProduct;
TRUNCATE TABLE StgSale;


-- ============================================================
-- Time data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/time.csv'
INTO TABLE StgTime
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdTime,
    @Fecha,
    DayNumber,
    MonthNumber,
    QuarterNumber,
    YearNumber,
    @DiaSemana,
    IsWeekend
)
SET 
    FullDate = @Fecha,
    DayOfWeek = @DiaSemana;


-- ============================================================
-- Client data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/clients.csv'
INTO TABLE StgClient
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    @idCliente,
    @Nombre,
    Email,
    @Telefono,
    @Segmento,
    @Ciudad,
    @Sexo,
    @Edad
)
SET 
    IdClient = @idCliente,
    Name = @Nombre,
    Phone = @Telefono,
    Segment = @Segmento,
    City = @Ciudad,
    Gender = @Sexo,
    Age = @Edad;


-- ============================================================
-- City data (source file: cities.csv, originally stores.csv)
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/cities.csv'
INTO TABLE StgCity
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    @IdCiudad,
    @Ciudad,
    @Departamento,
    @Region
)
SET 
    IdCity = @IdCiudad,
    City = @Ciudad,
    Department = @Departamento,
    Region = @Region;


-- ============================================================
-- Product data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/products.csv'
INTO TABLE StgProduct
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    IdProduct,
    @ProductoNombre,
    @Marca,
    @Modelo,
    @Categoria,
    @Subcategoria,
    @Precio
)
SET 
    ProductName = @ProductoNombre,
    Brand = @Marca,
    Model = @Modelo,
    Category = @Categoria,
    Subcategory = @Subcategoria,
    Price = @Precio;


-- ============================================================
-- Sales data
-- ============================================================

LOAD DATA INFILE '/var/lib/mysql-files/sales.csv'
INTO TABLE StgSale
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    @IdVenta,
    @IdTiempo,
    @IdCliente,
    @IdProducto,
    @IdTienda,
    @Cantidad,
    @PrecioUnitario,
    @TotalVenta,
    @CostoUnitario,
    @MargenUnitario,
    @MargenTotal
)
SET 
    IdSale = @IdVenta,
    IdTime = @IdTiempo,
    IdClient = @IdCliente,
    IdProduct = @IdProducto,
    IdStore = @IdTienda,
    Quantity = @Cantidad,
    UnitPrice = @PrecioUnitario,
    TotalSale = @TotalVenta,
    UnitCost = @CostoUnitario,
    UnitMargin = @MargenUnitario,
    TotalMargin = @MargenTotal;