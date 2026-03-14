BEGIN;

CREATE TABLE IF NOT EXISTS core_metrics.tenant_metrics_timeseries (

    snapshot_date date NOT NULL,

    tenant_id uuid NOT NULL,

    clients_total integer NOT NULL,
    clients_with_consent integer NOT NULL,
    clients_paused integer NOT NULL,
    clients_with_profile integer NOT NULL,
    clients_active_7d integer NOT NULL,

    engagement_rate_7d numeric NOT NULL,

    created_at timestamptz DEFAULT now(),

    PRIMARY KEY (snapshot_date, tenant_id)

);

COMMIT;
