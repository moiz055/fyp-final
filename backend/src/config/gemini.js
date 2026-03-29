const { GoogleGenAI } = require("@google/genai");
const { env } = require("./env");

const geminiClient = new GoogleGenAI({
  apiKey: env.geminiApiKey
});

module.exports = { geminiClient };
