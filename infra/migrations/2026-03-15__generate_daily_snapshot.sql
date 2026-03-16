BEGIN;

CREATE OR REPLACE FUNCTION core_metrics.generate_daily_snapshot(p_date date DEFAULT CURRENT_DATE)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN

INSERT INTO core_metrics.daily_snapshots (
    tenant_id,
    snapshot_date,

    messages_created,
    messages_claimed,
    messages_sent,
    messages_delivered,
    messages_failed,

    inbound_messages,
    active_conversations,
    clients_contacted,
    responding_clients,

    retry_deliveries,
    retry_rate,
    delivery_success_rate,
    delivery_failure_rate,
    open_breakers,
    degraded_channels,

    response_rate,
    engagement_rate,

    automation_handled_interactions
)

SELECT
    m.tenant_id,
    p_date,

    COUNT(*) FILTER (WHERE m.created_at::date = p_date) AS messages_created,

    COUNT(*) FILTER (WHERE md.sending_started_at::date = p_date) AS messages_claimed,

    COUNT(*) FILTER (WHERE m.sent_at::date = p_date) AS messages_sent,

    COUNT(*) FILTER (WHERE md.status = 'delivered' AND md.updated_at::date = p_date) AS messages_delivered,

    COUNT(*) FILTER (WHERE md.status = 'failed' AND md.updated_at::date = p_date) AS messages_failed,

    0 AS inbound_messages,
    0 AS active_conversations,

    0 AS clients_contacted,
    0 AS responding_clients,

    COUNT(*) FILTER (WHERE md.attempt_count > 1) AS retry_deliveries,

    0::numeric AS retry_rate,

    CASE
        WHEN COUNT(*) FILTER (WHERE m.sent_at::date = p_date) = 0
        THEN 0
        ELSE
            COUNT(*) FILTER (WHERE md.status = 'delivered' AND md.updated_at::date = p_date)::numeric
            /
            COUNT(*) FILTER (WHERE m.sent_at::date = p_date)
    END AS delivery_success_rate,

    CASE
        WHEN COUNT(*) FILTER (WHERE m.sent_at::date = p_date) = 0
        THEN 0
        ELSE
            COUNT(*) FILTER (WHERE md.status = 'failed' AND md.updated_at::date = p_date)::numeric
            /
            COUNT(*) FILTER (WHERE m.sent_at::date = p_date)
    END AS delivery_failure_rate,

    0 AS open_breakers,
    0 AS degraded_channels,

    0::numeric AS response_rate,
    0::numeric AS engagement_rate,

    0 AS automation_handled_interactions

FROM message_delivery md
JOIN message m ON m.id = md.message_id

GROUP BY m.tenant_id

ON CONFLICT (tenant_id, snapshot_date)
DO UPDATE SET
    messages_created = EXCLUDED.messages_created,
    messages_claimed = EXCLUDED.messages_claimed,
    messages_sent = EXCLUDED.messages_sent,
    messages_delivered = EXCLUDED.messages_delivered,
    messages_failed = EXCLUDED.messages_failed,
    retry_deliveries = EXCLUDED.retry_deliveries,
    delivery_success_rate = EXCLUDED.delivery_success_rate,
    delivery_failure_rate = EXCLUDED.delivery_failure_rate,
    updated_at = now();

END;
$$;

COMMIT;