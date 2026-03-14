#!/usr/bin/env bash

echo "## CORE KEY FILES OVERVIEW"
echo ""

cat << 'EOF'

This section describes the most important files in the CORE platform.

These files define the runtime behaviour of the system.

----------------------------------------
WRAPPER SERVICE
----------------------------------------

Location:

services/core-wrapper/

Main file:

services/core-wrapper/src/server.js

Role:

• exposes the public API
• implements OpenAPI contract
• validates requests
• writes commands to the database
• never performs heavy operations

The wrapper is stateless.

All asynchronous operations are delegated to workers.


----------------------------------------
PROVIDER WORKER
----------------------------------------

Location:

services/core-provider-worker/

Role:

• polls pending deliveries
• claims messages
• calls external providers
• manages retries
• updates delivery state


----------------------------------------
INBOUND EVENT PROCESSOR
----------------------------------------

SQL Procedure:

process_inbound_event_whatsapp.sql

Role:

• processes inbound webhook payloads
• resolves conversations
• updates message state
• ensures idempotent processing


----------------------------------------
PROJECT RUNTIME MAP
----------------------------------------

File:

project-runtime-map.md

Role:

• describes the architecture
• documents service relationships
• explains runtime behaviour


----------------------------------------
CORE SQL DEBUG FILES
----------------------------------------

Examples:

debug_schema.sql
debug_case.sql

Role:

• debugging tools for database analysis


----------------------------------------
IMPORTANT PRINCIPLE

The CORE platform follows a strict separation:

Wrapper → command layer
Workers → execution layer
Database → source of truth

EOF

echo ""
echo "---"
echo ""
