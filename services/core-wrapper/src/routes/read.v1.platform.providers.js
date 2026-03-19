async function route(app) {
  app.get("/read/v1/platform/providers", async () => {
    const result = await app.pg.query(`
      SELECT
        channel,
        COUNT(*)::int AS channels
      FROM channel_account
      GROUP BY channel
      ORDER BY channel
    `);

    return {
      data: {
        providers: result.rows,
      },
      meta: {
        error: false,
        status: 200,
      },
    };
  });
}

module.exports = { route };
