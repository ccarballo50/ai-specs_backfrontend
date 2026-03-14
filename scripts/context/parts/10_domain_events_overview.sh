#!/usr/bin/env bash

echo "## DOMAIN EVENTS MAP"
echo ""

cat << 'EOF'

The CORE platform follows an event-driven architecture.

Commands are written by the wrapper into the database.
Workers process those commands and generate domain events.

----------------------------------------
EVENT FLOW
----------------------------------------

Client Request
      ↓
Wrapper API
      ↓
Database Command
      ↓
Worker Claim
      ↓
External Provider
      ↓
Inbound Event
      ↓
State Update

----------------------------------------
MAIN DOMAIN EVENTS
----------------------------------------

message.created

Triggered when a new message is written by the wrapper.


message.delivery.claimed

Triggered when the provider worker claims a pending message.


message.delivery.sent

Triggered when the message is successfully sent to the provider.


message.delivery.failed

Triggered when sending fails.


message.status.updated

Triggered when inbound events update the message status.


----------------------------------------
OUTBOX EVENTS

The system may generate integration events through the outbox table.

Example:

message.sent
conversation.updated

----------------------------------------
ARCHITECTURAL PRINCIPLE

Commands are synchronous.
Events are asynchronous.

Workers process the event lifecycle.

EOF

echo ""
echo "---"
echo ""
