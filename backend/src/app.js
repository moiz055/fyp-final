const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");

const healthRoute = require("./routes/health");
const evaluateInterviewRoute = require("./routes/evaluateInterview");

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: "1mb" }));
app.use(morgan("combined"));

app.use(healthRoute);
app.use(evaluateInterviewRoute);

app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: `Route not found: ${req.method} ${req.originalUrl}`
  });
});

app.use((error, _req, res, _next) => {
  console.error("[app] unhandled error", error);
  res.status(500).json({
    success: false,
    error: "Internal server error"
  });
});

module.exports = app;
