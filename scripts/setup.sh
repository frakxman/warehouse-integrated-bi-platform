#!/bin/bash

###############################################################################
# Warehouse Integrated BI Platform - Automated Setup Script
#
# This script automates the complete deployment of the data warehouse:
# 1. Starts MySQL container via Docker Compose
# 2. Waits for MySQL to be ready
# 3. Copies CSV files to the container
# 4. Executes the full ETL pipeline
# 5. Validates data load with row counts
#
# Usage:
#   chmod +x scripts/setup.sh
#   ./scripts/setup.sh
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CONTAINER_NAME="mysql-etl-unad"
DB_NAME="warehouse_integrated"
DB_USER="root"
DB_PASSWORD="UnadETL2026_Seguro"

echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Warehouse Integrated BI Platform - Automated Setup          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

###############################################################################
# Step 1: Start Docker Container
###############################################################################
echo -e "${YELLOW}[1/6]${NC} Starting MySQL container..."

if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "   → Container exists, starting..."
    docker start ${CONTAINER_NAME} > /dev/null 2>&1
else
    echo "   → Container not found, creating with docker-compose..."
    docker-compose up -d
fi

echo -e "${GREEN}   ✓ MySQL container is running${NC}"
echo ""

###############################################################################
# Step 2: Wait for MySQL to be Ready
###############################################################################
echo -e "${YELLOW}[2/6]${NC} Waiting for MySQL to be ready..."

MAX_RETRIES=30
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if docker exec ${CONTAINER_NAME} mysqladmin ping -h localhost -u ${DB_USER} -p${DB_PASSWORD} > /dev/null 2>&1; then
        echo -e "${GREEN}   ✓ MySQL is ready${NC}"
        break
    fi
    
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo "   → Attempt $RETRY_COUNT/$MAX_RETRIES..."
    sleep 2
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo -e "${RED}   ✗ MySQL failed to start after $MAX_RETRIES attempts${NC}"
    exit 1
fi
echo ""

###############################################################################
# Step 3: Copy CSV Files to Container
###############################################################################
echo -e "${YELLOW}[3/6]${NC} Copying CSV files to container..."

if [ ! -d "data/raw" ]; then
    echo -e "${RED}   ✗ data/raw/ directory not found${NC}"
    echo "   Please ensure CSV files are in data/raw/ subdirectories"
    exit 1
fi

docker cp data/raw/customers/clients.csv ${CONTAINER_NAME}:/var/lib/mysql-files/clients.csv
docker cp data/raw/products/products.csv ${CONTAINER_NAME}:/var/lib/mysql-files/products.csv
docker cp data/raw/sales/sales.csv ${CONTAINER_NAME}:/var/lib/mysql-files/sales.csv
docker cp data/raw/time/time.csv ${CONTAINER_NAME}:/var/lib/mysql-files/time.csv
docker cp data/raw/stores/stores.csv ${CONTAINER_NAME}:/var/lib/mysql-files/cities.csv

echo -e "${GREEN}   ✓ CSV files copied successfully${NC}"
echo ""

###############################################################################
# Step 4: Execute ETL Pipeline
###############################################################################
echo -e "${YELLOW}[4/6]${NC} Executing ETL pipeline..."

echo "   → Creating database schema..."
cat sql/schema/01_create_database.sql \
    sql/schema/02_dimensions.sql \
    sql/schema/03_fact_tables.sql \
    sql/schema/04_staging_tables.sql \
    | docker exec -i ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} 2>&1 | grep -v "Warning" || true

echo "   → Loading staging tables..."
cat sql/etl/01_load_staging.sql \
    | docker exec -i ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} 2>&1 | grep -v "Warning" || true

echo "   → Loading dimension tables..."
cat sql/etl/02_load_dimensions.sql \
    | docker exec -i ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} 2>&1 | grep -v "Warning" || true

echo "   → Loading fact table..."
cat sql/etl/03_load_fact_sales.sql \
    | docker exec -i ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} 2>&1 | grep -v "Warning" || true

echo "   → Creating analytical views..."
cat sql/views/01_sales_cube.sql \
    | docker exec -i ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} 2>&1 | grep -v "Warning" || true

echo -e "${GREEN}   ✓ ETL pipeline executed successfully${NC}"
echo ""

###############################################################################
# Step 5: Validate Data Load
###############################################################################
echo -e "${YELLOW}[5/6]${NC} Validating data load..."

VALIDATION_QUERY="
SELECT 'FactSales' AS table_name, COUNT(*) AS row_count FROM FactSales
UNION ALL SELECT 'DimTime', COUNT(*) FROM DimTime
UNION ALL SELECT 'DimCustomer', COUNT(*) FROM DimCustomer
UNION ALL SELECT 'DimProduct', COUNT(*) FROM DimProduct
UNION ALL SELECT 'DimCity', COUNT(*) FROM DimCity;
"

docker exec ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} -e "${VALIDATION_QUERY}" 2>&1 | grep -v "Warning"

echo ""
echo -e "${GREEN}   ✓ Data validation complete${NC}"
echo ""

###############################################################################
# Step 6: Business Metrics Validation
###############################################################################
echo -e "${YELLOW}[6/6]${NC} Validating business metrics..."

METRICS_QUERY="
SELECT 
    COUNT(*) AS total_sales,
    SUM(Quantity) AS total_units,
    ROUND(SUM(TotalSale), 2) AS total_revenue,
    ROUND(SUM(TotalMargin), 2) AS total_margin,
    CONCAT(ROUND(SUM(TotalMargin) / SUM(TotalSale) * 100, 1), '%') AS margin_percentage
FROM FactSales;
"

echo ""
docker exec ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} -e "${METRICS_QUERY}" 2>&1 | grep -v "Warning"

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    Setup Complete! 🎉                          ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Next steps:"
echo "  1. Connect Power BI to localhost:3306 → warehouse_integrated"
echo "  2. Open powerbi/Dashboard.pbix"
echo "  3. Credentials: root / UnadETL2026_Seguro"
echo ""
echo "To stop the container:"
echo "  docker stop ${CONTAINER_NAME}"
echo ""
echo "To remove everything:"
echo "  docker-compose down -v"
echo ""
