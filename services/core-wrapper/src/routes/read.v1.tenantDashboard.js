const { query } = require("../db/pg");

async function route(app) {
  // Tenant dashboard (ya existente)
  app.get("/read/v1/tenant/dashboard", async (req, reply) => {
    const sql = `
      SELECT
        tenant_id,
        clients_total,
        clients_with_consent,
        clients_paused,
        clients_with_profile,
        clients_active_7d,
        engagement_rate_7d,
        messages_total,
        sent,
        delivered,
        failed,
        pending_messages,
        sending_messages,
        success_24h,
        failed_24h,
        delivery_success_rate_24h,
        delivery_failure_rate_24h,
        circuit_breaker_state,
        tenant_health_status
      FROM core_metrics.read_tenant_dashboard_v1
      LIMIT 10
    `;

    const result = await query(sql);

    return {
      data: result.rows,
      meta: {
        error: false,
        status: 200,
      },
    };
  });
}

module.exports = { route };
