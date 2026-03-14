BEGIN;

INSERT INTO core_metrics.tenant_metrics_timeseries (

    snapshot_date,
    tenant_id,

    clients_total,
    clients_with_consent,
    clients_paused,
    clients_with_profile,
    clients_active_7d,

    engagement_rate_7d

)

SELECT
    CURRENT_DATE,
    tenant_id,

    clients_total,
    clients_with_consent,
    clients_paused,
    clients_with_profile,
    clients_active_7d,

    engagement_rate_7d

FROM core_metrics.vertical_dashboard_summary

ON CONFLICT (snapshot_date, tenant_id)
DO UPDATE SET

    clients_total = EXCLUDED.clients_total,
    clients_with_consent = EXCLUDED.clients_with_consent,
    clients_paused = EXCLUDED.clients_paused,
    clients_with_profile = EXCLUDED.clients_with_profile,
    clients_active_7d = EXCLUDED.clients_active_7d,
    engagement_rate_7d = EXCLUDED.engagement_rate_7d;

COMMIT;
