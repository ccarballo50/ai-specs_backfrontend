/* =========================================================
   CORE SAAS PLATFORM
   FASE 9 — Business Dashboard + Metrics Layer
   Migration: 9_10__dashboard_business_views.sql
   ========================================================= */

/* =========================================================
   1. SCHEMAS
   ========================================================= */

CREATE SCHEMA IF NOT EXISTS core_dashboard;
CREATE SCHEMA IF NOT EXISTS core_metrics;


/* =========================================================
   2. DAILY SNAPSHOTS TABLE
   Guarda métricas agregadas por día para gráficos históricos
   ========================================================= */

CREATE TABLE IF NOT EXISTS core_metrics.daily_snapshots (
    snapshot_date DATE PRIMARY KEY,
    messages_sent INTEGER,
    clients_contacted INTEGER,
    delivery_success_rate NUMERIC(5,2),
    delivery_failures INTEGER,
    inbound_responses INTEGER,
    created_at TIMESTAMP DEFAULT NOW()
);


/* =========================================================
   3. LIMPIEZA SEGURA DE VIEWS
   Para poder reejecutar la migration sin errores
   ========================================================= */

DROP VIEW IF EXISTS core_dashboard.activity_summary CASCADE;
DROP VIEW IF EXISTS core_dashboard.reliability_summary CASCADE;
DROP VIEW IF EXISTS core_dashboard.recent_activity CASCADE;
DROP VIEW IF EXISTS core_dashboard.impact_summary CASCADE;
DROP VIEW IF EXISTS core_dashboard.client_engagement CASCADE;
DROP VIEW IF EXISTS core_dashboard.messages_timeseries_30d CASCADE;
DROP VIEW IF EXISTS core_dashboard.channel_health CASCADE;


/* =========================================================
   4. DASHBOARD — ACTIVITY SUMMARY
   Uso del sistema
   ========================================================= */

CREATE VIEW core_dashboard.activity_summary AS
SELECT
    DATE_TRUNC('day', NOW()) AS snapshot_date,

    COUNT(*) FILTER (
        WHERE md.status = 'sent'
          AND md.created_at >= DATE_TRUNC('day', NOW())
    ) AS messages_today,

    COUNT(*) FILTER (
        WHERE md.status = 'sent'
          AND md.created_at >= DATE_TRUNC('month', NOW())
    ) AS messages_month,

    COUNT(DISTINCT c.client_id) FILTER (
        WHERE md.created_at >= DATE_TRUNC('day', NOW())
    ) AS clients_contacted_today,

    COUNT(DISTINCT c.client_id) FILTER (
        WHERE md.created_at >= DATE_TRUNC('month', NOW())
    ) AS clients_contacted_month

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id;


/* =========================================================
   5. DASHBOARD — RELIABILITY SUMMARY
   Fiabilidad del sistema
   ========================================================= */

CREATE VIEW core_dashboard.reliability_summary AS
SELECT
    COUNT(*) FILTER (WHERE status = 'sent') AS delivered,
    COUNT(*) FILTER (WHERE status = 'failed') AS failed,
    COUNT(*) FILTER (WHERE status = 'pending') AS pending,

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE status = 'sent')
        / NULLIF(COUNT(*), 0),
        2
    ) AS success_rate

FROM message_delivery;


/* =========================================================
   6. DASHBOARD — RECENT ACTIVITY
   Timeline para frontend/demo
   ========================================================= */

CREATE VIEW core_dashboard.recent_activity AS
SELECT
    md.created_at,
    c.client_id,
    md.status,
    md.channel_account_id,
    md.message_id

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id

ORDER BY md.created_at DESC
LIMIT 50;


/* =========================================================
   7. DASHBOARD — IMPACT SUMMARY
   Métricas de impacto de negocio
   ========================================================= */

CREATE VIEW core_dashboard.impact_summary AS
SELECT
    COUNT(DISTINCT c.client_id) AS total_clients_reached,

    COUNT(*) FILTER (WHERE md.status = 'sent') AS messages_delivered,

    COUNT(*) FILTER (WHERE md.status = 'failed') AS delivery_failures,

    COUNT(*) FILTER (
        WHERE md.status = 'sent'
          AND md.created_at >= NOW() - INTERVAL '30 days'
    ) AS messages_last_30_days

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id;


/* =========================================================
   8. DASHBOARD — CLIENT ENGAGEMENT
   Respuestas inbound por día
   ========================================================= */

CREATE VIEW core_dashboard.client_engagement AS
SELECT
    DATE_TRUNC('day', received_at) AS response_day,
    COUNT(*) AS total_responses
FROM inbound_event
GROUP BY response_day
ORDER BY response_day DESC;


/* =========================================================
   9. DASHBOARD — TIMESERIES 30D
   Para gráficos históricos
   ========================================================= */

CREATE VIEW core_dashboard.messages_timeseries_30d AS
SELECT
    DATE_TRUNC('day', md.created_at) AS day,

    COUNT(*) FILTER (WHERE md.status = 'sent') AS messages_sent,

    COUNT(DISTINCT c.client_id) AS clients_contacted

FROM message_delivery md
JOIN message m
    ON md.message_id = m.id
JOIN conversation c
    ON m.conversation_id = c.id

WHERE md.created_at >= NOW() - INTERVAL '30 days'

GROUP BY day
ORDER BY day;


/* =========================================================
   10. DASHBOARD — CHANNEL HEALTH
   Estado del canal/proveedor
   ========================================================= */

CREATE VIEW core_dashboard.channel_health AS
SELECT
    tenant_id,
    channel_account_id,
    channel,
    state,
    failure_count,
    next_retry_at,
    updated_at,
    half_open_inflight,
    allow_send
FROM tenant_channel_health;


/* =========================================================
   11. COMENTARIOS OPCIONALES
   ========================================================= */

COMMENT ON SCHEMA core_dashboard IS 'Business dashboard views for CORE SaaS Platform';
COMMENT ON SCHEMA core_metrics IS 'Historical aggregated metrics for CORE SaaS Platform';

COMMENT ON TABLE core_metrics.daily_snapshots IS 'Daily aggregated KPI snapshots for dashboard history';

COMMENT ON VIEW core_dashboard.activity_summary IS 'High-level activity KPIs for dashboard';
COMMENT ON VIEW core_dashboard.reliability_summary IS 'Delivery reliability KPIs';
COMMENT ON VIEW core_dashboard.recent_activity IS 'Recent message delivery activity timeline';
COMMENT ON VIEW core_dashboard.impact_summary IS 'Business impact KPIs derived from messaging';
COMMENT ON VIEW core_dashboard.client_engagement IS 'Inbound engagement by day';
COMMENT ON VIEW core_dashboard.messages_timeseries_30d IS '30-day messaging timeseries for charts';
COMMENT ON VIEW core_dashboard.channel_health IS 'Channel health and breaker state by tenant/channel';


/* =========================================================
   END MIGRATION
   ========================================================= */