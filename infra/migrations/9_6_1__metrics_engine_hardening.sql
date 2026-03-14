BEGIN;

-- =========================================================
-- 1) Índices operativos (timeseries)
-- =========================================================
-- Acelera dashboards por tenant y rango de fechas
CREATE INDEX IF NOT EXISTS idx_core_metrics_timeseries_tenant_date
ON core_metrics.tenant_metrics_timeseries (tenant_id, snapshot_date);

-- Opcional (si luego filtramos solo por fecha)
CREATE INDEX IF NOT EXISTS idx_core_metrics_timeseries_snapshot_date
ON core_metrics.tenant_metrics_timeseries (snapshot_date);

-- =========================================================
-- 2) Permisos (deny-by-default; solo lectura al wrapper)
-- =========================================================
-- Schema: ya tiene USAGE, pero lo aseguramos
GRANT USAGE ON SCHEMA core_metrics TO core_wrapper_rw;

-- Tabla histórica
GRANT SELECT ON core_metrics.tenant_metrics_timeseries TO core_wrapper_rw;

-- Materialized view (se trata como relation para SELECT)
GRANT SELECT ON core_metrics.vertical_dashboard_summary TO core_wrapper_rw;

-- Views (para consumo directo del wrapper; no cuesta nada otorgarlo explícito)
GRANT SELECT ON core_metrics.read_client_base TO core_wrapper_rw;
GRANT SELECT ON core_metrics.read_tenant_metrics_timeseries_30d TO core_wrapper_rw;

-- =========================================================
-- 3) Default privileges (solo en core_metrics)
-- =========================================================
-- Para que futuras tablas/mviews del schema sean SELECTeables por el wrapper
-- sin abrir permisos del dominio (public.*)
ALTER DEFAULT PRIVILEGES IN SCHEMA core_metrics
GRANT SELECT ON TABLES TO core_wrapper_rw;

COMMIT;
