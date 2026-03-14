WITH target AS (
  SELECT
    md.id AS delivery_id,
    md.tenant_id,
    md.message_id,
    md.channel_account_id,
    md.status AS delivery_status,
    md.attempt_count,
    md.last_attempt_at,
    md.next_attempt_at,
    md.sending_started_at,
    md.provider_message_id,
    md.last_error_code,
    md.last_error_message
  FROM message_delivery md
  WHERE md.id = :'delivery_id'::uuid
),
message_ctx AS (
  SELECT
    t.*,
    m.conversation_id,
    m.direction,
    m.provider,
    m.content,
    m.content_type,
    m.correlation_id,
    conv.client_id,
    conv.channel,
    conv.status AS conversation_status,
    conv.external_user_identifier,
    c.status AS client_status,
    c.consent_given,
    c.messaging_paused,
    ca.status AS channel_account_status,
    ca.identifier AS channel_identifier
  FROM target t
  JOIN message m ON m.id = t.message_id
  JOIN conversation conv ON conv.id = m.conversation_id
  JOIN client c ON c.id = conv.client_id
  JOIN channel_account ca ON ca.id = t.channel_account_id
),
breaker AS (
  SELECT
    mch.*,
    tch.state AS breaker_state,
    tch.failure_count,
    tch.next_retry_at AS breaker_next_retry_at,
    tch.half_open_inflight,
    tch.allow_send
  FROM message_ctx mch
  LEFT JOIN tenant_channel_health tch
    ON tch.tenant_id = mch.tenant_id
   AND tch.channel_account_id = mch.channel_account_id
),
queue_summary AS (
  SELECT
    md.tenant_id,
    md.channel_account_id,
    COUNT(*) FILTER (WHERE md.status = 'pending') AS pending_count,
    COUNT(*) FILTER (WHERE md.status = 'sending') AS sending_count,
    COUNT(*) FILTER (WHERE md.status = 'failed') AS failed_count,
    COUNT(*) FILTER (
      WHERE md.status = 'pending'
        AND (md.next_attempt_at IS NULL OR md.next_attempt_at <= now())
    ) AS retry_ready_count
  FROM message_delivery md
  GROUP BY md.tenant_id, md.channel_account_id
)
SELECT
  b.delivery_id,
  b.delivery_status,
  b.attempt_count,
  b.last_attempt_at,
  b.next_attempt_at,
  b.sending_started_at,
  b.provider_message_id,
  b.last_error_code,
  b.last_error_message,

  b.provider,
  b.direction,
  b.content_type,
  b.content,
  b.correlation_id,

  b.channel,
  b.conversation_status,
  b.external_user_identifier,

  b.client_id,
  b.client_status,
  b.consent_given,
  b.messaging_paused,

  b.channel_account_id,
  b.channel_account_status,
  b.channel_identifier,

  b.breaker_state,
  b.failure_count,
  b.breaker_next_retry_at,
  b.half_open_inflight,
  b.allow_send,

  qs.pending_count,
  qs.sending_count,
  qs.failed_count,
  qs.retry_ready_count,

  CASE
    WHEN b.delivery_status <> 'pending' THEN 'CLAIM_NOT_NEEDED_ANYMORE'
    WHEN COALESCE(b.consent_given, FALSE) = FALSE THEN 'BLOCKED_CONSENT'
    WHEN COALESCE(b.messaging_paused, FALSE) = TRUE THEN 'BLOCKED_PAUSED'
    WHEN b.channel <> 'whatsapp' THEN 'BLOCKED_CHANNEL'
    WHEN b.provider <> 'whatsapp' THEN 'BLOCKED_PROVIDER'
    WHEN b.conversation_status <> 'open' THEN 'CHECK_CONVERSATION_STATUS'
    WHEN b.channel_account_status IS DISTINCT FROM 'active' THEN 'CHECK_CHANNEL_ACCOUNT_STATUS'
    WHEN b.allow_send IS DISTINCT FROM TRUE THEN 'BLOCKED_BREAKER_ALLOW_SEND'
    WHEN b.breaker_state = 'open'
         AND b.breaker_next_retry_at IS NOT NULL
         AND b.breaker_next_retry_at > now() THEN 'BLOCKED_BREAKER_OPEN_COOLDOWN'
    WHEN b.breaker_state = 'half_open'
         AND COALESCE(b.half_open_inflight, FALSE) = TRUE THEN 'BLOCKED_HALF_OPEN_INFLIGHT'
    WHEN b.next_attempt_at IS NOT NULL
         AND b.next_attempt_at > now() THEN 'WAITING_NEXT_ATTEMPT_AT'
    ELSE 'ELIGIBLE_TO_CLAIM_OR_ALREADY_BEING_PROCESSED'
  END AS diagnostic_verdict
FROM breaker b
LEFT JOIN queue_summary qs
  ON qs.tenant_id = b.tenant_id
 AND qs.channel_account_id = b.channel_account_id;
