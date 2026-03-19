function must(name) {
  const v = process.env[name];
  if (!v) {
    console.error("❌ ENV DEBUG:", process.env);
    throw new Error(`Missing env: ${name}`);
  }
  return v;
}

const cfg = {
  port: parseInt(process.env.PORT || "8081", 10),
  logLevel: process.env.LOG_LEVEL || "info",

  pg: {
    host: must("PGHOST"),
    port: parseInt(process.env.PGPORT || "5432", 10),
    database: must("PGDATABASE"),
    user: must("PGUSER"),
    password: must("PGPASSWORD"),
    ssl: false,
  },

  auth: {
    tenantClaim: process.env.TENANT_CLAIM || "tenant_id",
    jwksUrl: process.env.JWT_JWKS_URL || "",
    issuer: process.env.JWT_ISSUER || "",
    audience: process.env.JWT_AUDIENCE || "",
    hsSecret: process.env.JWT_HS256_SECRET || "",
    alg: process.env.JWT_ALG || "HS256",
  },

  readModelSource:
    process.env.READ_CONVERSATION_SUMMARY_CARD_SOURCE ||
    "read_conversation_summary_card",

  paging: {
    defaultLimit: parseInt(process.env.DEFAULT_LIMIT || "50", 10),
    maxLimit: parseInt(process.env.MAX_LIMIT || "200", 10),
  },
};

module.exports = { cfg };
