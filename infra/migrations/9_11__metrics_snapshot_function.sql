/* =========================================================
   DAILY SNAPSHOT FUNCTION
   ========================================================= */

CREATE OR REPLACE FUNCTION core_metrics.generate_daily_snapshot()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN

INSERT INTO core_metrics.daily_snapshots (
    snapshot_date,
    messages_sent,
    clients_contacted,
    delivery_success_rate,
    delivery_failures,
    inbound_responses
)

SELECT
    CURRENT_DATE,

    COUNT(*) FILTER (WHERE md.status='sent'),

    COUNT(DISTINCT c.client_id),

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE md.status='sent')
        / NULLIF(COUNT(*),0),
        2
    ),

    COUNT(*) FILTER (WHERE md.status='failed'),

    (
        SELECT COUNT(*)
        FROM inbound_event
        WHERE DATE_TRUNC('day', received_at) = CURRENT_DATE
    )

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id
WHERE DATE_TRUNC('day', md.created_at) = CURRENT_DATE

ON CONFLICT (snapshot_date)
DO UPDATE SET
    messages_sent = EXCLUDED.messages_sent,
    clients_contacted = EXCLUDED.clients_contacted,
    delivery_success_rate = EXCLUDED.delivery_success_rate,
    delivery_failures = EXCLUDED.delivery_failures,
    inbound_responses = EXCLUDED.inbound_responses;

END;
$$;
