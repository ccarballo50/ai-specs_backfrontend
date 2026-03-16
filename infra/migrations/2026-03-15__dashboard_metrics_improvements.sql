BEGIN;

-- =====================================================
-- 1. INDEX OPTIMIZADO PARA SERIES TEMPORALES
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_daily_snapshots_date
ON core_metrics.daily_snapshots(snapshot_date);



-- =====================================================
-- 2. UNIQUE CLIENTS CONTACTED
-- =====================================================

ALTER TABLE core_metrics.daily_snapshots
ADD COLUMN IF NOT EXISTS unique_clients_contacted integer NOT NULL DEFAULT 0;



-- =====================================================
-- 3. FAILURE BREAKDOWN
-- =====================================================

ALTER TABLE core_metrics.daily_snapshots
ADD COLUMN IF NOT EXISTS temporary_failures integer NOT NULL DEFAULT 0;

ALTER TABLE core_metrics.daily_snapshots
ADD COLUMN IF NOT EXISTS permanent_failures integer NOT NULL DEFAULT 0;



-- =====================================================
-- 4. FUTURE METRIC (PREPARADA)
-- =====================================================

ALTER TABLE core_metrics.daily_snapshots
ADD COLUMN IF NOT EXISTS delivery_latency_avg numeric(10,4);



COMMIT;
