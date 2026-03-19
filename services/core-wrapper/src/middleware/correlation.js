const crypto = require("crypto");

async function correlationMiddleware(req, reply) {
  console.log("CORRELATION MIDDLEWARE RUNNING");
  const headerId = req.headers["x-correlation-id"];
  const correlationId = headerId || crypto.randomUUID();

  req.correlationId = correlationId;

  reply.header("X-Correlation-ID", correlationId);
}

module.exports = correlationMiddleware;
