BEGIN;

CREATE SCHEMA IF NOT EXISTS core_metrics;

CREATE TABLE IF NOT EXISTS core_metrics.daily_snapshots (
    tenant_id uuid NOT NULL,
    snapshot_date date NOT NULL,

    -- activity
    messages_created integer NOT NULL DEFAULT 0,
    messages_claimed integer NOT NULL DEFAULT 0,
    messages_sent integer NOT NULL DEFAULT 0,
    messages_delivered integer NOT NULL DEFAULT 0,
    messages_failed integer NOT NULL DEFAULT 0,
    inbound_messages integer NOT NULL DEFAULT 0,
    active_conversations integer NOT NULL DEFAULT 0,
    clients_contacted integer NOT NULL DEFAULT 0,
    responding_clients integer NOT NULL DEFAULT 0,

    -- reliability
    pending_deliveries_eod integer NOT NULL DEFAULT 0,
    retry_deliveries integer NOT NULL DEFAULT 0,
    retry_rate numeric(8,4) NOT NULL DEFAULT 0,
    delivery_success_rate numeric(8,4) NOT NULL DEFAULT 0,
    delivery_failure_rate numeric(8,4) NOT NULL DEFAULT 0,
    provider_latency_p50_ms integer,
    provider_latency_p95_ms integer,
    open_breakers integer NOT NULL DEFAULT 0,
    degraded_channels integer NOT NULL DEFAULT 0,

    -- engagement
    response_rate numeric(8,4) NOT NULL DEFAULT 0,
    engagement_rate numeric(8,4) NOT NULL DEFAULT 0,
    avg_responses_per_responding_client numeric(10,4) NOT NULL DEFAULT 0,

    -- growth base
    active_day boolean NOT NULL DEFAULT false,

    -- automation impact
    automation_handled_interactions integer NOT NULL DEFAULT 0,
    automated_outbound_messages integer NOT NULL DEFAULT 0,
    fallback_activations integer NOT NULL DEFAULT 0,
    retry_recoveries integer NOT NULL DEFAULT 0,
    automation_success_rate numeric(8,4) NOT NULL DEFAULT 0,

    -- executive score
    system_reliability_score numeric(8,2),

    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT daily_snapshots_pk PRIMARY KEY (tenant_id, snapshot_date)
);

CREATE INDEX IF NOT EXISTS idx_daily_snapshots_date
ON core_metrics.daily_snapshots (snapshot_date);

CREATE INDEX IF NOT EXISTS idx_daily_snapshots_tenant_date_desc
ON core_metrics.daily_snapshots (tenant_id, snapshot_date DESC);

