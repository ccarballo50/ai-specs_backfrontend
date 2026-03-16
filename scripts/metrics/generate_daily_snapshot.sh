#!/bin/bash

set -e

echo "Generating CORE metrics snapshot..."

docker exec core_pg psql \
  -U core_user \
  -d core \
  -c "SELECT core_metrics.generate_daily_snapshot(CURRENT_DATE);"

echo "Snapshot generated successfully."
