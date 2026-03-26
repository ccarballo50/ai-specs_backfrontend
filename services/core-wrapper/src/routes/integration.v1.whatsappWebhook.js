const crypto = require("crypto");
const { query } = require("../db/pg");

function computePayloadHash(payload) {
  const str = JSON.stringify(payload || {});
  return crypto.createHash("sha256").update(str).digest("hex");
}

function safeJsonStringify(value) {
  try {
    return JSON.stringify(value);
  } catch {
    return "{}";
  }
}

function getAppSecret() {
  return process.env.WHATSAPP_APP_SECRET || "";
}

function isProduction() {
  return (process.env.NODE_ENV || "").toLowerCase() === "production";
}

function extractSignature(signatureHeader) {
  if (!signatureHeader || typeof signatureHeader !== "string") return "";
  const parts = signatureHeader.split("=");
  if (parts.length !== 2) return "";
  return parts[1];
}

function verifyMetaSignature(rawBody, signatureHeader) {
  const appSecret = getAppSecret();
  const provided = extractSignature(signatureHeader);

  if (!appSecret) {
    return {
      ok: false,
      reason: "missing_app_secret",
    };
  }

  if (!provided) {
    return {
      ok: false,
      reason: "missing_signature_header",
    };
  }

  const expected = crypto
    .createHmac("sha256", appSecret)
    .update(rawBody)
    .digest("hex");

  const providedBuffer = Buffer.from(provided, "hex");
  const expectedBuffer = Buffer.from(expected, "hex");

  if (providedBuffer.length !== expectedBuffer.length) {
    return {
      ok: false,
      reason: "signature_length_mismatch",
    };
  }

  const ok = crypto.timingSafeEqual(providedBuffer, expectedBuffer);

  return {
    ok,
    reason: ok ? "ok" : "signature_mismatch",
  };
}

function getRawBody(request) {
  if (typeof request.body === "string") return request.body;
  if (Buffer.isBuffer(request.body)) return request.body.toString("utf8");
  return safeJsonStringify(request.body || {});
}

function getWebhookEntries(body) {
  if (!body || !Array.isArray(body.entry)) return [];
  return body.entry;
}

function extractInboundItems(body) {
  const items = [];
  const entries = getWebhookEntries(body);

  for (const entry of entries) {
    const changes = Array.isArray(entry.changes) ? entry.changes : [];

    for (const change of changes) {
      const value = change && change.value ? change.value : {};
      const metadata = value.metadata || {};
      const phoneNumberId = metadata.phone_number_id || null;

      const messages = Array.isArray(value.messages) ? value.messages : [];
      for (const msg of messages) {
        const providerMessageId = msg && msg.id ? String(msg.id) : null;
        if (!providerMessageId) continue;

        items.push({
          eventType: "message_received",
          provider: "whatsapp",
          providerMessageId,
          providerEventId: providerMessageId,
          phoneNumberId,
          payload: {
            entry: [entry],
            change,
            value,
            metadata,
            message: msg,
          },
        });
      }

      const statuses = Array.isArray(value.statuses) ? value.statuses : [];
      for (const st of statuses) {
        const providerMessageId = st && st.id ? String(st.id) : null;
        if (!providerMessageId) continue;

        items.push({
          eventType: "message_status",
          provider: "whatsapp",
          providerMessageId,
          providerEventId: providerMessageId,
          phoneNumberId,
          payload: {
            entry: [entry],
            change,
            value,
            metadata,
            status: st,
          },
        });
      }
    }
  }

  return items;
}

async function resolveChannelAccount(phoneNumberId) {
  if (!phoneNumberId) return null;

  const sql = `
    SELECT id, tenant_id, channel, identifier, status
    FROM channel_account
    WHERE channel = 'whatsapp'
      AND identifier = $1
      AND status = 'active'
    LIMIT 1
  `;

  const result = await query(sql, [phoneNumberId]);
  if (!result.rows.length) return null;

  return result.rows[0];
}

