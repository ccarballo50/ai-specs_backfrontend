const { query } = require("../db/pg");

async function route(app) {
  // Activity summary
  app.get("/read/v1/dashboard/activity", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.activity_summary
    `);

    return {
      data: result.rows[0],
      meta: { error: false, status: 200 },
    };
  });

  // Reliability
  app.get("/read/v1/dashboard/reliability", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.reliability_summary
    `);

    return {
      data: result.rows[0],
      meta: { error: false, status: 200 },
    };
  });

  // Impact
  app.get("/read/v1/dashboard/impact", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.impact_summary
    `);

    return {
      data: result.rows[0],
      meta: { error: false, status: 200 },
    };
  });

  // Client engagement
  app.get("/read/v1/dashboard/engagement", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.client_engagement
    `);

    return {
      data: result.rows[0],
      meta: { error: false, status: 200 },
    };
  });

  // Messages timeseries
  app.get("/read/v1/dashboard/messages-timeseries", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.messages_timeseries_30d
      ORDER BY day
    `);

    return {
      data: result.rows,
      meta: { error: false, status: 200 },
    };
  });

  // Recent activity
  app.get("/read/v1/dashboard/recent-activity", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.recent_activity
      ORDER BY created_at DESC
      LIMIT 50
    `);

    return {
      data: result.rows,
      meta: { error: false, status: 200 },
    };
  });

  // Channel health
  app.get("/read/v1/dashboard/channel-health", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.channel_health
    `);

    return {
      data: result.rows,
      meta: { error: false, status: 200 },
    };
  });

  // Live activity stream
  app.get("/read/v1/dashboard/live-stream", async () => {
    const result = await query(`
      SELECT *
      FROM core_dashboard.live_activity_stream
      ORDER BY created_at DESC
      LIMIT 100
    `);

    return {
      data: result.rows,
      meta: { error: false, status: 200 },
    };
  });

  // ⭐ Dashboard overview (aggregated)
  app.get("/read/v1/dashboard/overview", async () => {
    const activity = await query(
      `SELECT * FROM core_dashboard.activity_summary`,
    );
    const reliability = await query(
      `SELECT * FROM core_dashboard.reliability_summary`,
    );
    const impact = await query(`SELECT * FROM core_dashboard.impact_summary`);
    const engagement = await query(
      `SELECT * FROM core_dashboard.client_engagement`,
    );
    const channelHealth = await query(
      `SELECT * FROM core_dashboard.channel_health`,
    );

    return {
      data: {
        activity: activity.rows[0],
        reliability: reliability.rows[0],
        impact: impact.rows[0],
        engagement: engagement.rows[0],
        channel_health: channelHealth.rows,
      },
      meta: {
        error: false,
        status: 200,
      },
    };
  });
}

module.exports = { route };
