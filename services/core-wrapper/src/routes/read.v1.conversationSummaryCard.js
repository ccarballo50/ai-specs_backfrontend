const { cfg } = require("../config");
const { query } = require("../db/pg");
const { deriveTenantIdFromAuthHeader } = require("../auth/verifyTenant");

function clampInt(v, def, min, max) {
  const n = Number.isFinite(Number(v)) ? parseInt(v, 10) : def;
  return Math.max(min, Math.min(max, n));
}

async function route(fastify) {
  fastify.get("/read/v1/conversation-summary-card", async (req, reply) => {
    const correlationId = req.headers["x-correlation-id"] || null;

    let tenant;

    try {
      tenant = await deriveTenantIdFromAuthHeader(req.headers.authorization);
    } catch (e) {
      return reply.code(e.statusCode || 401).send({
        data: [],
        meta: {
          model: "conversation-summary-card",
          version: "v1",
          limit: 0,
          offset: 0,
          count: null,
          correlation_id: correlationId
        }
      });
    }

    const limit = clampInt(req.query.limit, cfg.paging.defaultLimit, 1, cfg.paging.maxLimit);
    const offset = clampInt(req.query.offset, 0, 0, 1000000);

    const source = cfg.readModelSource;

    const sql = `
      SELECT
        conversation_id,
        client_id,
        channel,
        status,
        channel_account_id,
        message_count,
        last_message_id,
        last_message_direction,
        last_message_at
      FROM ${source}
      WHERE tenant_id = $1
      ORDER BY conversation_id
      LIMIT $2 OFFSET $3
    `;

    const res = await query(sql, [tenant.tenantId, limit, offset]);

    // 🔒 Strict OpenAPI compliance:
    // Convert bigint (returned as string by pg) to integer
    const rows = res.rows.map(r => ({
      ...r,
      message_count: r.message_count !== null ? Number(r.message_count) : null
    }));

    return reply.code(200).send({
      data: rows,
      meta: {
        model: "conversation-summary-card",
        version: "v1",
        limit,
        offset,
        count: null,
        correlation_id: correlationId
      }
    });
  });
}

module.exports = { route };
