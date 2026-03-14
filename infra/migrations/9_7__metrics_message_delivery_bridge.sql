BEGIN;

CREATE OR REPLACE VIEW core_metrics.read_message_delivery_metrics AS

SELECT

    v.tenant_id,

    v.messages_last_24h,

    s.success_rate_24h,

    b.backlog_size,

    r.retry_queue_size

FROM public.obs_tenant_message_volume_24h v

LEFT JOIN public.obs_delivery_success_rate_24h s
       ON s.tenant_id = v.tenant_id

LEFT JOIN public.obs_delivery_backlog_by_tenant b
       ON b.tenant_id = v.tenant_id

LEFT JOIN public.obs_delivery_retry_queue r
       ON r.tenant_id = v.tenant_id;

COMMIT;
