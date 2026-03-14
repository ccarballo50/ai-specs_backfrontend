#!/usr/bin/env bash

echo "## CORE RUNTIME INSPECTOR"
echo ""

echo "### Docker Containers Status"
echo ""

docker ps --format "table {{.Names}}\t{{.Status}}" 2>/dev/null || true

echo ""
echo "----------------------------------------"
echo ""

echo "### Expected Core Services"
echo ""

EXPECTED_SERVICES=(
core_pg
core_wrapper
core_provider_worker
core_inbound_worker
core_outbox_worker
)

RUNNING=$(docker ps --format "{{.Names}}")

for service in "${EXPECTED_SERVICES[@]}"
do
    if echo "$RUNNING" | grep -q "$service"; then
        echo "OK   $service running"
    else
        echo "FAIL $service NOT RUNNING"
    fi
done

echo ""
echo "----------------------------------------"
echo ""

echo "### Database Critical Tables Check"
echo ""

CRITICAL_TABLES=(
message
conversation
tenant
client
message_delivery
channel_account
)

TABLES=$(docker exec core_pg psql -U core_user -d core -t -c "\dt" | awk '{print $3}')

for table in "${CRITICAL_TABLES[@]}"
do
    if echo "$TABLES" | grep -q "$table"; then
        echo "OK   table $table present"
    else
        echo "FAIL table $table missing"
    fi
done

echo ""
echo "----------------------------------------"
echo ""
