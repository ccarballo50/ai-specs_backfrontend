-- =====================================================
-- FASE 8F_2 — Client Idempotency Enforcement
-- =====================================================

CREATE UNIQUE INDEX IF NOT EXISTS uq_client_tenant_external
ON client (tenant_id, external_id);
