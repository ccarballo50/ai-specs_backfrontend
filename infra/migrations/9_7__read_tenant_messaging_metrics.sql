BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_tenant_messaging_metrics AS

SELECT

    s.tenant_id,

    s.success_count,
    s.failed_count,
    s.total_events,

    CASE
        WHEN s.total_events > 0
        THEN (s.success_count::numeric / s.total_events)
        ELSE 0
    END AS success_rate,

    b.pending_messages AS backlog_messages,

    r.retry_ready AS retry_queue

FROM public.obs_delivery_success_rate_24h s

LEFT JOIN public.obs_delivery_backlog_by_tenant b
       ON b.tenant_id = s.tenant_id

LEFT JOIN public.obs_delivery_retry_queue r
       ON r.tenant_id = s.tenant_id;

COMMIT;
