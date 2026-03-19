const { jwtVerify, createRemoteJWKSet } = require("jose");
const { cfg } = require("../config");

let jwks = null;

function getJwks() {
  if (!cfg.auth.jwksUrl) return null;
  if (!jwks) jwks = createRemoteJWKSet(new URL(cfg.auth.jwksUrl));
  return jwks;
}

async function deriveTenantIdFromAuthHeader(authHeader) {
  // -------------------------------------------------------
  // PERMITIR PETICIONES SIN AUTH (ej. webhooks externos)
  // -------------------------------------------------------

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return { tenantId: null, subject: null };
  }

  const token = authHeader.slice("Bearer ".length).trim();
  let payload;

  if (cfg.auth.jwksUrl) {
    const { payload: p } = await jwtVerify(token, getJwks(), {
      issuer: cfg.auth.issuer || undefined,
      audience: cfg.auth.audience || undefined,
    });

    payload = p;
  } else {
    if (!cfg.auth.hsSecret) {
      const err = new Error("Auth not configured");
      err.statusCode = 500;
      throw err;
    }

    const secret = new TextEncoder().encode(cfg.auth.hsSecret);

    const { payload: p } = await jwtVerify(token, secret, {
      algorithms: [cfg.auth.alg],
    });

    payload = p;
  }

  const tenantId = payload?.[cfg.auth.tenantClaim];

  if (!tenantId || typeof tenantId !== "string") {
    const err = new Error("Invalid tenant in token");
    err.statusCode = 403;
    throw err;
  }

  return {
    tenantId,
    subject: payload.sub || null,
  };
}

module.exports = { deriveTenantIdFromAuthHeader };
