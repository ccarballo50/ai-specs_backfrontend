CREATE SCHEMA IF NOT EXISTS customer_dashboard;

CREATE OR REPLACE VIEW customer_dashboard.v_interaccion_resumen AS
SELECT
  COUNT(*) FILTER (
    WHERE md.status = 'sent'
      AND md.created_at >= date_trunc('day', now())
  ) AS interacciones_hoy,

  COUNT(*) FILTER (
    WHERE md.status = 'sent'
  ) AS interacciones_totales,

  COUNT(DISTINCT conv.external_user_identifier) FILTER (
    WHERE md.status = 'sent'
      AND conv.external_user_identifier IS NOT NULL
      AND conv.external_user_identifier <> ''
  ) AS usuarios_contactados,

  ROUND(AVG(
    EXTRACT(EPOCH FROM (md.last_attempt_at - md.created_at)) * 1000
  ) FILTER (
    WHERE md.status = 'sent'
      AND md.last_attempt_at IS NOT NULL
      AND md.created_at IS NOT NULL
  )) AS tiempo_medio_envio_ms

FROM message_delivery md
JOIN message m
  ON m.id = md.message_id
JOIN conversation conv
  ON conv.id = m.conversation_id;
