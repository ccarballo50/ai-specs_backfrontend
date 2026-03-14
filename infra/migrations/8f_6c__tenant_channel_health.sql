BEGIN;

CREATE TABLE IF NOT EXISTS tenant_channel_health (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    channel_account_id uuid NOT NULL,
    channel varchar(50) NOT NULL,
    state varchar(20) NOT NULL DEFAULT 'closed',
    failure_count integer NOT NULL DEFAULT 0,
    last_failure_at timestamptz,
    next_retry_at timestamptz,
    last_error_code varchar(100),
    last_error_message text,
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, channel_account_id, channel)
);

CREATE INDEX IF NOT EXISTS ix_tch_state_retry
ON tenant_channel_health (state, next_retry_at);

COMMIT;
