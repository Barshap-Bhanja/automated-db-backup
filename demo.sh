#!/bin/bash
set -e

DB_URI="mongodb://localhost:27017/mydb"
COLLECTION="users"

echo "=== Step 1: Insert sample data ==="
mongo <<EOF
use mydb
db.$COLLECTION.insertOne({ name: "Alice", role: "Developer" })
db.$COLLECTION.insertOne({ name: "Bob", role: "Tester" })
EOF

echo "Current data in DB:"
mongo --quiet --eval "db.$COLLECTION.find().pretty()" mydb

echo "=== Step 2: Run backup script ==="
./backup.sh

echo "=== Step 3: Drop database (simulate failure) ==="
mongo <<EOF
use mydb
db.dropDatabase()
EOF

echo "DB after drop:"
mongo --quiet --eval "db.$COLLECTION.find().pretty()" mydb || echo "(empty)"

echo "=== Step 4: Run restore script ==="
./restore.sh

echo "=== Step 5: Verify restored data ==="
mongo --quiet --eval "db.$COLLECTION.find().pretty()" mydb
