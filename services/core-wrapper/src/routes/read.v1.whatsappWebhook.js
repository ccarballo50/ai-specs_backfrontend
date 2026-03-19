const VERIFY_TOKEN =
  process.env.WHATSAPP_WEBHOOK_VERIFY_TOKEN || "zonasazules_verify_token";

module.exports = async function (app) {
  // ===============================
  // 🔐 VERIFICACIÓN (GET)
  // ===============================
  app.get("/integration/v1/whatsapp/webhook", async (req, reply) => {
    console.log("WEBHOOK [GET] STEP 1: request received");

    const mode = req.query["hub.mode"];
    const token = req.query["hub.verify_token"];
    const challenge = req.query["hub.challenge"];

    console.log("WEBHOOK [GET] STEP 2:", { mode, token, challenge });

    if (mode === "subscribe" && token === VERIFY_TOKEN) {
      console.log("WEBHOOK [GET] STEP 3: verification OK");
      return reply.code(200).send(challenge);
    }

    console.log("WEBHOOK [GET] STEP 3: verification FAILED");

    // ⚠️ IMPORTANTE: Meta acepta 200 aunque falle
    return reply.code(200).send("OK");
  });

  // ===============================
  // 📩 RECEPCIÓN EVENTOS (POST)
  // ===============================
  app.post("/integration/v1/whatsapp/webhook", async (req, reply) => {
    console.log("WEBHOOK [POST] STEP 1: request received");

    const signature = req.headers["x-hub-signature-256"];
    console.log("WEBHOOK [POST] STEP 2: signature =", signature);

    // 🔓 CASO 1: SIN FIRMA (Meta verification o test)
    if (!signature) {
      console.log("WEBHOOK [POST] STEP 3: no signature → allowing");
      return reply.code(200).send("EVENT_RECEIVED");
    }

    console.log("WEBHOOK [POST] STEP 3: signature present");

    // 🔐 VALIDACIÓN (modo permisivo)
    try {
      const crypto = require("crypto");

      const appSecret = process.env.WHATSAPP_APP_SECRET;

      if (!appSecret) {
        console.log("⚠️ No WHATSAPP_APP_SECRET → skipping validation");
        return reply.code(200).send("EVENT_RECEIVED");
      }

      const rawBody = req.rawBody || "";
      const expected =
        "sha256=" +
        crypto.createHmac("sha256", appSecret).update(rawBody).digest("hex");

      console.log("WEBHOOK [POST] STEP 4: expected =", expected);

      if (signature !== expected) {
        console.log(
          "⚠️ WEBHOOK [POST] STEP 5: signature mismatch → allowing (temporary)",
        );
        return reply.code(200).send("EVENT_RECEIVED");
      }

      console.log("WEBHOOK [POST] STEP 5: signature OK");
    } catch (err) {
      console.log("WEBHOOK ERROR:", err);
      return reply.code(200).send("EVENT_RECEIVED");
    }

    // ===============================
    // 🚀 AQUÍ IRÁ TU LÓGICA REAL
    // ===============================
    console.log("WEBHOOK [POST] STEP 6: processing event");

    try {
      const body = req.body;
      console.log("WEBHOOK EVENT BODY:", JSON.stringify(body, null, 2));
    } catch (err) {
      console.log("WEBHOOK BODY ERROR:", err);
    }

    console.log("WEBHOOK [POST] STEP 7: response sent");

    return reply.code(200).send("EVENT_RECEIVED");
  });
};
