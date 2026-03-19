const { query } = require("../db/pg");

async function route(app) {

  app.get("/read/v1/platform/system-health", async () => {

    let dbStatus = "ok";
    let dbLatency = null;

    try {

      const start = Date.now();

      await query(`SELECT 1`);

      dbLatency = Date.now() - start;

    } catch (err) {

      dbStatus = "error";

    }

    const channels = await query(`
      SELECT COUNT(*)::int AS total
      FROM channel_account
    `);

    const conversations = await query(`
      SELECT COUNT(*)::int AS total
      FROM conversation
    `);

    const messages = await query(`
      SELECT COUNT(*)::int AS total
      FROM message
    `);

    return {

      data: {

        wrapper: {
          status: "ok",
          uptime_seconds: Math.floor(process.uptime())
        },

        database: {
          status: dbStatus,
          latency_ms: dbLatency
        },

        runtime: {
          total_channels: channels.rows[0].total,
          total_conversations: conversations.rows[0].total,
          total_messages: messages.rows[0].total
        },

        timestamp: new Date().toISOString()

      },

      meta: {
        error: false,
        status: 200
      }

    };

  });

}

module.exports = { route };
