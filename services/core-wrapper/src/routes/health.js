const { query } = require("../db/pg");

async function route(app) {

  app.get("/health", async () => {

    let database = "disconnected";

    try {
      await query("SELECT 1");
      database = "connected";
    } catch (err) {
      database = "error";
    }

    return {
      status: "ok",
      wrapper: "running",
      database,
      workers: "running",
      uptime_seconds: process.uptime(),
      timestamp: new Date().toISOString()
    };
  });

}

module.exports = { route };
