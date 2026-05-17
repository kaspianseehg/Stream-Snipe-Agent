#!/bin/bash
# SSA Backup Script - Phase 4

BACKUP_DIR="/backups/ssa"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

echo "Creating SSA backup: $DATE"

# Backup config and database
docker compose exec -T postgres pg_dump -U ssa ssa > "$BACKUP_DIR/db_$DATE.sql"
cp .env "$BACKUP_DIR/env_$DATE.backup"
cp -r config "$BACKUP_DIR/config_$DATE"

echo "Backup completed: $BACKUP_DIR"
echo "To restore: Use the .sql file with pg_restore or psql"
