-- 8F_6D — Consentimiento + STOP (Legal gating mínimo)
-- CORE SAAS PLATFORM
-- Additive only
-- No rompe contratos públicos
-- Multi-tenant safe

BEGIN;

-- 1️⃣ Consentimiento explícito

ALTER TABLE public.client
ADD COLUMN IF NOT EXISTS consent_given BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE public.client
ADD COLUMN IF NOT EXISTS consent_at TIMESTAMPTZ NULL;

-- 2️⃣ Pausa de mensajería (STOP / BAJA)

ALTER TABLE public.client
ADD COLUMN IF NOT EXISTS messaging_paused BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE public.client
ADD COLUMN IF NOT EXISTS paused_at TIMESTAMPTZ NULL;

-- 3️⃣ Índice parcial operativo outbound

CREATE INDEX IF NOT EXISTS ix_client_messaging_active
ON public.client (tenant_id)
WHERE consent_given = TRUE
  AND messaging_paused = FALSE;

COMMIT;
