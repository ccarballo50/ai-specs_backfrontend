#!/usr/bin/env bash

echo "## CORE API SURFACE"
echo ""

cat << 'EOF'

The CORE platform exposes its public API through the wrapper service.

Wrapper location:

services/core-wrapper

The wrapper follows a strict OpenAPI contract.

Architecture rule:

External clients NEVER interact directly with the database or workers.

All interactions go through the wrapper API.

----------------------------------------
API ROLE
----------------------------------------

The wrapper performs:

• request validation
• authentication
• authorization
• command persistence
• response formatting

Heavy processing is delegated to workers.


----------------------------------------
TYPICAL OPERATIONS
----------------------------------------

Create conversation

POST /conversations


Send message

POST /messages


Get conversation

GET /conversations/{id}


List messages

GET /messages


----------------------------------------
SECURITY PRINCIPLE

The wrapper enforces:

• tenant isolation
• role validation
• deny-by-default policies

----------------------------------------
IMPORTANT RULE

Workers and internal services must never expose public endpoints.

All public traffic must pass through the wrapper.

EOF

echo ""
echo "---"
echo ""
