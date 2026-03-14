const { Client } = require("pg");

function requireEnv(name) {
  const v = process.env[name];
  if (!v) throw new Error(`Missing env var: ${name}`);
  return v;
}

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}

function backoffSeconds(attempt) {
  // Simple: 5s, 15s, 30s, 60s, 120s (cap)
  const schedule = [5, 15, 30, 60, 120];
  return schedule[Math.min(attempt, schedule.length - 1)];
}

async function fetchBatch(client, batchSize) {
  // Important: lock rows to avoid double-processing across replicas
  const q = `
    SELECT id, tenant_id, event_type, aggregate_type, aggregate_id, payload, correlation_id, retry_count
    FROM outbox_event
    WHERE status = 'pending'
      AND (next_attempt_at IS NULL OR next_attempt_at <= now())
    ORDER BY created_at
    LIMIT $1
    FOR UPDATE SKIP LOCKED
  `;
  const res = await client.query(q, [batchSize]);
  return res.rows;
}

async function markProcessing(client, ids) {
  if (ids.length === 0) return;
  await client.query(
    `
    UPDATE outbox_event
    SET status = 'processing',
        processing_started_at = now()
    WHERE id = ANY($1::uuid[])
    `,
    [ids]
  );
}

async function markPublished(client, id) {
  await client.query(
    `
    UPDATE outbox_event
    SET status = 'published',
        published_at = now()
    WHERE id = $1
    `,
    [id]
  );
}

async function markFailed(client, id, retryCount, errorMsg) {
  const nextIn = backoffSeconds(Math.min(retryCount, 10));
  await client.query(
    `
    UPDATE outbox_event
    SET status = 'failed',
        retry_count = retry_count + 1,
        next_attempt_at = now() + ($2::text)::interval,
        payload = jsonb_set(payload, '{last_error}', to_jsonb($3::text), true)
    WHERE id = $1
    `,
    [id, `${nextIn} seconds`, errorMsg?.slice(0, 500) || "unknown_error"]
  );
}

async function publishEvent(evt, db) {
  if (!evt.correlation_id) throw new Error("missing correlation_id");
  if (!evt.event_type) throw new Error("missing event_type");

  if (evt.event_type === "message.outbound.created") {
    const p = evt.payload;

    if (!p.conversation_id || !p.tenant_id || !p.channel_account_id || !p.content) {
      throw new Error("invalid outbound payload");
    }

    // 1️⃣ Insert message outbound
    const msgRes = await db.query(
      `
      INSERT INTO message (
        id,
        tenant_id,
        conversation_id,
        direction,
        content,
        sent_at,
        provider,
        correlation_id
      )
      VALUES (
        gen_random_uuid(),
        $1,
        $2,
        'outbound',
        $3,
        now(),
        'whatsapp',
        $4
      )
      RETURNING id
      `,
      [p.tenant_id, p.conversation_id, p.content, evt.correlation_id]
    );

    const messageId = msgRes.rows[0].id;

    // 2️⃣ Insert message_delivery
    const delRes = await db.query(
      `
      INSERT INTO message_delivery (
        id,
        tenant_id,
        message_id,
        channel_account_id,
        status
      )
      VALUES (
        gen_random_uuid(),
        $1,
        $2,
        $3,
        'pending'
      )
      RETURNING id
      `,
      [p.tenant_id, messageId, p.channel_account_id]
    );

    const deliveryId = delRes.rows[0].id;

    console.log(
      JSON.stringify(
        {
          msg: "outbound_persisted",
          outbox_event_id: evt.id,
          message_id: messageId,
          delivery_id: deliveryId,
          correlation_id: evt.correlation_id,
        },
        null,
        0
      )
    );

    return true;
  }

  // Default publish (log only)
  console.log(
    JSON.stringify(
      {
        msg: "outbox_publish",
        id: evt.id,
        event_type: evt.event_type,
      },
      null,
      0
    )
  );

  return true;
}


async function main() {
  console.log("core-outbox-worker starting (outbox loop)...");

  const config = {
    host: requireEnv("PGHOST"),
    port: Number(requireEnv("PGPORT")),
    database: requireEnv("PGDATABASE"),
    user: requireEnv("PGUSER"),
    password: requireEnv("PGPASSWORD"),
  };

  const batchSize = Number(process.env.OUTBOX_BATCH_SIZE || "10");
  const pollMs = Number(process.env.OUTBOX_POLL_MS || "1000");

  const db = new Client(config);
  await db.connect();
  console.log("DB connected (outbox loop).");

  // Main loop
    // Main loop (TX per event)
  while (true) {
    // 1) Fetch+lock+markProcessing in ONE short TX
    let batch = [];
    try {
      await db.query("BEGIN");

      batch = await fetchBatch(db, batchSize);
      const ids = batch.map((e) => e.id);

      if (ids.length === 0) {
        await db.query("COMMIT");
        await sleep(pollMs);
        continue;
      }

      await markProcessing(db, ids);
      await db.query("COMMIT");
    } catch (err) {
      try { await db.query("ROLLBACK"); } catch (_) {}
      console.error("loop_error(fetch/lock):", err.message);
      await sleep(2000);
      continue;
    }

    // 2) Process each event in its OWN TX (isolation)
    for (const evt of batch) {
      try {
        await db.query("BEGIN");

        await publishEvent(evt, db);
        await markPublished(db, evt.id);

        await db.query("COMMIT");
      } catch (err) {
        try { await db.query("ROLLBACK"); } catch (_) {}

        // Mark failed OUTSIDE the failed TX, in a clean new TX
        try {
          await db.query("BEGIN");
          console.error("publish_failed:", evt.id, err.message);
          await markFailed(db, evt.id, evt.retry_count || 0, err.message);
          await db.query("COMMIT");
        } catch (err2) {
          try { await db.query("ROLLBACK"); } catch (_) {}
          console.error("loop_error(markFailed):", evt.id, err2.message);
        }
      }
    }
  }
}

main().catch((err) => {
  console.error("FATAL:", err.message);
  process.exit(1);
});
