#!/bin/bash
set -e

DB_URI="mongodb://localhost:27017"     # Replace with your DB URI
R2_BUCKET="my-r2-bucket"
R2_ENDPOINT="https://<ACCOUNT_ID>.r2.cloudflarestorage.com"
RESTORE_DIR="/home/ubuntu/db_restore"

mkdir -p "$RESTORE_DIR"
LATEST=$(aws s3 ls s3://$R2_BUCKET/ --endpoint-url="$R2_ENDPOINT" | sort | tail -n 1 | awk '{print $4}')
aws s3 cp "s3://$R2_BUCKET/$LATEST" "$RESTORE_DIR/" --endpoint-url="$R2_ENDPOINT"
tar -xzvf "$RESTORE_DIR/$LATEST" -C "$RESTORE_DIR"
mongorestore --uri="$DB_URI" "$RESTORE_DIR"/*
echo "Restored from $LATEST"