CREATE OR REPLACE FUNCTION core_metrics.generate_daily_snapshot(p_snapshot_date date)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO core_metrics.daily_snapshots (
      tenant_id,
      snapshot_date,
      messages_created,
      messages_claimed,
      messages_sent,
      messages_delivered,
      messages_failed,
      inbound_messages,
      active_conversations,
      clients_contacted,
      responding_clients,
      pending_deliveries_eod,
      retry_deliveries,
      retry_rate,
      delivery_success_rate,
      delivery_failure_rate,
      provider_latency_p50_ms,
      provider_latency_p95_ms,
      open_breakers,
      degraded_channels,
      response_rate,
      engagement_rate,
      avg_responses_per_responding_client,
      active_day,
      automation_handled_interactions,
      automated_outbound_messages,
      fallback_activations,
      retry_recoveries,
      automation_success_rate,
      system_reliability_score,
      created_at,
      updated_at
  )
  WITH delivery_base AS (
      SELECT
          md.tenant_id,
          md.status,
          COALESCE(md.attempt_count, 0) AS attempt_count,
          md.created_at,
          md.sending_started_at,
          md.next_attempt_at,
          md.message_id
      FROM message_delivery md
      WHERE md.created_at >= p_snapshot_date
        AND md.created_at < (p_snapshot_date + INTERVAL '1 day')
  ),
  delivery_agg AS (
      SELECT
          tenant_id,
          COUNT(*) AS messages_created,
          COUNT(*) FILTER (WHERE status IN ('sending','sent','failed')) AS messages_claimed,
          COUNT(*) FILTER (WHERE status = 'sent') AS messages_sent,
          COUNT(*) FILTER (WHERE status = 'delivered') AS messages_delivered,
          COUNT(*) FILTER (WHERE status = 'failed') AS messages_failed,
          COUNT(*) FILTER (WHERE attempt_count > 1) AS retry_deliveries
      FROM delivery_base
      GROUP BY tenant_id
  ),
  contacted AS (
      SELECT
          md.tenant_id,
          COUNT(DISTINCT m.client_id) FILTER (WHERE md.status IN ('sent','delivered')) AS clients_contacted
      FROM message_delivery md
      JOIN message m ON m.id = md.message_id
      WHERE md.created_at >= p_snapshot_date
        AND md.created_at < (p_snapshot_date + INTERVAL '1 day')
      GROUP BY md.tenant_id
  ),
  inbound_agg AS (
      SELECT
          ie.tenant_id,
          COUNT(*) AS inbound_messages,
          COUNT(DISTINCT c.client_id) AS responding_clients
      FROM inbound_event ie
      LEFT JOIN conversation c ON c.id = ie.conversation_id
      WHERE ie.created_at >= p_snapshot_date
        AND ie.created_at < (p_snapshot_date + INTERVAL '1 day')
      GROUP BY ie.tenant_id
  ),
  conv_agg AS (
      SELECT
          x.tenant_id,
          COUNT(DISTINCT x.conversation_id) AS active_conversations
      FROM (
          SELECT m.tenant_id, m.conversation_id
          FROM message m
          WHERE m.created_at >= p_snapshot_date
            AND m.created_at < (p_snapshot_date + INTERVAL '1 day')

          UNION

          SELECT ie.tenant_id, ie.conversation_id
          FROM inbound_event ie
          WHERE ie.created_at >= p_snapshot_date
            AND ie.created_at < (p_snapshot_date + INTERVAL '1 day')
      ) x
      WHERE x.conversation_id IS NOT NULL
      GROUP BY x.tenant_id
  ),
  breaker_agg AS (
      SELECT
          tch.tenant_id,
          COUNT(*) FILTER (WHERE tch.state = 'open') AS open_breakers,
          COUNT(*) FILTER (WHERE tch.state <> 'closed') AS degraded_channels
      FROM tenant_channel_health tch
      GROUP BY tch.tenant_id
  ),
  pending_eod AS (
      SELECT
          md.tenant_id,
          COUNT(*) FILTER (WHERE md.status = 'pending') AS pending_deliveries_eod
      FROM message_delivery md
      WHERE md.created_at < (p_snapshot_date + INTERVAL '1 day')
      GROUP BY md.tenant_id
  ),
  all_tenants AS (
      SELECT tenant_id FROM delivery_agg
      UNION
      SELECT tenant_id FROM contacted
      UNION
      SELECT tenant_id FROM inbound_agg
      UNION
      SELECT tenant_id FROM conv_agg
      UNION
      SELECT tenant_id FROM breaker_agg
      UNION
      SELECT tenant_id FROM pending_eod
  )
  SELECT
      t.tenant_id,
      p_snapshot_date,

      COALESCE(d.messages_created, 0),
      COALESCE(d.messages_claimed, 0),
      COALESCE(d.messages_sent, 0),
      COALESCE(d.messages_delivered, 0),
      COALESCE(d.messages_failed, 0),
      COALESCE(i.inbound_messages, 0),
      COALESCE(ca.active_conversations, 0),
      COALESCE(ct.clients_contacted, 0),
      COALESCE(i.responding_clients, 0),

      COALESCE(pe.pending_deliveries_eod, 0),
      COALESCE(d.retry_deliveries, 0),

      CASE
          WHEN COALESCE(d.messages_claimed, 0) = 0 THEN 0
          ELSE ROUND(COALESCE(d.retry_deliveries, 0)::numeric / d.messages_claimed::numeric, 4)
      END,

      CASE
          WHEN (COALESCE(d.messages_sent, 0) + COALESCE(d.messages_delivered, 0) + COALESCE(d.messages_failed, 0)) = 0 THEN 0
          ELSE ROUND(
              (COALESCE(d.messages_sent, 0) + COALESCE(d.messages_delivered, 0))::numeric /
              (COALESCE(d.messages_sent, 0) + COALESCE(d.messages_delivered, 0) + COALESCE(d.messages_failed, 0))::numeric,
              4
          )
      END,

      CASE
          WHEN (COALESCE(d.messages_sent, 0) + COALESCE(d.messages_delivered, 0) + COALESCE(d.messages_failed, 0)) = 0 THEN 0
          ELSE ROUND(
              COALESCE(d.messages_failed, 0)::numeric /
              (COALESCE(d.messages_sent, 0) + COALESCE(d.messages_delivered, 0) + COALESCE(d.messages_failed, 0))::numeric,
              4
          )
      END,

      NULL,
      NULL,
      COALESCE(b.open_breakers, 0),
      COALESCE(b.degraded_channels, 0),

      CASE
          WHEN COALESCE(ct.clients_contacted, 0) = 0 THEN 0
          ELSE ROUND(COALESCE(i.responding_clients, 0)::numeric / ct.clients_contacted::numeric, 4)
      END,

      CASE
          WHEN COALESCE(ca.active_conversations, 0) = 0 THEN 0
          ELSE ROUND(COALESCE(i.inbound_messages, 0)::numeric / ca.active_conversations::numeric, 4)
      END,

      CASE
          WHEN COALESCE(i.responding_clients, 0) = 0 THEN 0
          ELSE ROUND(COALESCE(i.inbound_messages, 0)::numeric / i.responding_clients::numeric, 4)
      END,

      (
          COALESCE(d.messages_created, 0) > 0 OR
          COALESCE(i.inbound_messages, 0) > 0 OR
          COALESCE(ca.active_conversations, 0) > 0
      ),

      0,
      0,
      0,
      0,
      0,
      NULL,
      now(),
      now()
  FROM all_tenants t
  LEFT JOIN delivery_agg d ON d.tenant_id = t.tenant_id
  LEFT JOIN contacted ct ON ct.tenant_id = t.tenant_id
  LEFT JOIN inbound_agg i ON i.tenant_id = t.tenant_id
  LEFT JOIN conv_agg ca ON ca.tenant_id = t.tenant_id
  LEFT JOIN breaker_agg b ON b.tenant_id = t.tenant_id
  LEFT JOIN pending_eod pe ON pe.tenant_id = t.tenant_id
  ON CONFLICT (tenant_id, snapshot_date)
  DO UPDATE SET
      messages_created = EXCLUDED.messages_created,
      messages_claimed = EXCLUDED.messages_claimed,
      messages_sent = EXCLUDED.messages_sent,
      messages_delivered = EXCLUDED.messages_delivered,
      messages_failed = EXCLUDED.messages_failed,
      inbound_messages = EXCLUDED.inbound_messages,
      active_conversations = EXCLUDED.active_conversations,
      clients_contacted = EXCLUDED.clients_contacted,
      responding_clients = EXCLUDED.responding_clients,
      pending_deliveries_eod = EXCLUDED.pending_deliveries_eod,
      retry_deliveries = EXCLUDED.retry_deliveries,
      retry_rate = EXCLUDED.retry_rate,
      delivery_success_rate = EXCLUDED.delivery_success_rate,
      delivery_failure_rate = EXCLUDED.delivery_failure_rate,
      provider_latency_p50_ms = EXCLUDED.provider_latency_p50_ms,
      provider_latency_p95_ms = EXCLUDED.provider_latency_p95_ms,
      open_breakers = EXCLUDED.open_breakers,
      degraded_channels = EXCLUDED.degraded_channels,
      response_rate = EXCLUDED.response_rate,
      engagement_rate = EXCLUDED.engagement_rate,
      avg_responses_per_responding_client = EXCLUDED.avg_responses_per_responding_client,
      active_day = EXCLUDED.active_day,
      automation_handled_interactions = EXCLUDED.automation_handled_interactions,
      automated_outbound_messages = EXCLUDED.automated_outbound_messages,
      fallback_activations = EXCLUDED.fallback_activations,
      retry_recoveries = EXCLUDED.retry_recoveries,
      automation_success_rate = EXCLUDED.automation_success_rate,
      system_reliability_score = EXCLUDED.system_reliability_score,
      updated_at = now();
END;
$$;

COMMIT;
