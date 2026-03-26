const crypto = require("crypto");
const { query } = require("../db/pg");

// ========================================
// CONFIG (TEMPORAL)
// ========================================
const DEFAULT_TENANT_ID = null; // luego lo conectamos a tenant real

// ========================================
// RESOLVE CONVERSATION
// ========================================
async function resolveConversation({ from }) {
  const channel = "whatsapp";

  const existing = await query(
    `
    SELECT id
    FROM conversation
    WHERE external_user_identifier = $1
      AND channel = $2
    LIMIT 1
    `,
    [from, channel],
  );

  if (existing.rows.length > 0) {
    return existing.rows[0].id;
  }

  try {
    const result = await query(
      `
      INSERT INTO conversation (
        id,
        channel,
        external_user_identifier,
        status,
        created_at,
        updated_at
      )
      VALUES (
        gen_random_uuid(),
        $1,
        $2,
        'open',
        NOW(),
        NOW()
      )
      RETURNING id
      `,
      [channel, from],
    );

    return result.rows[0].id;
  } catch (err) {
    if (err.code === "23505") {
      const retry = await query(
        `
        SELECT id
        FROM conversation
        WHERE external_user_identifier = $1
          AND channel = $2
        LIMIT 1
        `,
        [from, channel],
      );
      return retry.rows[0].id;
    }

    throw err;
  }
}

// ========================================
// STORE MESSAGE TIMELINE (FIXED)
// ========================================
async function storeMessageTimeline({
  conversation_id,
  message_id,
  from,
  text,
  type,
}) {
  try {
    await query(
      `
      INSERT INTO message (
        id,
        tenant_id,
        conversation_id,
        direction,
        content,
        provider,
        provider_message_id,
        content_type,
        metadata,
        created_at,
        updated_at
      )
      VALUES (
        gen_random_uuid(),
        $1,
        $2,
        'inbound',
        $3,
        'whatsapp',
        $4,
        $5,
        $6,
        NOW(),
        NOW()
      )
      ON CONFLICT (tenant_id, provider, provider_message_id)
      WHERE direction = 'inbound'
      DO NOTHING  
      `,
      [
        DEFAULT_TENANT_ID,
        conversation_id,
        text,
        message_id,
        type,
        JSON.stringify({ from }),
      ],
    );
  } catch (err) {
    console.error("❌ Message timeline error:", err);
  }
}

// ========================================
// PARSE + STORE
// ========================================
async function parseIncomingMessage(req) {
  try {
    const entry = req.body?.entry?.[0];
    const change = entry?.changes?.[0];
    const value = change?.value;

    if (value?.statuses) return;

    if (value?.messages) {
      const message = value.messages[0];

      const from = message.from;
      const text = message.text?.body || null;
      const type = message.type;
      const message_id = message.id;

      // 1. conversación
      const conversation_id = await resolveConversation({ from });

      // 2. inbound técnico
      await query(
        `
        INSERT INTO inbound_message (
          message_id,
          from_number,
          message_type,
          text_content,
          raw_payload,
          conversation_id
        )
        VALUES ($1, $2, $3, $4, $5, $6)
        ON CONFLICT (message_id) DO NOTHING
        `,
        [
          message_id,
          from,
          type,
          text,
          JSON.stringify(message),
          conversation_id,
        ],
      );

      // 3. timeline (FIX)
      await storeMessageTimeline({
        conversation_id,
        message_id,
        from,
        text,
        type,
      });

      req.log.info({
        msg: "Inbound FULL processed",
        conversation_id,
        message_id,
      });
    }
  } catch (err) {
    console.error("Parse error:", err);
  }
}

// ========================================
// ROUTES
// ========================================
async function route(app) {
  app.get("/integration/v1/whatsapp/webhook", (req, reply) => {
    const challenge = req.query["hub.challenge"];
    reply.hijack();
    const res = reply.raw;
    res.statusCode = 200;
    res.setHeader("Content-Type", "text/plain");
    res.end(challenge);
  });

  app.post("/integration/v1/whatsapp/webhook", async (req, reply) => {
    try {
      const signature = req.headers["x-hub-signature-256"];
      const rawBody = req.rawBody;
      const appSecret = process.env.WHATSAPP_APP_SECRET;

      if (signature && appSecret) {
        const [_, receivedHex] = signature.split("=");

        const computedHex = crypto
          .createHmac("sha256", appSecret)
          .update(rawBody)
          .digest("hex");

        if (receivedHex !== computedHex) {
          req.log.warn({ msg: "Signature mismatch" });
        }
      } else {
        req.log.warn({ msg: "Signature validation skipped (no secret)" });
      }

      await parseIncomingMessage(req);

      return reply.code(200).send("EVENT_RECEIVED");
    } catch (err) {
      console.error("Webhook error:", err);
      return reply.code(200).send("EVENT_RECEIVED");
    }
  });
}

module.exports = { route };
