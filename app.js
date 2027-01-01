// Environment readiness only. Replace with your own milestone code.
require("dotenv").config({ quiet: true });
const express = require("express");
const app = express();

app.get("/", (req, res) => res.send("CAI63 environment ready"));
app.listen(Number(process.env.PORT || 3000), "0.0.0.0", () => {
  console.log("Open port 3000 in Codespaces (or your configured port).");
});
