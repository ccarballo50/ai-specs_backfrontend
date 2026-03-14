#!/bin/bash

DB_CONTAINER="core_pg"
DB_USER="core_user"
DB_NAME="core"

TABLES=$(docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -t -c "
SELECT table_name
FROM information_schema.tables
WHERE table_schema='public'
AND table_name LIKE 'directus_%';
")

for table in $TABLES
do
  echo "Fixing $table"

  docker exec -i $DB_CONTAINER psql -U $DB_USER -d $DB_NAME -c "
  ALTER TABLE \"$table\"
  DROP COLUMN IF EXISTS created_at,
  DROP COLUMN IF EXISTS updated_at;
  "
done

echo "Directus schema restored"
