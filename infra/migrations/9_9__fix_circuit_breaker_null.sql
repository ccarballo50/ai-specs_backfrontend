BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_tenant_dashboard_v1 AS

SELECT

    e.tenant_id,

    -- engagement metrics
    e.clients_total,
    e.clients_with_consent,
    e.clients_paused,
    e.clients_with_profile,
    e.clients_active_7d,
    e.engagement_rate_7d,

    -- messaging metrics
    COALESCE(m.messages_total,0) AS messages_total,
    COALESCE(m.sent,0) AS sent,
    COALESCE(m.delivered,0) AS delivered,
    COALESCE(m.failed,0) AS failed,

    COALESCE(m.pending_messages,0) AS pending_messages,
    COALESCE(m.sending_messages,0) AS sending_messages,

    COALESCE(m.success_24h,0) AS success_24h,
    COALESCE(m.failed_24h,0) AS failed_24h,

    COALESCE(m.delivery_success_rate_24h,0) AS delivery_success_rate_24h,
    COALESCE(m.delivery_failure_rate_24h,0) AS delivery_failure_rate_24h,

    -- system health
    COALESCE(m.circuit_breaker_state,'closed') AS circuit_breaker_state,

    CASE
        WHEN COALESCE(m.circuit_breaker_state,'closed') = 'open'
            THEN 'degraded'
        WHEN COALESCE(m.delivery_failure_rate_24h,0) > 0.2
            THEN 'warning'
        ELSE 'healthy'
    END AS tenant_health_status

FROM core_metrics.vertical_dashboard_summary e

LEFT JOIN core_metrics.read_tenant_messaging_metrics m
       ON m.tenant_id = e.tenant_id;

COMMIT;
