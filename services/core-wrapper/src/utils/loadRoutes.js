const fs = require("fs");
const path = require("path");

async function loadRoutes(app) {

  const routesDir = path.join(__dirname, "../routes");

  const files = fs
    .readdirSync(routesDir)
    .filter((file) => file.endsWith(".js"));

  for (const file of files) {

    const routePath = path.join(routesDir, file);

    const routeModule = require(routePath);

    if (routeModule.route) {
      await routeModule.route(app);
      app.log.info(`route loaded: ${file}`);
    }

  }

}

module.exports = loadRoutes;
