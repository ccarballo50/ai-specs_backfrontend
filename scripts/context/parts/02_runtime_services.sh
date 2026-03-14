#!/usr/bin/env bash

echo "## RUNTIME SERVICES"
echo ""

docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || true

echo ""
echo "---"
echo ""
