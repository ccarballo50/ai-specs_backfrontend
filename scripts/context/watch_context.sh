#!/usr/bin/env bash

WATCH_DIR=~/core

echo "Watching CORE repository for changes..."

inotifywait -m -r -e modify,create,delete $WATCH_DIR |
while read path action file; do

    # Ignore generated context file
    if [[ "$file" == "CORE_PROJECT_CONTEXT.md" ]]; then
        continue
    fi

    echo "Change detected: $file"

    bash ~/core/scripts/context/generate_context.sh

done
