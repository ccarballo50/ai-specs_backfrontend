#!/usr/bin/env bash

OUTPUT=~/core/CORE_PROJECT_CONTEXT.md

echo "Generating CORE project context..."

echo "# CORE SAAS PLATFORM — PROJECT CONTEXT" > $OUTPUT
echo "" >> $OUTPUT
echo "Generated on: $(date)" >> $OUTPUT
echo "" >> $OUTPUT
echo "---" >> $OUTPUT
echo "" >> $OUTPUT

for script in ~/core/scripts/context/parts/*.sh
do
    bash "$script" >> $OUTPUT
done

echo "" >> $OUTPUT
echo "----------------------------------------" >> $OUTPUT
echo "" >> $OUTPUT

cat << 'EOF' >> $OUTPUT

## CONTEXT REGENERATION RULE

This document must be regenerated whenever:

• a project phase is completed
• database schema changes
• new tables are added
• indexes change
• runtime services change
• workers are added or modified
• infrastructure changes
• reverse proxy configuration changes
• API surface changes

Regeneration command:

bash ~/core/scripts/context/generate_context.sh

EOF

echo "Context generated at:"
echo "$OUTPUT"
