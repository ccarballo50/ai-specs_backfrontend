import axios from "axios";
import pg from "pg";
import dotenv from "dotenv";

dotenv.config();

const { Pool } = pg;

/**
 * DB config
 */
const pool = new Pool({
  host: process.env.DB_HOST || "postgres",
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  port: Number(process.env.DB_PORT || 5432),
});

const TOKEN = process.env.WHATSAPP_PERMANENT_TOKEN;
const PHONE_ID = process.env.WHATSAPP_PHONE_NUMBER_ID;
const GRAPH_BASE =
  process.env.WHATSAPP_GRAPH_BASE_URL || "https://graph.facebook.com/v18.0";

/**
 * Runtime constants
 */
const MAX_RETRIES = Number(process.env.PROVIDER_MAX_RETRIES || 5);
const POLL_INTERVAL_MS = Number(process.env.PROVIDER_POLL_MS || 2000);
const SENDING_TIMEOUT_SECONDS = Number(
  process.env.SENDING_TIMEOUT_SECONDS || 120,
);
// 8F_6C — Persistent Circuit Breaker (CORE CENTRAL binding)
const CB_FAILURE_THRESHOLD = 3; // N
const CB_FAILURE_WINDOW_SECONDS = 60; // consecutive window
const CB_COOLDOWN_BASE_SECONDS = 120; // base cooldown
const CB_COOLDOWN_CAP_SECONDS = 900; // 15 min cap
const CB_CHANNEL = "whatsapp"; // hardcoded per worker

/**
 * Helpers
 */
function nowMs() {
  return Date.now();
}

function computeBackoffMs(attemptCount) {
  const n = Math.min(Math.max(attemptCount, 1), 10);
  const base = Math.pow(2, n) * 1000;
  const jitter = Math.floor(Math.random() * 1000);
  return base + jitter;
}

async function scheduleRetry(deliveryId, attemptCount, code, message) {
  const delayMs = computeBackoffMs(attemptCount);

  await pool.query(
    `UPDATE message_delivery
   SET status='pending',
       last_error_code=$1,
       last_error_message=$2,
       next_attempt_at = now() + ($3::int * interval '1 millisecond')
   WHERE id=$4`,
    [code, message, delayMs, deliveryId],
  );

  console.log("provider.retry_scheduled", {
    deliveryId,
    attemptCount,
    delayMs,
    code,
  });
}

async function recordBreakerRetryableFailure(
  tenantId,
  channelAccountId,
  code,
  message,
) {
  await pool.query(
    `
    WITH locked AS (
      SELECT *
      FROM tenant_channel_health
      WHERE tenant_id = $1
        AND channel_account_id = $2
        AND channel = $3
      FOR UPDATE
    ),
    calc AS (
      SELECT
        l.*,
        CASE
          WHEN l.last_failure_at IS NOT NULL
          AND l.last_failure_at >= (now() - interval '${CB_FAILURE_WINDOW_SECONDS} seconds')
            THEN l.failure_count + 1
          ELSE 1
        END AS new_failure_count
      FROM locked l
    ),
    nexts AS (
      SELECT
        c.*,
        LEAST(
          ${CB_COOLDOWN_CAP_SECONDS},
          ${CB_COOLDOWN_BASE_SECONDS} * POWER(2, GREATEST(c.new_failure_count - 1, 0))
        )::int AS cooldown_seconds
      FROM calc c
    )
    UPDATE tenant_channel_health h
    SET
      state = CASE
        WHEN n.state = 'half_open' THEN 'open'
        WHEN n.new_failure_count >= ${CB_FAILURE_THRESHOLD} THEN 'open'
        ELSE h.state
      END,
      failure_count = n.new_failure_count,
      last_failure_at = now(),
      next_retry_at = CASE
        WHEN (n.state = 'half_open')
          OR (n.new_failure_count >= ${CB_FAILURE_THRESHOLD})
          THEN now() + make_interval(secs => n.cooldown_seconds)
        ELSE h.next_retry_at
      END,
      last_error_code = $4,
      last_error_message = $5,
      half_open_inflight = FALSE,
      updated_at = now()
    FROM nexts n
    WHERE h.id = n.id;
    `,
    [
      tenantId,
      channelAccountId,
      CB_CHANNEL,
      String(code || ""),
      message || null,
    ],
  );
}

