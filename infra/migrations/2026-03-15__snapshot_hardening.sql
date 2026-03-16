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
    unique_clients_contacted,
    responding_clients,

    retry_deliveries,
    temporary_failures,
    permanent_failures,

    delivery_success_rate
)

SELECT
    m.tenant_id,
    p_date,

    COUNT(*) FILTER (WHERE m.created_at::date = p_date),

    COUNT(*) FILTER (WHERE md.sending_started_at::date = p_date),

    COUNT(*) FILTER (WHERE m.sent_at::date = p_date),

    COUNT(*) FILTER (
        WHERE md.status = 'delivered'
        AND md.updated_at::date = p_date
    ),

    COUNT(*) FILTER (
        WHERE md.status = 'failed'
        AND md.updated_at::date = p_date
    ),

    COUNT(*) FILTER (
        WHERE m.direction = 'inbound'
        AND m.created_at::date = p_date
    ),

    COUNT(DISTINCT m.conversation_id),

    COUNT(*) FILTER (WHERE m.sent_at::date = p_date),

    COUNT(DISTINCT c.client_id)
        FILTER (WHERE m.sent_at::date = p_date),

    COUNT(DISTINCT c.client_id)
        FILTER (
            WHERE m.direction = 'inbound'
            AND m.created_at::date = p_date
        ),

    COUNT(*) FILTER (
        WHERE md.attempt_count > 1
    ),

    COUNT(*) FILTER (
        WHERE md.status = 'failed'
        AND md.attempt_count > 0
    ),

    COUNT(*) FILTER (
        WHERE md.status = 'failed'
        AND md.attempt_count = 0
    ),

    CASE
        WHEN COUNT(*) FILTER (WHERE m.sent_at::date = p_date) = 0
        THEN 0
        ELSE
            COUNT(*) FILTER (
                WHERE md.status = 'delivered'
                AND md.updated_at::date = p_date
            )::numeric
            /
            COUNT(*) FILTER (WHERE m.sent_at::date = p_date)
    END

FROM message m
LEFT JOIN message_delivery md
    ON md.message_id = m.id
LEFT JOIN conversation c
    ON c.id = m.conversation_id

GROUP BY m.tenant_id

ON CONFLICT (tenant_id, snapshot_date)
DO UPDATE SET
    messages_created = EXCLUDED.messages_created,
    messages_sent = EXCLUDED.messages_sent,
    messages_delivered = EXCLUDED.messages_delivered,
    messages_failed = EXCLUDED.messages_failed,
    inbound_messages = EXCLUDED.inbound_messages,
    clients_contacted = EXCLUDED.clients_contacted,
    unique_clients_contacted = EXCLUDED.unique_clients_contacted,
    retry_deliveries = EXCLUDED.retry_deliveries,
    temporary_failures = EXCLUDED.temporary_failures,
    permanent_failures = EXCLUDED.permanent_failures,
    delivery_success_rate = EXCLUDED.delivery_success_rate,
    updated_at = now();

END;
$$;

COMMIT;
