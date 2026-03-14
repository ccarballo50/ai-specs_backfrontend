const pino = require("pino");

const logger = pino({
  level: process.env.LOG_LEVEL || "info",
  base: {
    service: "core-inbound-worker",
  },
});

module.exports = logger;
