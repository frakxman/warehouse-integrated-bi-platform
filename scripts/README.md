# Automation Scripts

This folder contains Bash scripts to automate deployment and validation.

## Available Scripts

### `setup.sh` - Automated Deployment
Deploys the entire data warehouse in one command:
1. Starts MySQL container
2. Waits for database readiness
3. Copies CSV files
4. Executes ETL pipeline
5. Validates data load

**Usage:**
```bash
chmod +x scripts/setup.sh
./scripts/setup.sh
```

**Prerequisites:**
- Docker Desktop running
- CSV files in `data/raw/` subdirectories
- Minimum 2GB RAM available for Docker

---

### `validate.sh` - Data Validation
Validates loaded data against expected business metrics:
- 320 sales transactions
- 462 units sold
- $586,788,412 COP revenue
- $117,357,683 COP margin

**Usage:**
```bash
chmod +x scripts/validate.sh
./scripts/validate.sh
```

**Exit codes:**
- `0` - All validations passed
- `1` - One or more validations failed

---

### `teardown.sh` - Complete Cleanup
Removes containers and volumes (irreversible):
- Stops MySQL container
- Removes container
- Deletes data volumes

**Usage:**
```bash
chmod +x scripts/teardown.sh
./scripts/teardown.sh
```

**Warning:** This deletes all data. You'll need to run `setup.sh` again to restore.

---

## For Windows Users

If running in Git Bash on Windows, scripts should work as-is. If you encounter issues:

```bash
# Option 1: Use sh explicitly
sh scripts/setup.sh

# Option 2: Convert line endings if needed
dos2unix scripts/setup.sh
./scripts/setup.sh
```

---

## Troubleshooting

**MySQL connection refused:**
- Wait 30-60 seconds after container starts
- Check Docker Desktop is running
- Verify port 3306 is not in use: `netstat -an | grep 3306`

**Permission denied:**
- Make scripts executable: `chmod +x scripts/*.sh`
- Run with explicit shell: `bash scripts/setup.sh`

**CSV files not found:**
- Ensure `data/raw/` has subdirectories: `customers/`, `products/`, `sales/`, `stores/`, `time/`
- Check `.gitignore` doesn't exclude necessary files
