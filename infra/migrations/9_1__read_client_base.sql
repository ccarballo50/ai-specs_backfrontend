BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_client_base AS
SELECT
    c.tenant_id,
    c.id AS client_id,
    c.status,
    c.consent_given,
    c.messaging_paused,

    CASE
        WHEN cp.client_id IS NOT NULL THEN true
        ELSE false
    END AS has_profile,

    MAX(a.occurred_at) AS last_activity_at

FROM client c

LEFT JOIN client_profile cp
    ON cp.client_id = c.id

LEFT JOIN activity a
    ON a.client_id = c.id

GROUP BY
    c.tenant_id,
    c.id,
    c.status,
    c.consent_given,
    c.messaging_paused,
    cp.client_id;

COMMIT;
