#!/usr/bin/env bash

echo "## CORE PLATFORM AUDIT"
echo ""

echo "### Docker Resource Usage"
echo ""

docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""

echo "### Largest Database Tables"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "

SELECT
relname AS table,
pg_size_pretty(pg_total_relation_size(relid)) AS total_size
FROM pg_catalog.pg_statio_user_tables
ORDER BY pg_total_relation_size(relid) DESC
LIMIT 10;

" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""

echo "### Pending Message Queue"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "

SELECT
status,
COUNT(*) AS count
FROM message_delivery
GROUP BY status;

" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""

echo "### Recent Failed Deliveries"
echo ""

docker exec core_pg psql -U core_user -d core -d postgres -c "

SELECT
id,
status,
attempt_count,
last_attempt_at
FROM message_delivery
WHERE status = 'failed'
ORDER BY last_attempt_at DESC
LIMIT 10;

" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""
