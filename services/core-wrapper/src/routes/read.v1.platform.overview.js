const { query } = require("../db/pg");

async function route(app) {
  app.get("/read/v1/platform/overview", async () => {
    const messages = await query(`
      SELECT COUNT(*)::int AS total_messages
      FROM message
    `);

    const conversations = await query(`
      SELECT COUNT(*)::int AS total_conversations
      FROM conversation
    `);

    const channels = await query(`
      SELECT COUNT(*)::int AS total_channels
      FROM channel_account
    `);

    const messages30d = await query(`
      SELECT COUNT(*)::int AS messages_last_30d
      FROM message
      WHERE created_at >= NOW() - INTERVAL '30 days'
    `);

    return {
      data: {
        total_messages: messages.rows[0].total_messages,
        total_conversations: conversations.rows[0].total_conversations,
        total_channels: channels.rows[0].total_channels,
        messages_last_30d: messages30d.rows[0].messages_last_30d,
      },
      meta: {
        error: false,
        status: 200,
      },
    };
  });
}

module.exports = { route };
