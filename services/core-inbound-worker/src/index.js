require("dotenv").config();

const { Pool } = require("pg");
const logger = require("./logger");

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

const BATCH_SIZE = 10;
const POLL_INTERVAL_MS = 2000;

// 🔥 Tiempo máximo permitido en processing (anti-lock zombie)
const MAX_PROCESSING_TIME_MINUTES = 5;

// 🔥 Máximo número de reintentos
const MAX_RETRIES = 5;

// ========================================
// 🔁 RECOVER STUCK EVENTS
// ========================================
async function recoverStuckEvents(client) {
  await client.query(`
    UPDATE inbound_event
    SET 
      status = 'pending',
      next_attempt_at = now(),
      error_summary = 'Recovered from stuck processing',
      updated_at = now()
    WHERE status = 'processing'
      AND processing_started_at < now() - interval '${MAX_PROCESSING_TIME_MINUTES} minutes'
  `);
}

// ========================================
// 📦 CLAIM BATCH
// ========================================
async function claimBatch(client) {
  const { rows } = await client.query(
    `
    WITH cte AS (
      SELECT id
      FROM inbound_event
      WHERE status = 'pending'
        AND (next_attempt_at IS NULL OR next_attempt_at <= now())
      ORDER BY received_at
      LIMIT $1
      FOR UPDATE SKIP LOCKED
    )
    UPDATE inbound_event
    SET
      status = 'processing',
      processing_started_at = now(),
      updated_at = now()
    WHERE id IN (SELECT id FROM cte)
    RETURNING id, tenant_id, provider_message_id, correlation_id, retry_count
    `,
    [BATCH_SIZE],
  );

  return rows;
}

// ========================================
// ⚙️ PROCESS EVENT
// ========================================
async function processEvent(event) {
  const { id, tenant_id, provider_message_id, correlation_id, retry_count } =
    event;

  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    // 🔹 Lógica de dominio (SP)
    await client.query(`SELECT process_inbound_event_whatsapp($1)`, [id]);

    // ✅ SUCCESS → processed
    await client.query(
      `
      UPDATE inbound_event
      SET
        status = 'processed',
        processed_at = now(),
        updated_at = now()
      WHERE id = $1
      `,
      [id],
    );

    await client.query("COMMIT");

    logger.info({
      msg: "inbound_event_domain_processed",
      inbound_event_id: id,
      tenant_id,
      provider_message_id,
      correlation_id,
    });
  } catch (err) {
    await client.query("ROLLBACK");

    const nextRetryCount = retry_count + 1;
    const isFinalFailure = nextRetryCount >= MAX_RETRIES;

    // 🔥 Backoff progresivo (1, 2, 4, 8, 16 min)
    const backoffMinutes = Math.pow(2, retry_count);

    await client.query(
      `
      UPDATE inbound_event
      SET
        status = CASE 
          WHEN $3 THEN 'failed'
          ELSE 'pending'
        END,
        processed_at = CASE 
          WHEN $3 THEN now()
          ELSE NULL
        END,
        error_code = 'PROCESSING_ERROR',
        error_summary = $2,
        retry_count = $4,
        next_attempt_at = CASE
          WHEN $3 THEN NULL
          ELSE now() + ($5 || ' minutes')::interval
        END,
        updated_at = now()
      WHERE id = $1
      `,
      [
        id,
        err.message.substring(0, 500),
        isFinalFailure,
        nextRetryCount,
        backoffMinutes,
      ],
    );

    logger.error({
      msg: "inbound_event_processing_failed",
      inbound_event_id: id,
      retry_count: nextRetryCount,
      will_retry: !isFinalFailure,
      error: err.message,
    });
  } finally {
    client.release();
  }
}

// ========================================
// 🔄 MAIN LOOP
// ========================================
async function processLoop() {
  while (true) {
    const client = await pool.connect();

    try {
      await client.query("BEGIN");

      // 🔥 Recuperar eventos colgados
      await recoverStuckEvents(client);

      const claimed = await claimBatch(client);

      await client.query("COMMIT");

      if (claimed.length === 0) {
        await new Promise((resolve) => setTimeout(resolve, POLL_INTERVAL_MS));
        continue;
      }

      for (const event of claimed) {
        try {
          await processEvent(event);
        } catch (outerErr) {
          logger.error({
            msg: "inbound_event_unexpected_error",
            inbound_event_id: event.id,
            error: outerErr.message,
          });
        }
      }
    } catch (err) {
      await client.query("ROLLBACK");

      logger.error({
        msg: "inbound_worker_batch_error",
        error: err.message,
      });
    } finally {
      client.release();
    }

    await new Promise((resolve) => setTimeout(resolve, POLL_INTERVAL_MS));
  }
}

// ========================================
// 🚀 START
// ========================================
processLoop().catch((err) => {
  logger.error({
    msg: "inbound_worker_fatal",
    error: err.message,
  });
  process.exit(1);
});
