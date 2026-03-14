#!/bin/bash
set -euo pipefail

PHONE="${1:-}"
MODE="${2:-template}"          # template | text
MSG_TEXT="${3:-hello_world}"   # template name o texto
WAIT_SECONDS="${4:-8}"

if [ -z "$PHONE" ]; then
  echo "Uso:"
  echo "./scripts/test-send-whatsapp.sh 346XXXXXXXX \"Mensaje opcional\" [wait_seconds]"
  exit 1
fi

fail() {
  echo ""
  echo "ERROR: $1"
  exit 1
}

step() {
  echo ""
  echo "========================================="
  echo "$1"
  echo "========================================="
}

psqlq() {
  docker exec core_pg psql -U core_user -d core -t -A -c "$1"
}

psqlc() {
  docker exec core_pg psql -U core_user -d core -c "$1"
}

UUID() {
  uuidgen | tr '[:upper:]' '[:lower:]'
}

# STEP 1
step "STEP 1 - Verificar contenedores"
docker ps --format '{{.Names}}' | grep -qx core_pg || fail "No existe el contenedor core_pg"
docker ps --format '{{.Names}}' | grep -qx core_provider_worker || fail "No existe el contenedor core_provider_worker"
echo "OK: core_pg activo"
echo "OK: core_provider_worker activo"

