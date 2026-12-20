#!/bin/bash

###############################################################################
# Teardown Script
#
# Completely removes the Docker container and volumes
###############################################################################

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${YELLOW}════════════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}  Warehouse Integrated - Teardown${NC}"
echo -e "${YELLOW}════════════════════════════════════════════════════════════════${NC}"
echo ""

echo -e "${RED}WARNING: This will delete all data and volumes!${NC}"
read -p "Are you sure you want to continue? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Teardown cancelled."
    exit 0
fi

echo ""
echo "Stopping and removing containers..."
docker-compose down

echo ""
echo "Removing volumes (data will be lost)..."
docker-compose down -v

echo ""
echo -e "${GREEN}Teardown complete!${NC}"
echo ""
echo "To start fresh, run:"
echo "  ./scripts/setup.sh"
echo ""
