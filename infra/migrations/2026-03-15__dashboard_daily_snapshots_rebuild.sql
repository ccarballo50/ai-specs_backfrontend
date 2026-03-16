BEGIN;

DROP TABLE IF EXISTS core_metrics.daily_snapshots CASCADE;

CREATE TABLE core_metrics.daily_snapshots (
    tenant_id uuid NOT NULL,
    snapshot_date date NOT NULL,

    -- activity
    messages_created integer NOT NULL DEFAULT 0,
    messages_claimed integer NOT NULL DEFAULT 0,
    messages_sent integer NOT NULL DEFAULT 0,
    messages_delivered integer NOT NULL DEFAULT 0,
    messages_failed integer NOT NULL DEFAULT 0,

    inbound_messages integer NOT NULL DEFAULT 0,
    active_conversations integer NOT NULL DEFAULT 0,
    clients_contacted integer NOT NULL DEFAULT 0,
    responding_clients integer NOT NULL DEFAULT 0,

    -- reliability
    retry_deliveries integer NOT NULL DEFAULT 0,
    retry_rate numeric(8,4) NOT NULL DEFAULT 0,
    delivery_success_rate numeric(8,4) NOT NULL DEFAULT 0,
    delivery_failure_rate numeric(8,4) NOT NULL DEFAULT 0,
    open_breakers integer NOT NULL DEFAULT 0,
    degraded_channels integer NOT NULL DEFAULT 0,

    -- engagement
    response_rate numeric(8,4) NOT NULL DEFAULT 0,
    engagement_rate numeric(8,4) NOT NULL DEFAULT 0,

    -- automation
    automation_handled_interactions integer NOT NULL DEFAULT 0,

    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),

    PRIMARY KEY (tenant_id, snapshot_date)
);

CREATE INDEX idx_daily_snapshots_date
ON core_metrics.daily_snapshots(snapshot_date);

CREATE INDEX idx_daily_snapshots_tenant_date
ON core_metrics.daily_snapshots(tenant_id, snapshot_date DESC);

COMMIT;
