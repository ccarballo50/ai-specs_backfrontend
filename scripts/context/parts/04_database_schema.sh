#!/usr/bin/env bash


echo ""
echo "================================================"
echo "DATABASE STRUCTURE"
echo "================================================"
echo ""

PG_CONTAINER="core_pg"
PG_USER="core_user"
PG_DB="core"

############################################
# DATABASE TABLES
############################################

echo ""
echo "## DATABASE TABLES"
echo ""

docker exec $PG_CONTAINER psql -U $PG_USER -d $PG_DB -P pager=off -c "
SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
"

############################################
# DATABASE COLUMNS
############################################

echo ""
echo "## DATABASE COLUMNS"
echo ""

docker exec $PG_CONTAINER psql -U $PG_USER -d $PG_DB -P pager=off -c "
SELECT
    table_name,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;
"

############################################
# DATABASE INDEXES
############################################

echo ""
echo "## DATABASE INDEXES"
echo ""

docker exec $PG_CONTAINER psql -U $PG_USER -d $PG_DB -P pager=off -c "
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename;
"

############################################
# DATABASE CONSTRAINTS
############################################

echo ""
echo "## DATABASE CONSTRAINTS"
echo ""

docker exec $PG_CONTAINER psql -U $PG_USER -d $PG_DB -P pager=off -c "
SELECT
    conname,
    conrelid::regclass AS table,
    pg_get_constraintdef(oid)
FROM pg_constraint
ORDER BY conrelid::regclass::text;
"

############################################
# FOREIGN KEYS MAP
############################################

echo ""
echo "## DATABASE FOREIGN KEYS"
echo ""

docker exec $PG_CONTAINER psql -U $PG_USER -d $PG_DB -P pager=off -c "
SELECT
    tc.table_name AS source_table,
    kcu.column_name AS source_column,
    ccu.table_name AS target_table,
    ccu.column_name AS target_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
     ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage ccu
     ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
ORDER BY tc.table_name;
"

echo ""
echo "----------------------------------------"
echo ""
