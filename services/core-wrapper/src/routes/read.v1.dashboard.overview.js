'use strict';

const { query } = require("../db/pg");

async function route(app) {

  app.get("/read/v1/dashboard/overview", async (request, reply) => {
    try {

      // Obtener métricas de actividad
      const activityResult = await query(`
        SELECT
          snapshot_date,
          messages_today,
          messages_month,
          clients_contacted_today,
          clients_contacted_month
        FROM dashboard_activity
        ORDER BY snapshot_date DESC
        LIMIT 1
      `);

      // Obtener métricas de fiabilidad
      const reliabilityResult = await query(`
        SELECT
          delivered,
          failed,
          pending,
          success_rate
        FROM dashboard_reliability
        ORDER BY snapshot_date DESC
        LIMIT 1
      `);

      const activity = activityResult.rows[0] || {};
      const reliability = reliabilityResult.rows[0] || {};

      return reply.send({
        data: {
          snapshot_date: activity.snapshot_date || null,
          messages_today: activity.messages_today || 0,
          messages_month: activity.messages_month || 0,
          clients_contacted_today: activity.clients_contacted_today || 0,
          clients_contacted_month: activity.clients_contacted_month || 0,
          delivered: reliability.delivered || 0,
          failed: reliability.failed || 0,
          pending: reliability.pending || 0,
          success_rate: reliability.success_rate || 0
        },
        meta: {
          error: false,
          status: 200
        }
      });

    } catch (error) {

      request.log.error(error);

      return reply.code(500).send({
        data: null,
        meta: {
          error: true,
          status: 500
        }
      });

    }
  });

}

module.exports = { route };
