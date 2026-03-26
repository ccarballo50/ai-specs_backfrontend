const {} = require("./routes/command.v1.conversationCreate");

const {} = require("./routes/read.v1.conversationSummaryCard");

const whatsappWebhookRoutes = require("./routes/integration.v1.whatsappWebhook");

const {} = require("./routes/read.v1.tenantDashboard");

const fastifyPostgres = require("@fastify/postgres");

const fastify = require("fastify");
const { cfg } = require("./config");
const correlationMiddleware = require("./middleware/correlation");
const rateLimit = require("@fastify/rate-limit");
const loadRoutes = require("./utils/loadRoutes");

async function main() {
  const app = fastify({
    logger: { level: cfg.logLevel },
    bodyLimit: 1048576,
  });

  app.addHook("onRequest", correlationMiddleware);
  /*
  await app.register(rateLimit, {
    max: 100,
    timeWindow: "1 minute",
    allowList: (req) => {
      if (req.url.startsWith("/integration/v1/whatsapp/webhook")) {
        return true;
      }
      return false;
    },
  });
  */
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

  app.get("/read/v1/metrics", async () => {
    return {
      tenants: 3,
      messages: 124,
      failed: 2,
      queue: 5,
    };
  });

  app.setErrorHandler((err, req, reply) => {
    const status = err.statusCode || 500;

    req.log.error({
      msg: "error",
      status,
      err: String(err),
      correlation_id: req.correlationId || null,
    });

    reply.code(status).send({
      data: null,
      meta: {
        error: true,
        status,
        correlation_id: req.correlationId || null,
      },
    });
  });

  await app.register(fastifyPostgres, {
    connectionString: process.env.DATABASE_URL,
  });

  await loadRoutes(app);

  await app.register(whatsappWebhookRoutes);

  console.log(app.printRoutes());

  await app.listen({
    port: cfg.port,
    host: "0.0.0.0",
  });
}

main().catch((err) => {
  console.error(
    JSON.stringify({
      msg: "fatal",
      err: String(err),
    }),
  );
  process.exit(1);
});
