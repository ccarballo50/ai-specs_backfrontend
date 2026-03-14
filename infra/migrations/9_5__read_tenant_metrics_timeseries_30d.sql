BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_tenant_metrics_timeseries_30d AS
SELECT
  snapshot_date,
  tenant_id,

  clients_total,
  clients_with_consent,
  clients_paused,
  clients_with_profile,
  clients_active_7d,
  engagement_rate_7d

FROM core_metrics.tenant_metrics_timeseries
WHERE snapshot_date >= CURRENT_DATE - INTERVAL '30 days'
ORDER BY tenant_id, snapshot_date;

COMMIT;
