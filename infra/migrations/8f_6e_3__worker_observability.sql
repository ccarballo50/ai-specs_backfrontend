-- 8F_6E.3 — Worker Observability
-- Detecta actividad y bloqueo del worker outbound

CREATE OR REPLACE VIEW obs_worker_activity AS
SELECT

    COUNT(*) FILTER (WHERE status='pending') AS messages_pending,

    COUNT(*) FILTER (WHERE status='sending') AS messages_sending,

    COUNT(*) FILTER (
        WHERE status='sending'
        AND last_attempt_at < now() - interval '5 minutes'
    ) AS messages_stuck,

    MAX(last_attempt_at) AS last_worker_activity

FROM message_delivery;
