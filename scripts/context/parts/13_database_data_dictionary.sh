#!/usr/bin/env bash

echo "## DATABASE DATA DICTIONARY"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "

SELECT
table_name,
column_name,
data_type,
is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;

" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""
