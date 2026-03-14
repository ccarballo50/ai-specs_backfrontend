const { Pool } = require("pg");
const logger = require("./logger");

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

const BATCH_SIZE = 10;
const POLL_INTERVAL_MS = 2000;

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
      processing_started_at = now()
    WHERE id IN (SELECT id FROM cte)
    RETURNING id, tenant_id, provider_message_id, correlation_id
    `,
    [BATCH_SIZE]
  );

  return rows;
}

async function processLoop() {
  while (true) {
    const client = await pool.connect();

    try {
      await client.query("BEGIN");

      const claimed = await claimBatch(client);

      await client.query("COMMIT");

      for (const event of claimed) {
        const { id, tenant_id, provider_message_id, correlation_id } = event;

        try {
          const processingClient = await pool.connect();

          try {
            await processingClient.query("BEGIN");

            // 🔹 CALL STORED PROCEDURE (8F_2)
            await processingClient.query(
              `SELECT process_inbound_event_whatsapp($1)`,
              [id]
            );

            await processingClient.query("COMMIT");

            logger.info({
              msg: "inbound_event_domain_processed",
              inbound_event_id: id,
              tenant_id,
              provider_message_id,
              correlation_id,
            });

          } catch (err) {
            await processingClient.query("ROLLBACK");

            await processingClient.query(
              `
              UPDATE inbound_event
              SET
                status = 'failed',
                processed_at = now(),
                error_code = 'PROCESSING_ERROR',
                error_summary = $2,
                retry_count = retry_count + 1,
                next_attempt_at = now() + interval '1 minute'
              WHERE id = $1
              `,
              [id, err.message.substring(0, 500)]
            );

            logger.error({
              msg: "inbound_event_processing_failed",
              inbound_event_id: id,
              error: err.message,
            });
          } finally {
            processingClient.release();
          }

        } catch (outerErr) {
          logger.error({
            msg: "inbound_event_unexpected_error",
            inbound_event_id: id,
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

    await new Promise(resolve => setTimeout(resolve, POLL_INTERVAL_MS));
  }
}

processLoop().catch(err => {
  logger.error({
    msg: "inbound_worker_fatal",
    error: err.message,
  });
  process.exit(1);
});
