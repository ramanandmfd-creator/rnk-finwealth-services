const express = require("express");
const basicAuth = require("express-basic-auth");
const path = require("path");

const app = express();
const port = process.env.PORT || 3000;
const username = process.env.BASIC_AUTH_USER;
const password = process.env.BASIC_AUTH_PASSWORD;

if (!username || !password) {
  console.error("BASIC_AUTH_USER and BASIC_AUTH_PASSWORD must be configured.");
  process.exit(1);
}

app.get("/healthz", (_req, res) => res.status(200).send("ok"));

app.use(basicAuth({
  users: { [username]: password },
  challenge: true,
  realm: "RNK Investment Receipt",
  unauthorizedResponse: "Login required"
}));

app.get("/", (_req, res) => {
  res.sendFile(path.join(__dirname, "index.html"));
});

app.use((_req, res) => res.status(404).send("Not found"));

if (require.main === module) {
  app.listen(port, "0.0.0.0", () => {
    console.log("RNK Investment Receipt server listening on port " + port);
  });
}

module.exports = app;