async function insertInboundEvent({
  tenantId,
  channelAccountId,
  provider,
  providerMessageId,
  providerEventId,
  eventType,
  rawPayload,
  correlationId,
}) {
  const payloadHash = computePayloadHash(rawPayload);

  const sql = `
    INSERT INTO inbound_event (
      tenant_id,
      channel_account_id,
      provider,
      provider_message_id,
      provider_event_id,
      event_type,
      raw_payload,
      payload_hash,
      status,
      correlation_id,
      received_at
    )
    VALUES (
      $1, $2, $3, $4, $5, $6, $7::jsonb, $8, 'pending', $9, now()
    )
    ON CONFLICT (tenant_id, provider_message_id)
    DO NOTHING
    RETURNING id
  `;

  const params = [
    tenantId,
    channelAccountId,
    provider,
    providerMessageId,
    providerEventId,
    eventType,
    safeJsonStringify(rawPayload),
    payloadHash,
    correlationId,
  ];

  return query(sql, params);
}

module.exports = async function whatsappWebhookRoutes(fastify) {
  fastify.get(
    "/integration/v1/whatsapp/webhook",
    async function (request, reply) {
      const mode = request.query["hub.mode"];
      const token = request.query["hub.verify_token"];
      const challenge = request.query["hub.challenge"];

      const expectedToken = process.env.WHATSAPP_VERIFY_TOKEN || "";

      if (mode === "subscribe" && token && token === expectedToken) {
        request.log.info({ mode }, "whatsapp_webhook_verified");
        return reply.code(200).send(challenge);
      }

      request.log.warn({ mode }, "whatsapp_webhook_verify_rejected");
      return reply.code(403).send("forbidden");
    },
  );

  fastify.post(
    "/integration/v1/whatsapp/webhook",
    async function (request, reply) {
      const correlationId =
        request.headers["x-correlation-id"] ||
        request.id ||
        "whatsapp-webhook-no-correlation-id";

      const rawBody = getRawBody(request);
      const signatureHeader = request.headers["x-hub-signature-256"];

      const signatureCheck = verifyMetaSignature(rawBody, signatureHeader);

      if (isProduction() && process.env.WHATSAPP_ALLOW_INSECURE !== "true") {
        if (signatureCheck.reason === "missing_app_secret") {
          request.log.error(
            { correlation_id: correlationId },
            "whatsapp_webhook_missing_app_secret_in_production",
          );
          return reply.code(500).send("webhook_misconfigured");
        }

        if (!signatureCheck.ok) {
          request.log.warn(
            {
              correlation_id: correlationId,
              reason: signatureCheck.reason,
            },
            "whatsapp_webhook_invalid_signature",
          );
          return reply.code(401).send("invalid_signature");
        }
      } else {
        if (!signatureCheck.ok) {
          request.log.warn(
            {
              correlation_id: correlationId,
              reason: signatureCheck.reason,
            },
            "whatsapp_webhook_signature_not_enforced_non_production",
          );
        }
      }

      const body = request.body || {};
      const items = extractInboundItems(body);

      request.log.info(
        {
          correlation_id: correlationId,
          items_detected: items.length,
        },
        "whatsapp_webhook_received",
      );

      for (const item of items) {
        if (!item.phoneNumberId) {
          request.log.warn(
            {
              correlation_id: correlationId,
              provider_message_id: item.providerMessageId,
              event_type: item.eventType,
            },
            "whatsapp_webhook_missing_phone_number_id",
          );
          continue;
        }

        const channelAccount = await resolveChannelAccount(item.phoneNumberId);

        if (
          !channelAccount ||
          !channelAccount.id ||
          !channelAccount.tenant_id
        ) {
          request.log.warn(
            {
              correlation_id: correlationId,
              phone_number_id: item.phoneNumberId,
              provider_message_id: item.providerMessageId,
              event_type: item.eventType,
            },
            "whatsapp_webhook_channel_account_not_resolved",
          );
          continue;
        }

        const insertResult = await insertInboundEvent({
          tenantId: channelAccount.tenant_id,
          channelAccountId: channelAccount.id,
          provider: item.provider,
          providerMessageId: item.providerMessageId,
          providerEventId: item.providerEventId,
          eventType: item.eventType,
          rawPayload: item.payload,
          correlationId,
        });

        request.log.info(
          {
            correlation_id: correlationId,
            tenant_id: channelAccount.tenant_id,
            channel_account_id: channelAccount.id,
            provider_message_id: item.providerMessageId,
            provider_event_id: item.providerEventId,
            event_type: item.eventType,
            inserted: insertResult.rows.length === 1,
          },
          "whatsapp_webhook_inbound_event_enqueued",
        );
      }

      return reply.code(200).send("EVENT_RECEIVED");
    },
  );
};
