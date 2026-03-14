-- 8F_6E.4 — Business Observability (generic for all verticals)

-------------------------------------------------
-- MESSAGE VOLUME GLOBAL (24H)
-------------------------------------------------

CREATE OR REPLACE VIEW obs_message_volume_24h AS
SELECT

COUNT(*) AS messages_created,

COUNT(*) FILTER (WHERE status='sent') AS messages_sent,

COUNT(*) FILTER (WHERE status='delivered') AS messages_delivered,

COUNT(*) FILTER (WHERE status='failed') AS messages_failed

FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours';

-------------------------------------------------
-- MESSAGE VOLUME BY TENANT (24H)
-------------------------------------------------

CREATE OR REPLACE VIEW obs_tenant_message_volume_24h AS
SELECT

tenant_id,

COUNT(*) AS messages_total,

COUNT(*) FILTER (WHERE status='sent') AS sent,

COUNT(*) FILTER (WHERE status='delivered') AS delivered,

COUNT(*) FILTER (WHERE status='failed') AS failed

FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours'

GROUP BY tenant_id;

-------------------------------------------------
-- DELIVERY PERFORMANCE
-------------------------------------------------

CREATE OR REPLACE VIEW obs_delivery_performance_24h AS
SELECT

COUNT(*) FILTER (WHERE status IN ('sent','delivered','read'))::float
/
NULLIF(COUNT(*),0) AS success_rate,

COUNT(*) FILTER (WHERE status='failed')::float
/
NULLIF(COUNT(*),0) AS failure_rate

FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours';

-------------------------------------------------
-- ACTIVE TENANTS (24H)
-------------------------------------------------

CREATE OR REPLACE VIEW obs_active_tenants_24h AS
SELECT

COUNT(DISTINCT tenant_id) AS active_tenants,

COUNT(*) AS total_messages

FROM message_delivery_status_receipt
WHERE received_at >= now() - interval '24 hours';
