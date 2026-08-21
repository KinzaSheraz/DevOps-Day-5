#!/bin/bash

set -e

DB_NAME="day5_catalog"
DB_USER="day5_backup"
BACKUP_DIR="$HOME/day5-databases/backups"

mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql"

echo "Starting database backup..."
echo "Database: $DB_NAME"
echo "Output: $BACKUP_FILE"

mysqldump -u "$DB_USER" -p "$DB_NAME" > "$BACKUP_FILE"

echo
echo "Backup completed successfully."
echo "File size:"
ls -lh "$BACKUP_FILE"