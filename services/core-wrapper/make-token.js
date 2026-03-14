const { SignJWT } = require("jose");

const secret = new TextEncoder().encode("devsecret123");

async function makeToken(tenantId) {
  return await new SignJWT({ tenant_id: tenantId })
    .setProtectedHeader({ alg: "HS256" })
    .setIssuedAt()
    .setExpirationTime("2h")
    .sign(secret);
}

(async () => {
  console.log("TENANT_A:");
  console.log(await makeToken("a8ca0198-0af6-4ae1-b4e2-2540b11b313f"));
  console.log("\nTENANT_B:");
  console.log(await makeToken("43d09991-bcba-4a0e-a4ed-dfaccf09bd3d"));
})();

