#!/bin/bash

DB_CONTAINER="core_pg"
DB_USER="core_user"
DB_NAME="core"

TABLES=$(docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -t -c "
SELECT table_name
FROM information_schema.tables
WHERE table_schema='public'
AND table_type='BASE TABLE';
")

for table in $TABLES
do
    echo "Checking $table"

    docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -c "
    ALTER TABLE $table
    ADD COLUMN IF NOT EXISTS created_at timestamptz DEFAULT now();
    "

    docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -c "
    ALTER TABLE $table
    ADD COLUMN IF NOT EXISTS updated_at timestamptz DEFAULT now();
    "
done

echo "Schema normalized"
