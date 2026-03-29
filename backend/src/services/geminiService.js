const { geminiClient } = require("../config/gemini");
const { env } = require("../config/env");
const { clampScore } = require("../utils/clampScore");
const { sanitizeText, truncateText } = require("../utils/textUtils");

function extractTextFromResponse(response) {
  if (!response) {
    return "";
  }

  if (typeof response.text === "function") {
    return response.text();
  }

  if (typeof response.text === "string") {
    return response.text;
  }

  const candidate = response.candidates && response.candidates[0];
  const parts = candidate && candidate.content && candidate.content.parts;
  if (Array.isArray(parts)) {
    return parts.map((part) => part.text || "").join("\n").trim();
  }

  return "";
}

function extractEmbeddingValues(response) {
  if (!response) {
    return null;
  }

  if (response.embedding && Array.isArray(response.embedding.values)) {
    return response.embedding.values;
  }

  if (Array.isArray(response.embeddings) && response.embeddings.length > 0) {
    const first = response.embeddings[0];
    if (Array.isArray(first.values)) {
      return first.values;
    }

    if (first.embedding && Array.isArray(first.embedding.values)) {
      return first.embedding.values;
    }
  }

  return null;
}

function parseJsonObject(rawText) {
  const text = String(rawText || "")
    .replace(/```json/gi, "```")
    .replace(/```/g, "")
    .trim();

  const firstBrace = text.indexOf("{");
  const lastBrace = text.lastIndexOf("}");
  if (firstBrace === -1 || lastBrace === -1 || lastBrace <= firstBrace) {
    throw new Error(`Gemini response did not contain a JSON object: ${text.slice(0, 180)}`);
  }

  const jsonCandidate = text.slice(firstBrace, lastBrace + 1).trim();

  try {
    return JSON.parse(jsonCandidate);
  } catch (error) {
    throw new Error(
      `Invalid JSON from Gemini rubric response: ${error.message}. Raw: ${jsonCandidate.slice(0, 220)}`
    );
  }
}

async function generateEmbedding(text) {
  const cleaned = sanitizeText(truncateText(text, 6000), 6000);
  if (!cleaned) {
    return [];
  }

  const response = await geminiClient.models.embedContent({
    model: env.geminiEmbeddingModel,
    contents: cleaned
  });

  const values = extractEmbeddingValues(response);
  if (!Array.isArray(values) || values.length === 0) {
    throw new Error("Gemini embedding response did not contain valid values");
  }

  return values;
}

async function rubricScoreAnswer({ questionText, correctAnswer, userAnswer }) {
  const question = sanitizeText(truncateText(questionText, 2500), 2500);
  const correct = sanitizeText(truncateText(correctAnswer, 3500), 3500);
  const user = sanitizeText(truncateText(userAnswer, 3500), 3500);

  const prompt = [
    "You are evaluating one interview answer.",
    "Score strictly using this rubric:",
    "- relevanceScore: 0 to 100 for how well the answer addresses the question and stays on topic.",
    "- accuracyScore: 0 to 100 for factual correctness compared to the correct answer.",
    "Rules:",
    "- Penalize empty, nonsense, or extremely short answers strongly.",
    "- Keep feedback to one short sentence.",
    "- Return JSON only.",
    "- Do not use markdown.",
    "- Do not add extra keys or explanation.",
    "Output schema:",
    '{"relevanceScore":0,"accuracyScore":0,"feedback":"..."}',
    "",
    `Question: ${question}`,
    `Correct Answer: ${correct}`,
    `User Answer: ${user}`
  ].join("\n");

  const response = await geminiClient.models.generateContent({
    model: env.geminiModel,
    contents: prompt,
    config: {
      temperature: 0,
      responseMimeType: "application/json"
    }
  });

  const raw = extractTextFromResponse(response);
  if (!raw) {
    throw new Error("Gemini rubric response was empty");
  }

  const parsed = parseJsonObject(raw);
  return {
    relevanceScore: clampScore(Math.round(parsed.relevanceScore || 0), 0, 100),
    accuracyScore: clampScore(Math.round(parsed.accuracyScore || 0), 0, 100),
    feedback: sanitizeText(parsed.feedback || "Needs a clearer and more accurate response.", 200)
  };
}

module.exports = {
  generateEmbedding,
  rubricScoreAnswer
};
