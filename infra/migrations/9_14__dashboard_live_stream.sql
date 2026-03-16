CREATE OR REPLACE VIEW core_dashboard.live_activity_stream AS
SELECT

    md.created_at,

    c.client_id,

    md.status,

    m.provider,

    md.channel_account_id,

    CASE
        WHEN md.status='sent'
        THEN 'message_sent'
        WHEN md.status='failed'
        THEN 'message_failed'
        ELSE 'message_pending'
    END AS event_type

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id

ORDER BY md.created_at DESC
LIMIT 100
