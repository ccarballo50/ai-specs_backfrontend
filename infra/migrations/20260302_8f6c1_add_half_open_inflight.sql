BEGIN;

ALTER TABLE tenant_channel_health
  ADD COLUMN half_open_inflight BOOLEAN NOT NULL DEFAULT FALSE;

COMMIT;
