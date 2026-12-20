#!/bin/bash

###############################################################################
# Data Validation Script
#
# Validates data integrity and business metrics against expected values
###############################################################################

set -e

CONTAINER_NAME="mysql-etl-unad"
DB_NAME="warehouse_integrated"
DB_USER="root"
DB_PASSWORD="UnadETL2026_Seguro"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "════════════════════════════════════════════════════════════════"
echo "  Data Validation Report"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Expected values (reference metrics)
EXPECTED_SALES=320
EXPECTED_UNITS=462
EXPECTED_REVENUE=586788412
EXPECTED_MARGIN=117357683

# Query actual values
ACTUAL=$(docker exec ${CONTAINER_NAME} mysql -u ${DB_USER} -p${DB_PASSWORD} ${DB_NAME} -N -e "
SELECT 
    COUNT(*),
    SUM(Quantity),
    CAST(SUM(TotalSale) AS UNSIGNED),
    CAST(SUM(TotalMargin) AS UNSIGNED)
FROM FactSales;
" 2>&1 | grep -v "Warning" | tr '\t' '|')

IFS='|' read -r ACTUAL_SALES ACTUAL_UNITS ACTUAL_REVENUE ACTUAL_MARGIN <<< "$ACTUAL"

# Validation function
validate() {
    local metric=$1
    local expected=$2
    local actual=$3
    
    if [ "$expected" == "$actual" ]; then
        echo -e "${GREEN}✓${NC} $metric: $actual (expected: $expected)"
        return 0
    else
        echo -e "${RED}✗${NC} $metric: $actual (expected: $expected)"
        return 1
    fi
}

# Run validations
PASS_COUNT=0
FAIL_COUNT=0

validate "Total Sales" $EXPECTED_SALES $ACTUAL_SALES && ((PASS_COUNT++)) || ((FAIL_COUNT++))
validate "Total Units" $EXPECTED_UNITS $ACTUAL_UNITS && ((PASS_COUNT++)) || ((FAIL_COUNT++))
validate "Total Revenue (COP)" $EXPECTED_REVENUE $ACTUAL_REVENUE && ((PASS_COUNT++)) || ((FAIL_COUNT++))
validate "Total Margin (COP)" $EXPECTED_MARGIN $ACTUAL_MARGIN && ((PASS_COUNT++)) || ((FAIL_COUNT++))

echo ""
echo "════════════════════════════════════════════════════════════════"
if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "${GREEN}All validations passed! ($PASS_COUNT/$((PASS_COUNT + FAIL_COUNT)))${NC}"
    exit 0
else
    echo -e "${RED}$FAIL_COUNT validation(s) failed!${NC}"
    exit 1
fi
