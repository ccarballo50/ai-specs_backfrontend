#!/usr/bin/env bash

set -e

ROOT_DIR="$HOME/core"
PARTS_DIR="$ROOT_DIR/scripts/context/parts"
OUTPUT_TMP="$ROOT_DIR/scripts/context/output_tmp.md"
OUTPUT_FINAL="$ROOT_DIR/docs/core/CORE_SYSTEM_CONTEXT.md"

echo "Generating CORE SYSTEM CONTEXT..."

rm -f $OUTPUT_TMP
touch $OUTPUT_TMP

for script in $PARTS_DIR/*.sh; do
    bash "$script" >> $OUTPUT_TMP
done

mkdir -p "$ROOT_DIR/docs/core"

mv $OUTPUT_TMP $OUTPUT_FINAL

echo "-------------------------------------"
echo "CORE SYSTEM CONTEXT GENERATED:"
echo "$OUTPUT_FINAL"
echo "-------------------------------------"