/**
 * Main loop
 */
async function processOne() {
  const client = await pool.connect();
  let delivery = null;

  try {
    await client.query("BEGIN");

    const claim = await client.query(`
      WITH candidate AS (
        SELECT
          d.id AS delivery_id,
          d.tenant_id,
          d.channel_account_id
        FROM message_delivery d
        WHERE d.status='pending'
          AND (d.next_attempt_at IS NULL OR d.next_attempt_at <= now())
        ORDER BY d.next_attempt_at NULLS FIRST
        FOR UPDATE SKIP LOCKED
        LIMIT 1
      ),

      ensure_health AS (
        INSERT INTO tenant_channel_health (
          tenant_id,
          channel_account_id,
          channel,
          state,
          failure_count,
          last_failure_at,
          next_retry_at,
          updated_at,
          half_open_inflight
        )
        SELECT
          c.tenant_id,
          c.channel_account_id,
          'whatsapp',
          'closed',
          0,
          NULL,
          NULL,
          now(),
          FALSE
        FROM candidate c
        ON CONFLICT (tenant_id, channel_account_id, channel) DO NOTHING
      ),

      health_locked AS (
        SELECT h.*
        FROM tenant_channel_health h
        JOIN candidate c
          ON c.tenant_id = h.tenant_id
        AND c.channel_account_id = h.channel_account_id
        WHERE h.channel = 'whatsapp'
        FOR UPDATE OF h
      ),

      transition AS (
        UPDATE tenant_channel_health h
        SET
          state = CASE
            WHEN h.state = 'open'
            AND (h.next_retry_at IS NULL OR h.next_retry_at <= now())
              THEN 'half_open'
            ELSE h.state
          END,
          updated_at = now()
        FROM health_locked hl
        WHERE h.tenant_id = hl.tenant_id
          AND h.channel_account_id = hl.channel_account_id
          AND h.channel = 'whatsapp'
        RETURNING h.*
      ),

      gate AS (
        SELECT
          t.*,
          CASE
            WHEN t.state = 'closed' THEN TRUE
            WHEN t.state = 'open'
            AND t.next_retry_at IS NOT NULL
            AND t.next_retry_at > now()
              THEN FALSE
            WHEN t.state = 'half_open'
            AND t.half_open_inflight = FALSE
              THEN TRUE
            ELSE FALSE
          END AS allow_send
        FROM transition t
      ),

      mark_inflight AS (
        UPDATE tenant_channel_health h
        SET
          half_open_inflight = TRUE,
          updated_at = now()
        FROM gate g
        WHERE h.tenant_id = g.tenant_id
          AND h.channel_account_id = g.channel_account_id
          AND h.channel = 'whatsapp'
          AND g.state = 'half_open'
          AND g.allow_send = TRUE
          AND g.half_open_inflight = FALSE
        RETURNING 1
      ),

      upd AS (
        UPDATE message_delivery d
        SET
          status = 'sending',
          sending_started_at = now(),
          attempt_count = d.attempt_count + 1,
          last_attempt_at = now(),
          next_attempt_at = NULL,
          last_error_code = NULL,
          last_error_message = NULL
        FROM candidate c
        JOIN gate g
          ON g.tenant_id = c.tenant_id
        AND g.channel_account_id = c.channel_account_id
        WHERE d.id = c.delivery_id
          AND g.allow_send = TRUE
          AND (
            g.state <> 'half_open'
            OR EXISTS (SELECT 1 FROM mark_inflight)
          )
        RETURNING d.*
      )

      SELECT * FROM upd;
    `);

    if (claim.rowCount === 0) {
      await client.query("COMMIT");
      return;
    }

    delivery = claim.rows[0];
    console.log("CLAIM RESULT:", delivery.status);

    if (delivery.status === "pending") {
      await client.query("COMMIT");
      return;
    }

    // Ensure breaker row exists (idempotent)
    await client.query(
      `
      INSERT INTO tenant_channel_health (
        tenant_id,
        channel_account_id,
        channel
      )
      VALUES ($1, $2, $3)
      ON CONFLICT (tenant_id, channel_account_id, channel) DO NOTHING;
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
    );

    // Transition OPEN → HALF_OPEN if cooldown expired
    await client.query(
      `
      UPDATE tenant_channel_health
      SET state = 'half_open',
          updated_at = now()
      WHERE tenant_id = $1
        AND channel_account_id = $2
        AND channel = $3
        AND state = 'open'
        AND next_retry_at IS NOT NULL
        AND next_retry_at <= now();
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
    );

    if (delivery.attempt_count > MAX_RETRIES) {
      await client.query(
        `UPDATE message_delivery
         SET status='failed',
             last_error_code='max_retries',
             last_error_message='Max retries exceeded'
         WHERE id=$1`,
        [delivery.id],
      );
      await client.query("COMMIT");
      return;
    }

    const msgRes = await client.query(
      `
      SELECT m.content,
             c.external_user_identifier AS recipient
      FROM message m
      JOIN conversation c ON m.conversation_id = c.id
      WHERE m.id = $1
      `,
      [delivery.message_id],
    );

    if (msgRes.rowCount === 0) {
      await client.query(
        `UPDATE message_delivery
         SET status='failed',
             last_error_code='message_not_found',
             last_error_message='Message not found for delivery'
         WHERE id=$1`,
        [delivery.id],
      );
      await client.query("COMMIT");
      return;
    }

    const { content, recipient } = msgRes.rows[0];

    // 8F_6D — Consent + Paused gating
    const gatingRes = await client.query(
      `
      SELECT CASE WHEN cl.consent_given IS TRUE THEN 1 ELSE 0 END AS consent_granted,
            CASE WHEN cl.messaging_paused IS TRUE THEN 1 ELSE 0 END AS messaging_paused_flag,
            cl.id AS client_id
      FROM message m
      JOIN conversation c ON m.conversation_id = c.id
      LEFT JOIN client cl ON c.client_id = cl.id
      WHERE m.id = $1
      `,
      [delivery.message_id],
    );

    const row = gatingRes.rows?.[0];

    // If we cannot resolve client row, block safely (deny-by-default)
    if (!row || !row.client_id) {
      await client.query(
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='CLIENT_NOT_RESOLVED',
            last_error_message='Cannot resolve client for consent gating'
        WHERE id=$1`,
        [delivery.id],
      );

      await client.query(
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1, NULL,
                'message.outbound.blocked.client_unresolved',
                json_build_object('delivery_id',$2),
                now())`,
        [delivery.tenant_id, delivery.id],
      );

      await client.query("COMMIT");
      return;
    }

    const { consent_granted, messaging_paused_flag, client_id } = row;

    if (consent_granted !== 1) {
      await client.query(
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='CONSENT_MISSING',
            last_error_message='Consent not granted'
        WHERE id=$1`,
        [delivery.id],
      );

      await client.query(
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1, $2,
                'message.outbound.blocked.consent',
                json_build_object('delivery_id',$3),
                now())`,
        [delivery.tenant_id, client_id, delivery.id],
      );

      await client.query("COMMIT");
      return;
    }

    if (messaging_paused_flag === 1) {
      await client.query(
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='PAUSED_BY_STOP',
            last_error_message='Messaging paused by STOP'
        WHERE id=$1`,
        [delivery.id],
      );

      await client.query(
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1, $2,
                'message.outbound.blocked.paused',
                json_build_object('delivery_id',$3),
                now())`,
        [delivery.tenant_id, client_id, delivery.id],
      );

      await client.query("COMMIT");
      return;
    }

    if (!recipient || String(recipient).trim() === "") {
      await client.query(
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='missing_recipient',
            last_error_message='conversation.external_user_identifier is empty'
        WHERE id=$1`,
        [delivery.id],
      );
      await client.query("COMMIT");
      return;
    }

    const url = `${GRAPH_BASE}/${PHONE_ID}/messages`;

    const t0 = nowMs();
    const response = await axios.post(
      url,
      {
        messaging_product: "whatsapp",
        to: String(recipient),
        type: "text",
        text: { body: content || "" },
      },
      {
        headers: {
          Authorization: `Bearer ${TOKEN}`,
          "Content-Type": "application/json",
        },
        timeout: 10000,
      },
    );
    const latencyMs = nowMs() - t0;

    const providerId = response?.data?.messages?.[0]?.id;
    if (!providerId) {
      await client.query("ROLLBACK");
      await scheduleRetry(
        delivery.id,
        delivery.attempt_count,
        "provider_no_id",
        "Meta response missing messages[0].id",
      );
      return;
    }

    await client.query(
      `UPDATE message_delivery
       SET status='sent',
           provider_message_id=$1,
           next_attempt_at=NULL
       WHERE id=$2
         AND status='sending'`,
      [providerId, delivery.id],
    );

    // Breaker reset on success (2xx)
    await client.query(
      `
      UPDATE tenant_channel_health
      SET state = 'closed',
          failure_count = 0,
          last_failure_at = NULL,
          next_retry_at = NULL,
          last_error_code = NULL,
          last_error_message = NULL,
          half_open_inflight = FALSE,
          updated_at = now()
      WHERE tenant_id = $1
        AND channel_account_id = $2
        AND channel = $3;
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
    );

    await client.query("COMMIT");

    console.log("provider_latency_ms", latencyMs);
    console.log("Message sent:", providerId);
  } catch (err) {
    console.error("FULL ERROR:", err);
    try {
      await client.query("ROLLBACK");
    } catch (_) {}

    if (!delivery) {
      console.error("provider.error_no_delivery", err?.message || err);
      return;
    }

    if (err.response) {
      const httpStatus = err.response.status;
      const errorJson = JSON.stringify(err.response.data);

      if (httpStatus >= 400 && httpStatus < 500 && httpStatus !== 429) {
        // IMPORTANT: do NOT open breaker for non-retryable 4xx (except 429),
        // but always release half_open_inflight to avoid deadlock in half_open.
        await pool.query(
          `
          UPDATE tenant_channel_health
          SET half_open_inflight = FALSE,
              updated_at = now()
          WHERE tenant_id = $1
            AND channel_account_id = $2
            AND channel = $3;
          `,
          [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
        );

        await pool.query(
          `UPDATE message_delivery
          SET status='failed',
              last_error_code=$1,
              last_error_message=$2
          WHERE id=$3`,
          [String(httpStatus), errorJson, delivery.id],
        );
        return;
      }

      await recordBreakerRetryableFailure(
        delivery.tenant_id,
        delivery.channel_account_id,
        String(httpStatus),
        errorJson,
      );

      await scheduleRetry(
        delivery.id,
        delivery.attempt_count,
        String(httpStatus),
        errorJson,
      );
      return;
    }

    await recordBreakerRetryableFailure(
      delivery.tenant_id,
      delivery.channel_account_id,
      "network_error",
      err?.message || "network_error",
    );

    await scheduleRetry(
      delivery.id,
      delivery.attempt_count,
      "network_error",
      err?.message || "network_error",
    );
  } finally {
    client.release();
  }
}

async function reapStuck() {
  await pool.query(
    `
    UPDATE message_delivery
    SET status='pending',
        last_error_code='reaper',
        last_error_message='Reaped stuck sending',
        last_attempt_at=now(),
        next_attempt_at=now()
    WHERE status='sending'
      AND sending_started_at < (now() - ($1 || ' seconds')::interval)
      AND attempt_count < $2
    `,
    [`${SENDING_TIMEOUT_SECONDS} seconds`, MAX_RETRIES],
  );

  await pool.query(
    `
    UPDATE message_delivery
    SET status='failed',
        last_error_code='reaper_max_retries',
        last_error_message='Stuck sending and max retries exceeded'
    WHERE status='sending'
      AND sending_started_at < (now() - ($1 || ' seconds')::interval)
      AND attempt_count >= $2
    `,
    [`${SENDING_TIMEOUT_SECONDS} seconds`, MAX_RETRIES],
  );
}

setInterval(() => {
  processOne().catch((e) =>
    console.error("processOne.loop_error", e?.message || e),
  );
}, POLL_INTERVAL_MS);

setInterval(() => {
  reapStuck().catch((e) =>
    console.error("reapStuck.loop_error", e?.message || e),
  );
}, 60000);
console.log('WORKER BOOT OK');
