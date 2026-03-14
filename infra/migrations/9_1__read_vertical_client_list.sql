BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_vertical_client_list AS
SELECT
    c.tenant_id,
    c.id              AS client_id,
    c.created_at,
    c.status,

    c.last_activity_at,

    -- consentimiento
    c.consent_status,

    -- canal whatsapp habilitado
    CASE
        WHEN ca.channel = 'whatsapp'
        THEN true
        ELSE false
    END AS channel_whatsapp_enabled

FROM clients c
LEFT JOIN channel_accounts ca
ON ca.client_id = c.id
AND ca.channel = 'whatsapp';

COMMIT;
