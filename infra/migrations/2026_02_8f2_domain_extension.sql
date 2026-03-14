-- =====================================================
-- FASE 8F_2 — Domain Extension for Inbound Integration
-- CORE SAAS PLATFORM
-- Idempotent migration
-- =====================================================

-- ==============================
-- 1️⃣ Extend conversation
-- ==============================

ALTER TABLE conversation
ADD COLUMN IF NOT EXISTS channel VARCHAR(50);

ALTER TABLE conversation
ADD COLUMN IF NOT EXISTS external_user_identifier VARCHAR(255);

ALTER TABLE conversation
ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT now();

ALTER TABLE conversation
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now();

CREATE INDEX IF NOT EXISTS idx_conversation_tenant_channel_user
ON conversation (tenant_id, channel, external_user_identifier);


-- ==============================
-- 2️⃣ Extend message
-- ==============================

ALTER TABLE message
ADD COLUMN IF NOT EXISTS provider VARCHAR(50);

ALTER TABLE message
ADD COLUMN IF NOT EXISTS provider_message_id VARCHAR(255);

ALTER TABLE message
ADD COLUMN IF NOT EXISTS content_type VARCHAR(50) DEFAULT 'text';

ALTER TABLE message
ADD COLUMN IF NOT EXISTS correlation_id VARCHAR(100);

-- Unique inbound idempotency
CREATE UNIQUE INDEX IF NOT EXISTS uq_message_provider_inbound
ON message (tenant_id, provider, provider_message_id)
WHERE direction = 'inbound';


-- ==============================
-- 3️⃣ Activity correlation alignment
-- ==============================

-- Only extend if needed (keep UUID but allow varchar in inbound)
-- We will not modify type now to avoid breaking existing data


-- =====================================================
-- END MIGRATION
-- =====================================================
