const express = require("express");
const path = require("path");

const app = express();
const port = process.env.PORT || 3000;

app.get("/healthz", (_req, res) => res.status(200).send("ok"));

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
