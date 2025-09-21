#!/bin/bash
set -e

DB_URI="mongodb://localhost:27017/mydb"   # Replace with your DB URI
DB_NAME="mydb"
BACKUP_DIR="/home/ubuntu/db_backups"
R2_BUCKET="my-r2-bucket"
R2_ENDPOINT="https://<ACCOUNT_ID>.r2.cloudflarestorage.com"

mkdir -p "$BACKUP_DIR"
TIMESTAMP=$(date +"%Y-%m-%d-%H%M")
FILENAME="${DB_NAME}-backup-${TIMESTAMP}.tar.gz"
DUMP_DIR="$BACKUP_DIR/${DB_NAME}-${TIMESTAMP}"

echo "Starting mongodump..."
mongodump --uri="$DB_URI" --db="$DB_NAME" --out="$DUMP_DIR"

echo "Compressing..."
tar -czvf "$BACKUP_DIR/$FILENAME" -C "$BACKUP_DIR" "$(basename "$DUMP_DIR")"

echo "Removing local dump folder..."
rm -rf "$DUMP_DIR"

echo "Uploading to Cloudflare R2..."
aws s3 cp "$BACKUP_DIR/$FILENAME" "s3://$R2_BUCKET/" --endpoint-url="$R2_ENDPOINT"

echo "Backup complete: $FILENAME"
