#!/usr/bin/env bash

echo "## CORE REPOSITORY STRUCTURE"
echo ""

cd ~/core

tree -L 3 -I "node_modules|.git" 2>/dev/null || ls -R | head -n 200

echo ""
echo "---"
echo ""
