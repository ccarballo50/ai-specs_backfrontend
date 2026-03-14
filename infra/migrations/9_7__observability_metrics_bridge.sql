BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_tenant_messaging_metrics AS

SELECT

    v.tenant_id,

    v.messages_total,
    v.sent,
    v.delivered,
    v.failed,

    h.pending_messages,
    h.sending_messages,
    h.success_24h,
    h.failed_24h,

    h.circuit_breaker_state,

    CASE
        WHEN (h.success_24h + h.failed_24h) > 0
        THEN h.success_24h::numeric / (h.success_24h + h.failed_24h)
        ELSE 0
    END AS delivery_success_rate_24h,

    CASE
        WHEN (h.success_24h + h.failed_24h) > 0
        THEN h.failed_24h::numeric / (h.success_24h + h.failed_24h)
        ELSE 0
    END AS delivery_failure_rate_24h

FROM public.obs_tenant_message_volume_24h v

LEFT JOIN public.obs_tenant_delivery_health h
       ON h.tenant_id = v.tenant_id;

COMMIT;
