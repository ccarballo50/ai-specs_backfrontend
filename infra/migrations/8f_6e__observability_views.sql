-- 8F_6E — Observability Views (CORE internal)
-- SQL-only observability layer
-- No PII · No public exposure

-------------------------------------------------
-- DELIVERY BACKLOG
-------------------------------------------------

CREATE OR REPLACE VIEW v_delivery_backlog_by_tenant AS
SELECT
    tenant_id,
    channel_account_id,
    COUNT(*) AS pending_messages
FROM message_delivery
WHERE status IN ('pending','sending')
GROUP BY tenant_id, channel_account_id;

-------------------------------------------------
-- RETRY QUEUE
-------------------------------------------------

CREATE OR REPLACE VIEW v_delivery_retry_queue AS
SELECT
    tenant_id,
    channel_account_id,
    COUNT(*) AS retry_ready
FROM message_delivery
WHERE next_attempt_at IS NOT NULL
  AND next_attempt_at <= now()
GROUP BY tenant_id, channel_account_id;

-------------------------------------------------
-- DELIVERY SUCCESS RATE (24h)
-------------------------------------------------

CREATE OR REPLACE VIEW v_delivery_success_rate_24h AS
SELECT
    tenant_id,
    COUNT(*) FILTER (WHERE status IN ('sent','delivered','read')) AS success_count,
    COUNT(*) FILTER (WHERE status = 'failed') AS failed_count,
    COUNT(*) AS total_events
FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours'
GROUP BY tenant_id;

-------------------------------------------------
-- DELIVERY LATENCY (24h)
-------------------------------------------------

CREATE OR REPLACE VIEW v_delivery_latency_ms_p50_p95_24h AS
SELECT
    r.tenant_id,
    percentile_cont(0.50)
        WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM (r.received_at - md.sending_started_at))*1000)
        AS latency_p50_ms,
    percentile_cont(0.95)
        WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM (r.received_at - md.sending_started_at))*1000)
        AS latency_p95_ms
FROM message_delivery_status_receipt r
JOIN message_delivery md
  ON r.provider_message_id = md.provider_message_id
WHERE r.received_at >= now() - interval '24 hours'
GROUP BY r.tenant_id;

-------------------------------------------------
-- UNKNOWN MESSAGE ID RATE
-------------------------------------------------

CREATE OR REPLACE VIEW v_unknown_message_id_rate_24h AS
SELECT
    tenant_id,
    COUNT(*) FILTER (WHERE error_code = 'UNKNOWN_MESSAGE_ID') AS unknown_events,
    COUNT(*) AS total_events
FROM inbound_event
WHERE received_at >= now() - interval '24 hours'
GROUP BY tenant_id;

-------------------------------------------------
-- CIRCUIT BREAKER STATE
-------------------------------------------------

CREATE OR REPLACE VIEW v_circuit_breaker_state AS
SELECT
    tenant_id,
    channel,
    channel_account_id,
    state,
    failure_count,
    next_retry_at,
    half_open_inflight,
    updated_at
FROM tenant_channel_health;
