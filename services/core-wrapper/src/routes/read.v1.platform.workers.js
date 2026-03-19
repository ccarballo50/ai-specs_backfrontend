async function route(app) {

  app.get("/read/v1/platform/workers", async () => {

    const queue = await app.pg.query(`
      SELECT COUNT(*)::int AS pending
      FROM message_delivery
      WHERE status = 'pending'
    `);

    const processing = await app.pg.query(`
      SELECT COUNT(*)::int AS processing
      FROM message_delivery
      WHERE status = 'processing'
    `);

    const failed = await app.pg.query(`
      SELECT COUNT(*)::int AS failed
      FROM message_delivery
      WHERE status = 'failed'
    `);

    return {
      data: {
        queue: {
          pending: queue.rows[0].pending,
          processing: processing.rows[0].processing,
          failed: failed.rows[0].failed
        }
      },
      meta: { error: false, status: 200 }
    };

  });

}

module.exports = { route };
