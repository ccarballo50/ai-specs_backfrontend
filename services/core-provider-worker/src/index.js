import axios from "axios";
import pg from "pg";
import dotenv from "dotenv";

dotenv.config();

const { Pool } = pg;

/**
 * DB config
 */
const DB_HOST = process.env.DB_HOST || process.env.PGHOST || "postgres";
const DB_USER =
  process.env.DB_USER || process.env.PGUSER || process.env.POSTGRES_USER;
const DB_PASSWORD =
  process.env.DB_PASSWORD ||
  process.env.PGPASSWORD ||
  process.env.POSTGRES_PASSWORD;
const DB_NAME =
  process.env.DB_NAME || process.env.PGDATABASE || process.env.POSTGRES_DB;
const DB_PORT = Number(
  process.env.DB_PORT ||
    process.env.PGPORT ||
    process.env.POSTGRES_PORT ||
    5432,
);

console.log("worker.db_config", {
  host: DB_HOST,
  user: DB_USER || null,
  database: DB_NAME || null,
  port: DB_PORT,
  has_db_user: Boolean(process.env.DB_USER),
  has_pguser: Boolean(process.env.PGUSER),
  has_db_password: Boolean(process.env.DB_PASSWORD),
  has_pgpassword: Boolean(process.env.PGPASSWORD),
  has_postgres_user: Boolean(process.env.POSTGRES_USER),
  has_postgres_password: Boolean(process.env.POSTGRES_PASSWORD),
  has_postgres_db: Boolean(process.env.POSTGRES_DB),
});

const pool = new Pool({
  host: DB_HOST,
  user: DB_USER,
  password: DB_PASSWORD,
  database: DB_NAME,
  port: DB_PORT,
});

