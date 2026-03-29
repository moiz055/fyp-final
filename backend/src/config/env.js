const dotenv = require("dotenv");

dotenv.config();

function toPort(value, fallback) {
  const parsed = Number.parseInt(value, 10);
  if (!Number.isFinite(parsed) || parsed <= 0) {
    return fallback;
  }
  return parsed;
}

const env = {
  nodeEnv: process.env.NODE_ENV || "development",
  port: toPort(process.env.PORT, 8080),
  geminiApiKey: process.env.GEMINI_API_KEY || "",
  geminiModel: process.env.GEMINI_MODEL || "gemini-2.5-flash",
  geminiEmbeddingModel: process.env.GEMINI_EMBEDDING_MODEL || "gemini-embedding-001",
  googleCloudProject: process.env.GOOGLE_CLOUD_PROJECT || process.env.FIREBASE_PROJECT_ID || ""
};

if (!env.geminiApiKey) {
  throw new Error("Missing required environment variable: GEMINI_API_KEY");
}

module.exports = { env };
