#!/usr/bin/env bash

echo "## CADDY RUNTIME (REVERSE PROXY)"
echo ""

cat << 'EOF'

The CORE platform uses Caddy as the reverse proxy.

Caddy is NOT deployed as a Docker container.
It runs as a binary on the host system.

----------------------------------------
LOCATION
----------------------------------------

Caddy binary:

~/core/caddy/caddy

Configuration:

~/core/caddy/Caddyfile


----------------------------------------
START CADDY
----------------------------------------

cd ~/core/caddy

./caddy run --config Caddyfile


----------------------------------------
RELOAD CONFIG
----------------------------------------

./caddy reload --config Caddyfile


----------------------------------------
STOP CADDY
----------------------------------------

pkill caddy


----------------------------------------
CHECK RUNNING PROCESS
----------------------------------------

ps aux | grep caddy


----------------------------------------
ROLE IN THE PLATFORM
----------------------------------------

Caddy handles:

• HTTPS termination
• domain routing
• routing to wrapper services
• routing to frontend

Typical routing example:

domain.com → frontend-preview
api.domain.com → core-wrapper

----------------------------------------
IMPORTANT RULE

Caddy must always be running before exposing the platform.

EOF

echo ""
echo "---"
echo ""