pool.on("error", (err) => {
  console.error("worker.pool_error", err?.message || err);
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
const NO_PENDING_LOG_EVERY = Number(process.env.NO_PENDING_LOG_EVERY || 30);

let noPendingCounter = 0;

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

function paramsMeta(params) {
  return (params || []).map((v, idx) => ({
    i: idx + 1,
    type: Array.isArray(v) ? "array" : typeof v,
    isNull: v === null,
    isUndefined: typeof v === "undefined",
    len: typeof v === "string" ? v.length : undefined,
  }));
}

async function q(tag, ownerName, owner, sql, params = [], ctx = {}) {
  const t0 = nowMs();
  const inTx = Boolean(ctx.inTx);
  if (ctx) {
    ctx.lastQueryTag = tag;
    ctx.inflightTag = tag;
  }

  console.log("query.start", {
    tag,
    owner: ownerName,
    inTx,
    paramsMeta: paramsMeta(params),
  });

  try {
    const res = await owner.query(sql, params);
    const ms = nowMs() - t0;
    console.log("query.ok", {
      tag,
      owner: ownerName,
      inTx,
      rowCount: res?.rowCount,
      ms,
    });
    if (ctx) {
      ctx.inflightTag = null;
    }
    return res;
  } catch (err) {
    const ms = nowMs() - t0;
    console.error("query.fail", {
      tag,
      owner: ownerName,
      inTx,
      ms,
      errCode: err?.code,
      errMessage: err?.message,
    });
    throw err;
  }
}

/**
 * Query tag map
 * Q01_SCHEDULE_RETRY_UPDATE: scheduleRetry / requeue pending with next_attempt_at
 * Q02_BREAKER_RETRYABLE_FAIL_UPDATE: recordBreakerRetryableFailure / breaker failure update
 * Q03_TX_BEGIN: processOne / BEGIN
 * Q04_CLAIM_CTE: processOne / claim delivery CTE
 * Q05_TX_COMMIT_EARLY: processOne / early COMMIT exits
 * Q06_BREAKER_ENSURE_ROW: processOne / ensure tenant_channel_health row
 * Q07_BREAKER_TO_HALF_OPEN: processOne / transition open->half_open
 * Q08_FAIL_MAX_RETRIES: processOne / fail max retries
 * Q09_FETCH_MESSAGE: processOne / fetch message + recipient
 * Q10_FAIL_MESSAGE_NOT_FOUND: processOne / fail missing message
 * Q11_GATING_FETCH: processOne / fetch consent/pause
 * Q12_FAIL_CLIENT_NOT_RESOLVED: processOne / fail unresolved client
 * Q13_ACTIVITY_CLIENT_UNRESOLVED: processOne / activity insert unresolved client
 * Q14_FAIL_CONSENT_MISSING: processOne / fail missing consent
 * Q15_ACTIVITY_CONSENT_BLOCKED: processOne / activity insert consent block
 * Q16_FAIL_PAUSED_BY_STOP: processOne / fail paused
 * Q17_ACTIVITY_PAUSED_BLOCKED: processOne / activity insert paused block
 * Q18_FAIL_MISSING_RECIPIENT: processOne / fail empty recipient
 * Q19_HTTP_SEND_AXIOS: processOne / outbound provider HTTP attempt
 * Q20_TX_ROLLBACK_NO_PROVIDER_ID: processOne / rollback on missing provider id
 * Q21_MARK_SENT: processOne / set sent + provider_message_id
 * Q22_BREAKER_RESET_SUCCESS: processOne / close breaker on success
 * Q23_TX_COMMIT_SUCCESS: processOne / commit success path
 * Q24_TX_ROLLBACK_CATCH: processOne / rollback in catch
 * Q25_BREAKER_RELEASE_HALF_OPEN_4XX: processOne catch / release half_open_inflight
 * Q26_FAIL_NON_RETRYABLE_4XX: processOne catch / fail delivery on non-retryable 4xx
 * Q27_REAP_STUCK_TO_PENDING: reapStuck / reset stuck sending under retries
 * Q28_REAP_STUCK_TO_FAILED: reapStuck / fail stuck sending at max retries
 * Q29_DB_CONNECTIVITY_CHECK: logDbConnectivity / select current_user,current_database
 */

async function scheduleRetry(deliveryId, attemptCount, code, message) {
  const delayMs = computeBackoffMs(attemptCount);

  await q(
    "Q01_SCHEDULE_RETRY_UPDATE",
    "pool",
    pool,
    `UPDATE message_delivery
     SET status='pending',
         last_error_code=$1,
         last_error_message=$2,
         next_attempt_at = now() + ($3::int * interval '1 millisecond')
     WHERE id=$4::uuid`,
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
  await q(
    "Q02_BREAKER_RETRYABLE_FAIL_UPDATE",
    "pool",
    pool,
    `
    WITH locked AS (
      SELECT *
      FROM tenant_channel_health
      WHERE tenant_id = $1::uuid
        AND channel_account_id = $2::uuid
        AND channel = $3::text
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
      last_error_code = $4::text,
      last_error_message = $5::text,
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
  const queryCtx = { inTx: false, lastQueryTag: null, inflightTag: null };
  let delivery = null;

  try {
    await q("Q03_TX_BEGIN", "client", client, "BEGIN", [], queryCtx);
    queryCtx.inTx = true;

    const claim = await q(
      "Q04_CLAIM_CTE",
      "client",
      client,
      `
      WITH candidate AS (

        SELECT
          d.id AS delivery_id,
          d.tenant_id,
          d.channel_account_id
        FROM message_delivery d
        WHERE
          d.status = 'pending'
          AND d.next_attempt_at <= now()
        ORDER BY d.created_at
        FOR UPDATE SKIP LOCKED
        LIMIT 1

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
        FROM candidate c
        WHERE
          h.tenant_id = c.tenant_id
          AND h.channel_account_id = c.channel_account_id
        RETURNING h.*

      ),


      gate AS (

        SELECT
          h.tenant_id,
          h.channel_account_id,
          h.state,
          h.half_open_inflight,

          CASE
            WHEN h.state = 'closed' THEN TRUE
            WHEN h.state = 'open' THEN FALSE
            WHEN h.state = 'half_open' AND h.half_open_inflight = FALSE THEN TRUE
            ELSE FALSE
          END AS allow_send
          
        FROM transition h
        JOIN candidate c
          ON h.tenant_id = c.tenant_id
         AND h.channel_account_id = c.channel_account_id

      ),

      mark_inflight AS (

        UPDATE tenant_channel_health h
        SET half_open_inflight = TRUE
        FROM gate g
        WHERE
          h.tenant_id = g.tenant_id
          AND h.channel_account_id = g.channel_account_id
          AND g.state = 'half_open'
          AND g.allow_send = TRUE
          AND g.half_open_inflight = FALSE
        RETURNING h.tenant_id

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
        WHERE
          d.id = c.delivery_id
          AND g.allow_send = TRUE
          AND (
            g.state <> 'half_open'
            OR EXISTS (SELECT 1 FROM mark_inflight)
          )
        RETURNING d.*

      )

        SELECT
          c.delivery_id AS candidate_delivery_id,
          c.tenant_id,
          c.channel_account_id,

          g.state AS gate_state,
          g.half_open_inflight AS gate_half_open_inflight,
          g.allow_send AS allow_send,

          u.id,
          u.message_id,
          u.status,
          u.attempt_count,
          u.last_attempt_at,
          u.sending_started_at,
          u.next_attempt_at,
          u.last_error_code,
          u.last_error_message

        FROM candidate c
        JOIN gate g
          ON g.tenant_id = c.tenant_id
        AND g.channel_account_id = c.channel_account_id
        LEFT JOIN upd u
          ON u.id = c.delivery_id;
    `,
      [],
      queryCtx,
    );

    if (claim.rowCount === 0) {
      noPendingCounter += 1;
      if (noPendingCounter % NO_PENDING_LOG_EVERY === 0) {
        console.log("worker.no_pending", { polls: noPendingCounter });
      }
      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    noPendingCounter = 0;
    const claimRow = claim.rows[0];

    if (claimRow.allow_send === false) {
      console.log("worker.breaker_blocked", {
        delivery_id: claimRow.candidate_delivery_id,
        state: claimRow.gate_state,
        half_open_inflight: claimRow.gate_half_open_inflight,
      });
      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    delivery = claimRow;
    console.log("CLAIM RESULT:", delivery.status);

    // Ensure breaker row exists (idempotent)
    await q(
      "Q06_BREAKER_ENSURE_ROW",
      "client",
      client,
      `
      INSERT INTO tenant_channel_health (
        tenant_id,
        channel_account_id,
        channel
      )
      VALUES ($1::uuid, $2::uuid, $3::text)
      ON CONFLICT (tenant_id, channel_account_id, channel) DO NOTHING;
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
      queryCtx,
    );

    // Transition OPEN → HALF_OPEN if cooldown expired
    await q(
      "Q07_BREAKER_TO_HALF_OPEN",
      "client",
      client,
      `
      UPDATE tenant_channel_health
      SET state = 'half_open',
          updated_at = now()
      WHERE tenant_id = $1::uuid
        AND channel_account_id = $2::uuid
        AND channel = $3::text
        AND state = 'open'
        AND next_retry_at IS NOT NULL
        AND next_retry_at <= now();
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
      queryCtx,
    );

    if (delivery.attempt_count > MAX_RETRIES) {
      await q(
        "Q08_FAIL_MAX_RETRIES",
        "client",
        client,
        `UPDATE message_delivery
         SET status='failed',
             last_error_code='max_retries',
             last_error_message='Max retries exceeded'
         WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );
      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    const msgRes = await q(
      "Q09_FETCH_MESSAGE",
      "client",
      client,
      `
      SELECT m.content,
             c.external_user_identifier AS recipient
      FROM message m
      JOIN conversation c ON m.conversation_id = c.id
      WHERE m.id = $1::uuid
      `,
      [delivery.message_id],
      queryCtx,
    );

    if (msgRes.rowCount === 0) {
      await q(
        "Q10_FAIL_MESSAGE_NOT_FOUND",
        "client",
        client,
        `UPDATE message_delivery
         SET status='failed',
             last_error_code='message_not_found',
             last_error_message='Message not found for delivery'
         WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );
      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    const { content, recipient } = msgRes.rows[0];

    // 8F_6D — Consent + Paused gating
    const gatingRes = await q(
      "Q11_GATING_FETCH",
      "client",
      client,
      `
      SELECT CASE WHEN cl.consent_given IS TRUE THEN 1 ELSE 0 END AS consent_granted,
            CASE WHEN cl.messaging_paused IS TRUE THEN 1 ELSE 0 END AS messaging_paused_flag,
            cl.id AS client_id
      FROM message m
      JOIN conversation c ON m.conversation_id = c.id
      LEFT JOIN client cl ON c.client_id = cl.id
      WHERE m.id = $1::uuid
      `,
      [delivery.message_id],
      queryCtx,
    );

    const row = gatingRes.rows?.[0];

    // If we cannot resolve client row, block safely (deny-by-default)
    if (!row || !row.client_id) {
      await q(
        "Q12_FAIL_CLIENT_NOT_RESOLVED",
        "client",
        client,
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='CLIENT_NOT_RESOLVED',
            last_error_message='Cannot resolve client for consent gating'
        WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );

      await q(
        "Q13_ACTIVITY_CLIENT_UNRESOLVED",
        "client",
        client,
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1::uuid, NULL,
                'message.outbound.blocked.client_unresolved',
                json_build_object('delivery_id',$2::uuid),
                now())`,
        [delivery.tenant_id, delivery.id],
        queryCtx,
      );

      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    const { consent_granted, messaging_paused_flag, client_id } = row;

    if (consent_granted !== 1) {
      await q(
        "Q14_FAIL_CONSENT_MISSING",
        "client",
        client,
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='CONSENT_MISSING',
            last_error_message='Consent not granted'
        WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );

      await q(
        "Q15_ACTIVITY_CONSENT_BLOCKED",
        "client",
        client,
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1::uuid, $2::uuid,
                'message.outbound.blocked.consent',
                json_build_object('delivery_id',$3::uuid),
                now())`,
        [delivery.tenant_id, client_id, delivery.id],
        queryCtx,
      );

      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    if (messaging_paused_flag === 1) {
      await q(
        "Q16_FAIL_PAUSED_BY_STOP",
        "client",
        client,
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='PAUSED_BY_STOP',
            last_error_message='Messaging paused by STOP'
        WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );

      await q(
        "Q17_ACTIVITY_PAUSED_BLOCKED",
        "client",
        client,
        `INSERT INTO activity (
          id, tenant_id, client_id, type, payload, occurred_at
        )
        VALUES (gen_random_uuid(), $1::uuid, $2::uuid,
                'message.outbound.blocked.paused',
                json_build_object('delivery_id',$3::uuid),
                now())`,
        [delivery.tenant_id, client_id, delivery.id],
        queryCtx,
      );

      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    if (!recipient || String(recipient).trim() === "") {
      await q(
        "Q18_FAIL_MISSING_RECIPIENT",
        "client",
        client,
        `UPDATE message_delivery
        SET status='failed',
            last_error_code='missing_recipient',
            last_error_message='conversation.external_user_identifier is empty'
        WHERE id=$1::uuid`,
        [delivery.id],
        queryCtx,
      );
      await q("Q05_TX_COMMIT_EARLY", "client", client, "COMMIT", [], queryCtx);
      queryCtx.inTx = false;
      return;
    }

    const url = `${GRAPH_BASE}/${PHONE_ID}/messages`;

    console.log("provider.send_attempt", {
      delivery_id: delivery.id,
      attempt: delivery.attempt_count,
    });

    const t0 = nowMs();
    console.log("query.start", {
      tag: "Q19_HTTP_SEND_AXIOS",
      owner: "http",
      inTx: queryCtx.inTx,
      paramsMeta: [
        {
          i: 1,
          type: "string",
          isNull: false,
          isUndefined: false,
          len: String(recipient || "").length,
        },
      ],
    });

    let response;

    try {
      response = await axios.post(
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
          family: 4,
        },
      );
    } catch (err) {
      const code = err?.response?.data?.error?.code;

      if (code === 470) {
        console.log("auto_template_fallback activated");

        response = await axios.post(
          url,
          {
            messaging_product: "whatsapp",
            to: String(recipient),
            type: "template",
            template: {
              name: "hello_world",
              language: { code: "en_US" },
            },
          },
          {
            headers: {
              Authorization: `Bearer ${TOKEN}`,
              "Content-Type": "application/json",
            },
            timeout: 10000,
            family: 4,
          },
        );
      } else {
        throw err;
      }
    }

    const latencyMs = nowMs() - t0;
    console.log("query.ok", {
      tag: "Q19_HTTP_SEND_AXIOS",
      owner: "http",
      inTx: queryCtx.inTx,
      ms: latencyMs,
      rowCount: null,
    });

    const providerId = response?.data?.messages?.[0]?.id;
    if (!providerId) {
      await q(
        "Q20_TX_ROLLBACK_NO_PROVIDER_ID",
        "client",
        client,
        "ROLLBACK",
        [],
        queryCtx,
      );
      queryCtx.inTx = false;
      await scheduleRetry(
        delivery.id,
        delivery.attempt_count,
        "provider_no_id",
        "Meta response missing messages[0].id",
      );
      return;
    }

    await q(
      "Q21_MARK_SENT",
      "client",
      client,
      `UPDATE message_delivery
       SET status='sent',
           provider_message_id=$1,
           next_attempt_at=NULL
       WHERE id=$2::uuid
         AND status='sending'`,
      [providerId, delivery.id],
      queryCtx,
    );

    // Breaker reset on success (2xx)
    await q(
      "Q22_BREAKER_RESET_SUCCESS",
      "client",
      client,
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
      WHERE tenant_id = $1::uuid
        AND channel_account_id = $2::uuid
        AND channel = $3::text;
      `,
      [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
      queryCtx,
    );

    await q("Q23_TX_COMMIT_SUCCESS", "client", client, "COMMIT", [], queryCtx);
    queryCtx.inTx = false;

    console.log("provider_latency_ms", latencyMs);
    console.log("Message sent:", providerId);
  } catch (err) {
    console.error("FULL ERROR:", err);
    console.error("processOne.last_query", {
      lastQueryTag: queryCtx.lastQueryTag,
      inflightTag: queryCtx.inflightTag,
      errCode: err?.code,
      errMessage: err?.message,
    });
    try {
      await q(
        "Q24_TX_ROLLBACK_CATCH",
        "client",
        client,
        "ROLLBACK",
        [],
        queryCtx,
      );
      queryCtx.inTx = false;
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
        await q(
          "Q25_BREAKER_RELEASE_HALF_OPEN_4XX",
          "pool",
          pool,
          `
          UPDATE tenant_channel_health
          SET half_open_inflight = FALSE,
              updated_at = now()
          WHERE tenant_id = $1::uuid
            AND channel_account_id = $2::uuid
            AND channel = $3::text;
          `,
          [delivery.tenant_id, delivery.channel_account_id, CB_CHANNEL],
          queryCtx,
        );

        await q(
          "Q26_FAIL_NON_RETRYABLE_4XX",
          "pool",
          pool,
          `UPDATE message_delivery
          SET status='failed',
              last_error_code=$1::text,
              last_error_message=$2::text
          WHERE id=$3::uuid`,
          [String(httpStatus), errorJson, delivery.id],
          queryCtx,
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
  await q(
    "Q27_REAP_STUCK_TO_PENDING",
    "pool",
    pool,
    `
    UPDATE message_delivery
    SET status='pending',
        last_error_code='reaper',
        last_error_message='Reaped stuck sending',
        last_attempt_at=now(),
        next_attempt_at=now()
    WHERE status='sending'
      AND sending_started_at < (now() - ($1::text || ' seconds')::interval)
      AND attempt_count < $2::int
    `,
    [`${SENDING_TIMEOUT_SECONDS} seconds`, MAX_RETRIES],
  );

  await q(
    "Q28_REAP_STUCK_TO_FAILED",
    "pool",
    pool,
    `
    UPDATE message_delivery
    SET status='failed',
        last_error_code='reaper_max_retries',
        last_error_message='Stuck sending and max retries exceeded'
    WHERE status='sending'
      AND sending_started_at < (now() - ($1::text || ' seconds')::interval)
      AND attempt_count >= $2::int
    `,
    [`${SENDING_TIMEOUT_SECONDS} seconds`, MAX_RETRIES],
  );
}

async function logDbConnectivity() {
  try {
    const test = await q(
      "Q29_DB_CONNECTIVITY_CHECK",
      "pool",
      pool,
      `SELECT current_user, current_database() AS current_database, inet_server_addr()::text AS server_addr, inet_server_port() AS server_port`,
    );
    console.log("worker.db_check", test.rows?.[0] || null);
  } catch (err) {
    console.error("worker.db_check_error", err?.message || err);
  }
}

logDbConnectivity().catch((e) =>
  console.error("worker.db_check_boot_error", e?.message || e),
);

console.log("worker.loop_started", { interval: POLL_INTERVAL_MS });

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