# STEP 2
step "STEP 2 - Obtener canal WhatsApp activo"
CHANNEL_ROW=$(psqlq "
SELECT ca.tenant_id || '|' || ca.id
FROM channel_account ca
WHERE ca.channel = 'whatsapp'
  AND COALESCE(ca.status, 'active') = 'active'
ORDER BY ca.id
LIMIT 1;
")

[ -z "$CHANNEL_ROW" ] && fail "No existe channel_account activo de WhatsApp"

TENANT_ID="${CHANNEL_ROW%%|*}"
CHANNEL_ACCOUNT_ID="${CHANNEL_ROW##*|}"

echo "TENANT_ID=$TENANT_ID"
echo "CHANNEL_ACCOUNT_ID=$CHANNEL_ACCOUNT_ID"

# STEP 3
step "STEP 3 - Generar IDs dedicados del test"
CLIENT_ID=$(UUID)
CONVERSATION_ID=$(UUID)
MESSAGE_ID=$(UUID)
DELIVERY_ID=$(UUID)
CORRELATION_ID=$(UUID)
EXTERNAL_ID="e2e-$CLIENT_ID"

echo "CLIENT_ID=$CLIENT_ID"
echo "CONVERSATION_ID=$CONVERSATION_ID"
echo "MESSAGE_ID=$MESSAGE_ID"
echo "DELIVERY_ID=$DELIVERY_ID"
echo "CORRELATION_ID=$CORRELATION_ID"

# STEP 4
step "STEP 4 - Crear client E2E con consentimiento válido"
psqlc "
INSERT INTO client (
  id,
  tenant_id,
  external_id,
  status,
  consent_given,
  consent_at,
  messaging_paused,
  paused_at
)
VALUES (
  '$CLIENT_ID',
  '$TENANT_ID',
  '$EXTERNAL_ID',
  'active',
  TRUE,
  now(),
  FALSE,
  NULL
);
" || fail "Error insertando client E2E"

echo "OK: client E2E creado"

# STEP 5
step "STEP 5 - Normalizar breaker del canal"
psqlc "
INSERT INTO tenant_channel_health (
  tenant_id,
  channel_account_id,
  channel,
  state,
  failure_count,
  next_retry_at,
  last_error_code,
  last_error_message,
  half_open_inflight,
  allow_send
)
VALUES (
  '$TENANT_ID',
  '$CHANNEL_ACCOUNT_ID',
  'whatsapp',
  'closed',
  0,
  NULL,
  NULL,
  NULL,
  FALSE,
  TRUE
)
ON CONFLICT (tenant_id, channel_account_id,channel)
DO UPDATE SET
  channel = EXCLUDED.channel,
  state = 'closed',
  failure_count = 0,
  next_retry_at = NULL,
  last_error_code = NULL,
  last_error_message = NULL,
  half_open_inflight = FALSE,
  allow_send = TRUE,
  updated_at = now();
" || fail "Error inicializando tenant_channel_health"

echo "OK: breaker normalizado"

# STEP 6
step "STEP 6 - Crear conversation"
psqlc "
INSERT INTO conversation (
  id,
  tenant_id,
  client_id,
  channel_account_id,
  channel,
  external_user_identifier,
  status
)
VALUES (
  '$CONVERSATION_ID',
  '$TENANT_ID',
  '$CLIENT_ID',
  '$CHANNEL_ACCOUNT_ID',
  'whatsapp',
  '$PHONE',
  'open'
);
" || fail "Error insertando conversation"

echo "OK: conversation creada"

# STEP 7
step "STEP 7 - Crear message outbound"
psqlc "
INSERT INTO message (
  id,
  tenant_id,
  conversation_id,
  direction,
  content,
  provider,
  content_type,
  correlation_id,
  metadata
)
VALUES (
  '$MESSAGE_ID',
  '$TENANT_ID',
  '$CONVERSATION_ID',
  'outbound',
  '$MSG_TEXT',
  'whatsapp',
  '$MODE',
  '$CORRELATION_ID',
  jsonb_build_object(
    'source', 'core_e2e_test',
    'phone', '$PHONE'
  )
);
" || fail "Error insertando message"

echo "OK: message creado"

# STEP 8
step "STEP 8 - Crear message_delivery pending"
psqlc "
INSERT INTO message_delivery (
  id,
  tenant_id,
  message_id,
  channel_account_id,
  status,
  attempt_count,
  next_attempt_at,
  provider_message_id,
  sending_started_at,
  last_error_code,
  last_error_message
)
VALUES (
  '$DELIVERY_ID',
  '$TENANT_ID',
  '$MESSAGE_ID',
  '$CHANNEL_ACCOUNT_ID',
  'pending',
  0,
  now(),
  NULL,
  NULL,
  NULL,
  NULL
);
" || fail "Error insertando message_delivery"

echo "OK: message_delivery creado"

# STEP 9
step "STEP 9 - Estado inicial"
psqlc "
SELECT
  md.id AS delivery_id,
  md.status AS delivery_status,
  md.attempt_count,
  md.next_attempt_at,
  tch.state AS breaker_state,
  tch.allow_send,
  tch.half_open_inflight,
  c.consent_given,
  c.messaging_paused,
  conv.channel,
  conv.status AS conversation_status,
  conv.external_user_identifier,
  m.provider,
  m.direction,
  m.content
FROM message_delivery md
JOIN message m ON m.id = md.message_id
JOIN conversation conv ON conv.id = m.conversation_id
JOIN client c ON c.id = conv.client_id
LEFT JOIN tenant_channel_health tch
  ON tch.tenant_id = md.tenant_id
 AND tch.channel_account_id = md.channel_account_id
WHERE md.id = '$DELIVERY_ID';
"

# STEP 10
step "STEP 10 - Esperar worker (${WAIT_SECONDS}s)"
sleep "$WAIT_SECONDS"

# STEP 11
step "STEP 11 - Estado final"
psqlc "
SELECT
  md.id AS delivery_id,
  md.status AS delivery_status,
  md.attempt_count,
  md.last_attempt_at,
  md.next_attempt_at,
  md.provider_message_id,
  md.last_error_code,
  md.last_error_message,
  tch.state AS breaker_state,
  tch.failure_count,
  tch.next_retry_at,
  tch.half_open_inflight,
  tch.allow_send
FROM message_delivery md
LEFT JOIN tenant_channel_health tch
  ON tch.tenant_id = md.tenant_id
 AND tch.channel_account_id = md.channel_account_id
WHERE md.id = '$DELIVERY_ID';
"

# STEP 12
step "STEP 12 - Logs recientes del worker"
docker logs --since 30s core_provider_worker 2>&1 | tail -n 200 || true

echo ""
echo "E2E TEST COMPLETADO"
echo "DELIVERY_ID=$DELIVERY_ID"
echo "MESSAGE_ID=$MESSAGE_ID"
echo "CONVERSATION_ID=$CONVERSATION_ID"
echo "CLIENT_ID=$CLIENT_ID"
echo "CORRELATION_ID=$CORRELATION_ID"