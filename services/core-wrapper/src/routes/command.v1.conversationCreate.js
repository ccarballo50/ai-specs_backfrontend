const { randomUUID } = require("crypto");
const { query } = require("../db/pg");
const { deriveTenantIdFromAuthHeader } = require("../auth/verifyTenant");

function isUuid(v) {
  return typeof v === "string" &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(v);
}

function pickAllowed(body) {
  const out = {};
  if (!body || typeof body !== "object") return out;

  if ("client_id" in body) out.client_id = body.client_id;
  if ("channel" in body) out.channel = body.channel;
  if ("status" in body) out.status = body.status;
  if ("channel_account_id" in body) out.channel_account_id = body.channel_account_id;

  return out;
}

async function route(fastify) {

  fastify.post("/command/v1/conversation/create", async (req, reply) => {
    const correlationId = req.headers["x-correlation-id"] || null;

    let tenant;

    try {
      tenant = await deriveTenantIdFromAuthHeader(req.headers.authorization);
    } catch (e) {
      return reply.code(e.statusCode || 401).send({
        data: null,
        meta: {
          command: "conversation.create",
          version: "v1",
          correlation_id: correlationId
        }
      });
    }

    const body = pickAllowed(req.body);

    if (!body.client_id || !isUuid(body.client_id)) {
      return reply.code(400).send({
        data: null,
        meta: { error: "client_id must be valid uuid" }
      });
    }

    const conversationId = randomUUID();

    const sql = `
     WITH client_ok AS (
      SELECT 1
      FROM client
      WHERE id = $2
       AND tenant_id = $1
     )
     INSERT INTO conversation
      (id, tenant_id, client_id, status, channel_account_id)
     SELECT
      $3, $1, $2, $4, $5
     WHERE EXISTS (SELECT 1 FROM client_ok)
     RETURNING
      id AS conversation_id,
      client_id,
      status,
      channel_account_id
    `;

    const params = [
      tenant.tenantId,
      body.client_id,
      conversationId,
      body.status ?? null,
      body.channel_account_id ?? null
    ];

    const result = await query(sql, params);

    if (result.rowCount === 0) {
      return reply.code(404).send({
        data: null,
        meta: { error: "client not found in tenant" }
      });
    }

    return reply.code(201).send({
      data: result.rows[0],
      meta: {
        command: "conversation.create",
        version: "v1",
        correlation_id: correlationId
      }
    });

  });

}

module.exports = { route };
