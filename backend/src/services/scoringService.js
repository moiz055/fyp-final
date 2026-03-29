const { generateEmbedding, rubricScoreAnswer } = require("./geminiService");
const { cosineSimilarity } = require("../utils/cosineSimilarity");
const { clampScore, clampUnit } = require("../utils/clampScore");
const { sanitizeText, truncateText, isBlank } = require("../utils/textUtils");

function buildSkippedPayload(message) {
  return {
    relevanceScore: 0,
    accuracyScore: 0,
    cosineSimilarity: 0,
    embeddingScore: 0,
    shortFeedback: message,
    evaluationStatus: "skipped",
    evaluatedAt: new Date()
  };
}

async function evaluateSingleAnswer(answerDoc) {
  const questionText = sanitizeText(truncateText(answerDoc.questionText, 2500), 2500);
  const correctAnswer = sanitizeText(truncateText(answerDoc.correctAnswer, 3500), 3500);
  const userAnswerRaw = sanitizeText(truncateText(answerDoc.userAnswer, 3500), 3500);

  if (!questionText || !correctAnswer) {
    return buildSkippedPayload("Missing question or reference answer.");
  }

  if (isBlank(userAnswerRaw)) {
    return buildSkippedPayload("No answer was provided.");
  }

  try {
    const [correctEmbedding, userEmbedding] = await Promise.all([
      generateEmbedding(correctAnswer),
      generateEmbedding(userAnswerRaw)
    ]);

    const cosine = cosineSimilarity(correctEmbedding, userEmbedding);
    const sim01 = clampUnit((cosine + 1) / 2);
    const embeddingScore = clampScore(Math.round(sim01 * 100), 0, 100);

    const rubric = await rubricScoreAnswer({
      questionText,
      correctAnswer,
      userAnswer: userAnswerRaw
    });

    const geminiRelevance = clampScore(Math.round(rubric.relevanceScore), 0, 100);
    const geminiAccuracy = clampScore(Math.round(rubric.accuracyScore), 0, 100);

    const finalRelevance = clampScore(
      Math.round(0.6 * geminiRelevance + 0.4 * embeddingScore),
      0,
      100
    );

    const finalAccuracy = clampScore(
      Math.round(0.8 * geminiAccuracy + 0.2 * embeddingScore),
      0,
      100
    );

    return {
      relevanceScore: finalRelevance,
      accuracyScore: finalAccuracy,
      cosineSimilarity: Number(sim01.toFixed(4)),
      embeddingScore,
      shortFeedback: sanitizeText(rubric.feedback || "Reasonable attempt, but it can be improved.", 200),
      evaluationStatus: "evaluated",
      evaluatedAt: new Date()
    };
  } catch (error) {
    console.error(`[scoring] failed for answer ${answerDoc.id || "unknown"}`, error.message);
    return buildSkippedPayload("Evaluation failed for this answer.");
  }
}

module.exports = {
  evaluateSingleAnswer
};
