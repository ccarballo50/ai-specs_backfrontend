async function route(app) {
  app.get("/read/v1/platform/runtime-map", async () => {
    const channels = await app.pg.query(`
      SELECT COUNT(*)::int AS count
      FROM channel_account
    `);

    const conversations = await app.pg.query(`
      SELECT COUNT(*)::int AS count
      FROM conversation
    `);

    const messages = await app.pg.query(`
      SELECT COUNT(*)::int AS count
      FROM message
    `);

    const clients = await app.pg.query(`
      SELECT COUNT(*)::int AS count
      FROM client
    `);

    return {
      data: {
        clients: clients.rows[0].count,
        channels: channels.rows[0].count,
        conversations: conversations.rows[0].count,
        messages: messages.rows[0].count,
      },
      meta: {
        error: false,
        status: 200,
      },
    };
  });
}

module.exports = { route };
