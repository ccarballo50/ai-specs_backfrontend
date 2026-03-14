-- 8F_6E.1 — Observability Views Improvements
-- CORE CENTRAL recommendations

-------------------------------------------------
-- BACKLOG
-------------------------------------------------

CREATE OR REPLACE VIEW obs_delivery_backlog_by_tenant AS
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

CREATE OR REPLACE VIEW obs_delivery_retry_queue AS
SELECT
    tenant_id,
    channel_account_id,
    COUNT(*) AS retry_ready
FROM message_delivery
WHERE next_attempt_at IS NOT NULL
AND next_attempt_at <= now()
GROUP BY tenant_id, channel_account_id;

-------------------------------------------------
-- SUCCESS RATE 24H
-------------------------------------------------

CREATE OR REPLACE VIEW obs_delivery_success_rate_24h AS
SELECT
    tenant_id,
    COUNT(*) FILTER (WHERE status IN ('sent','delivered','read')) AS success_count,
    COUNT(*) FILTER (WHERE status = 'failed') AS failed_count,
    COUNT(*) AS total_events
FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours'
GROUP BY tenant_id;

-------------------------------------------------
-- CIRCUIT BREAKER STATE
-------------------------------------------------

CREATE OR REPLACE VIEW obs_circuit_breaker_state AS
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

-------------------------------------------------
-- STUCK SENDING (worker colgado)
-------------------------------------------------

CREATE OR REPLACE VIEW obs_delivery_stuck_sending AS
SELECT
    tenant_id,
    channel_account_id,
    message_id,
    attempt_count,
    last_attempt_at
FROM message_delivery
WHERE status='sending'
AND last_attempt_at < now() - interval '5 minutes';

-------------------------------------------------
-- GLOBAL PLATFORM HEALTH
-------------------------------------------------

CREATE OR REPLACE VIEW obs_platform_delivery_health AS
SELECT
    (SELECT COUNT(*) FROM message_delivery WHERE status='pending') AS pending_total,
    (SELECT COUNT(*) FROM message_delivery WHERE status='sending') AS sending_total,
    (SELECT COUNT(*) FROM message_delivery_status_receipt
        WHERE status='failed'
        AND received_at >= now() - interval '24 hours') AS failed_24h,
    (SELECT COUNT(*) FROM message_delivery_status_receipt
        WHERE status IN ('sent','delivered','read')
        AND received_at >= now() - interval '24 hours') AS success_24h,
    (SELECT COUNT(*) FROM tenant_channel_health
        WHERE state='open') AS breaker_open_total;
