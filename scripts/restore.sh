#!/bin/bash

set -e

DB_NAME="day5_catalog"
DB_USER="day5_app"

if [ -z "$1" ]; then
    echo "Usage: $0 <backup-file>"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "ERROR: Backup file not found:"
    echo "$BACKUP_FILE"
    exit 1
fi

echo "Starting database restore..."
echo "Database: $DB_NAME"
echo "Backup: $BACKUP_FILE"

mysql -u "$DB_USER" -p "$DB_NAME" < "$BACKUP_FILE"

echo
echo "Database restore completed successfully."