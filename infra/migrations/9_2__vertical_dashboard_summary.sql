BEGIN;

CREATE MATERIALIZED VIEW core_metrics.vertical_dashboard_summary AS
SELECT
    tenant_id,

    COUNT(*) AS clients_total,

    COUNT(*) FILTER (
        WHERE consent_given = true
    ) AS clients_with_consent,

    COUNT(*) FILTER (
        WHERE messaging_paused = true
    ) AS clients_paused,

    COUNT(*) FILTER (
        WHERE has_profile = true
    ) AS clients_with_profile,

    COUNT(*) FILTER (
        WHERE last_activity_at > now() - interval '7 days'
    ) AS clients_active_7d,

    CASE
        WHEN COUNT(*) = 0 THEN 0
        ELSE
            COUNT(*) FILTER (
                WHERE last_activity_at > now() - interval '7 days'
            )::float / COUNT(*)
    END AS engagement_rate_7d

FROM core_metrics.read_client_base

GROUP BY tenant_id;

COMMIT;
