#!/usr/bin/env bash

echo "## DATABASE INDEXES"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "\di" 2>/dev/null || true

echo ""
echo "---"
echo ""

echo "## DATABASE CONSTRAINTS"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "

SELECT
conname,
conrelid::regclass AS table,
pg_get_constraintdef(oid)
FROM pg_constraint
ORDER BY conrelid::regclass::text;

" 2>/dev/null || true

echo ""
echo "---"
echo ""
