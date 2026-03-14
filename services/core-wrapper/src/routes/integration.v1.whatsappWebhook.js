const crypto = require("crypto");
const { query } = require("../db/pg"); // ⚠️ Asegúrate que esta ruta es correcta

function computeProviderMessageId(body, phoneNumberId) {
  const msgId = body?.entry?.[0]?.changes?.[0]?.value?.messages?.[0]?.id;
  if (typeof msgId === "string" && msgId.length > 0) return msgId;

  const stId = body?.entry?.[0]?.changes?.[0]?.value?.statuses?.[0]?.id;
  if (typeof stId === "string" && stId.length > 0) return stId;

  const entryId = body?.entry?.[0]?.id ?? "";
  const field = body?.entry?.[0]?.changes?.[0]?.field ?? "";
  const ts =
    body?.entry?.[0]?.changes?.[0]?.value?.statuses?.[0]?.timestamp ??
    body?.entry?.[0]?.changes?.[0]?.value?.messages?.[0]?.timestamp ??
    "";

  const dedupe = `whatsapp|${phoneNumberId}|${entryId}|${field}|${ts}`;
  return crypto.createHash("sha256").update(dedupe, "utf8").digest("hex");
}

async function route(app) {
  app.post("/integration/v1/whatsapp/webhook", async (req, reply) => {
    try {
      const signature = req.headers["x-hub-signature-256"];
      if (!signature) return reply.code(400).send("Missing signature");

      const rawBody = req.rawBody;
      if (!rawBody) return reply.code(500).send("Raw body missing");

      const [algo, receivedHex] = signature.split("=");

      if (algo !== "sha256" || !receivedHex)
        return reply.code(403).send("Invalid signature format");

      const computedHex = crypto
        .createHmac("sha256", process.env.WHATSAPP_APP_SECRET)
        .update(rawBody)
        .digest("hex");

      const receivedBuffer = Buffer.from(receivedHex, "hex");
      const computedBuffer = Buffer.from(computedHex, "hex");

      if (
        receivedBuffer.length !== computedBuffer.length ||
        !crypto.timingSafeEqual(receivedBuffer, computedBuffer)
      ) {
        return reply.code(403).send("Invalid signature");
      }

      const phoneNumberId =
        req.body?.entry?.[0]?.changes?.[0]?.value?.metadata?.phone_number_id;

      if (!phoneNumberId)
        return reply.code(403).send("Missing phone_number_id");

      const tenantResult = await query(
        `
        SELECT tenant_id
        FROM channel_account
        WHERE channel = 'whatsapp'
          AND identifier = $1
          AND status = 'active'
        LIMIT 1
        `,
        [phoneNumberId],
      );

      if (tenantResult.rowCount === 0)
        return reply.code(403).send("Unknown channel_account");

      const tenantId = tenantResult.rows[0].tenant_id;

      const providerMessageId = computeProviderMessageId(
        req.body,
        phoneNumberId,
      );

      const result = await query(
        `
        INSERT INTO inbound_event
          (tenant_id, provider, provider_message_id, event_type, raw_payload, status)
        VALUES
          ($1, 'whatsapp', $2, $3, $4::jsonb, 'pending')
        ON CONFLICT (tenant_id, provider_message_id) DO NOTHING
        RETURNING id
        `,
        [
          tenantId,
          providerMessageId,
          "whatsapp.webhook",
          JSON.stringify(req.body),
        ],
      );

      req.log.info({
        msg: "inbound_event_persisted",
        correlation_id:req.id,
        tenant_id: tenantId,
        provider_message_id: providerMessageId,
        inserted: result.rowCount === 1,
      });

      return reply.code(200).send("OK");
    } catch (err) {
      console.error("Webhook error:", err);
      return reply.code(500).send("Internal error");
    }
  });
}

module.exports = { route };
