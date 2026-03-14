#!/usr/bin/env bash

echo "## CORE WORKERS OVERVIEW"
echo ""

cat << 'EOF'

The CORE platform uses background workers to process asynchronous operations.

Workers run as independent Node services inside Docker containers.

They are responsible for message processing, provider communication, and event ingestion.

----------------------------------------
MAIN WORKERS
----------------------------------------

1) PROVIDER WORKER

Container:

core_provider_worker

Role:

• polls pending messages from message_delivery
• claims messages
• sends them to the external provider
• handles retries
• updates delivery status

Core tables involved:

message_delivery
tenant_channel_health


----------------------------------------

2) INBOUND WORKER

Container:

core_inbound_worker

Role:

• processes inbound provider events
• receives webhook payloads
• writes inbound_event records
• triggers message state updates

Core tables involved:

inbound_event
message
conversation


----------------------------------------

3) OUTBOX WORKER

Container:

core_outbox_worker

Role:

• processes domain events
• dispatches integration events
• maintains eventual consistency

Core tables involved:

outbox_event


----------------------------------------
WORKER ARCHITECTURE PRINCIPLE
----------------------------------------

Workers implement asynchronous processing to keep the API stateless.

Wrapper services only enqueue work.

Workers execute the heavy operations.


----------------------------------------
IMPORTANT RULE

Never execute provider calls directly from the wrapper.

All external communication must pass through workers.

EOF

echo ""
echo "---"
echo ""
