const {
  route: commandRoute,
} = require("./routes/command.v1.conversationCreate");
const {
  route: readRoute,
} = require("./routes/read.v1.conversationSummaryCard");
const {
  route: whatsappWebhookRoute,
} = require("./routes/integration.v1.whatsappWebhook");
const {
  route: tenantDashboardRoute,
} = require("./routes/read.v1.tenantDashboard");

const { query } = require("./db/pg");
const fastify = require("fastify");
const { cfg } = require("./config");
const dashboardRoutes = require("./routes/read.v1.dashboard");

async function main() {
  const app = fastify({
    logger: { level: cfg.logLevel },
    bodyLimit: 1048576,
  });

  // Necesario para validar firma webhook (raw body)
  app.addContentTypeParser(
    "application/json",
    { parseAs: "string" },
    (req, body, done) => {
      req.rawBody = Buffer.from(body);
      try {
        const json = JSON.parse(body);
        done(null, json);
      } catch (err) {
        done(err, undefined);
      }
    },
  );

  // Health
  app.get("/health", async () => ({ ok: true }));

  // Metrics dashboard (temporal para frontend)
  app.get("/read/v1/metrics", async () => {
    return {
      tenants: 3,
      messages: 124,
      failed: 2,
      queue: 5,
    };
  });

  // Global error handler
  app.setErrorHandler((err, req, reply) => {
    const status = err.statusCode || 500;
    const correlationId = req.headers["x-correlation-id"] || null;

    req.log.info({
      msg: "error",
      status,
      err: String(err),
      correlationId,
    });

    reply.code(status).send({
      data: null,
      meta: {
        error: true,
        status,
        correlation_id: correlationId,
      },
    });
  });

  await readRoute(app);
  await commandRoute(app);
  await whatsappWebhookRoute(app);
  await tenantDashboardRoute(app);
  await dashboardRoutes.route(app);
  await app.listen({ port: cfg.port, host: "0.0.0.0" });
}

main().catch((err) => {
  console.error(JSON.stringify({ msg: "fatal", err: String(err) }));
  process.exit(1);
});
