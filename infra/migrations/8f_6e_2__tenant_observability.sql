-- 8F_6E.2 — Tenant Observability
-- Detecta problemas por tenant

CREATE OR REPLACE VIEW obs_tenant_delivery_health AS
SELECT
    t.id AS tenant_id,

    COUNT(md.id) FILTER (WHERE md.status='pending') AS pending_messages,

    COUNT(md.id) FILTER (WHERE md.status='sending') AS sending_messages,

    COUNT(r.id) FILTER (
        WHERE r.status='failed'
        AND r.received_at >= now() - interval '24 hours'
    ) AS failed_24h,

    COUNT(r.id) FILTER (
        WHERE r.status IN ('sent','delivered','read')
        AND r.received_at >= now() - interval '24 hours'
    ) AS success_24h,

    MAX(tch.state) AS circuit_breaker_state

FROM tenant t

LEFT JOIN message_delivery md
    ON md.tenant_id = t.id

LEFT JOIN message_delivery_status_receipt r
    ON r.tenant_id = t.id

LEFT JOIN tenant_channel_health tch
    ON tch.tenant_id = t.id

GROUP BY t.id;
