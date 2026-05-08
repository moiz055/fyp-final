const { getGeminiRubricScore } = require("./geminiRubricScore");
const { getEmbedding } = require("./geminiEmbeddings");
const { cosineSimilarity } = require("./cosineSimilarity");
const { FieldValue } = require("firebase-admin/firestore");

function normalizeScore(value) {
  const num = Number(value);
  if (!Number.isFinite(num)) return 0;
  return Math.max(0, Math.min(100, Math.round(num)));
}

async function evaluateInterviewSession(db, sessionId, apiKey) {
  if (!sessionId) {
    const error = new Error("sessionId is required");
    error.statusCode = 400;
    throw error;
  }

  console.log(`[evaluateInterview] Looking up session: ${sessionId}`);
  const sessionRef = db.collection("interview_sessions").doc(sessionId);
  const sessionSnap = await sessionRef.get();

  if (!sessionSnap.exists) {
    const error = new Error("Session not found");
    error.statusCode = 404;
    throw error;
  }

  console.log(`[evaluateInterview] Fetching answers for session: ${sessionId}`);
  const answersRef = sessionRef.collection("answers");
  const answersSnap = await answersRef.get();

  const results = [];
  let totalRelevance = 0;
  let totalAccuracy = 0;
  let evaluatedAnswersCount = 0;

  for (const doc of answersSnap.docs) {
    const answerId = doc.id;
    const data = doc.data();
    
    // Read required fields
    const questionText = data.questionText || "";
    const correctAnswer = data.correctAnswer || "";
    const userAnswer = data.userAnswer || "";

    const answerRef = answersRef.doc(answerId);

    if (!userAnswer || !userAnswer.trim()) {
      // Skipped or empty
      const skippedData = {
        relevanceScore: 0,
        accuracyScore: 0,
        cosineSimilarity: 0,
        embeddingScore: 0,
        shortFeedback: "No answer was provided.",
        evaluationStatus: "skipped",
        evaluatedAt: FieldValue.serverTimestamp(),
      };
      
      console.log(`[evaluateInterview] Writing skipped for answer: ${answerId}`);
      await answerRef.set(skippedData, { merge: true });
      results.push({ answerId, status: "skipped" });
      continue;
    }

    // Evaluate
    try {
      console.log(`[evaluateInterview] Generating embeddings for answer: ${answerId}`);
      const correctEmbedding = await getEmbedding(correctAnswer, apiKey);
      const userEmbedding = await getEmbedding(userAnswer, apiKey);
      
      let embeddingScore = 0;
      let rawCosineSimilarity = 0;

      if (correctEmbedding && userEmbedding) {
        rawCosineSimilarity = cosineSimilarity(correctEmbedding, userEmbedding);
        // Convert to 0-100 range: cosine is [-1, 1], so (cosine + 1) / 2 is [0, 1]
        // But some implementations just use Math.max(0, cosine) if we assume embeddings are normalized 
        // to positive quadrants, but (cosine+1)/2 is standard. 
        // Or simply rawCosineSimilarity * 100 clamped. Let's map it smoothly (cosine might be < 0).
        // Wait, the evaluateAttempt logic mapped it: (cosine + 1) / 2.
        const similarity01 = Math.max(0, Math.min(1, (rawCosineSimilarity + 1) / 2));
        embeddingScore = normalizeScore(similarity01 * 100);
      }

      console.log(`[evaluateInterview] Rubric scoring for answer: ${answerId}`);
      const rubricResult = await getGeminiRubricScore(
        questionText,
        correctAnswer,
        userAnswer,
        apiKey
      );

      const geminiRelevance = normalizeScore(rubricResult.relevanceScore);
      const geminiAccuracy = normalizeScore(rubricResult.accuracyScore);
      
      const finalRelevance = normalizeScore(0.6 * geminiRelevance + 0.4 * embeddingScore);
      const finalAccuracy = normalizeScore(0.8 * geminiAccuracy + 0.2 * embeddingScore);

      const evaluatedData = {
        relevanceScore: finalRelevance,
        accuracyScore: finalAccuracy,
        cosineSimilarity: Number(rawCosineSimilarity.toFixed(4)),
        embeddingScore,
        shortFeedback: rubricResult.feedback || "Answer evaluated",
        evaluationStatus: "evaluated",
        evaluatedAt: FieldValue.serverTimestamp(),
      };

      console.log(`[evaluateInterview] Writing evaluation for answer: ${answerId}`);
      await answerRef.set(evaluatedData, { merge: true });

      totalRelevance += finalRelevance;
      totalAccuracy += finalAccuracy;
      evaluatedAnswersCount++;

      results.push({ answerId, status: "evaluated", finalRelevance, finalAccuracy });

    } catch (error) {
      console.error(`[evaluateInterview] Error evaluating answer ${answerId}:`, error);
      // Depending on requirements, we can write an error status or safely continue
      const errorData = {
        shortFeedback: "Error during evaluation",
        evaluationStatus: "error",
        evaluatedAt: FieldValue.serverTimestamp(),
      };
      await answerRef.set(errorData, { merge: true });
    }
  }

  const overallRelevance = evaluatedAnswersCount > 0 ? normalizeScore(totalRelevance / evaluatedAnswersCount) : 0;
  const overallAccuracy = evaluatedAnswersCount > 0 ? normalizeScore(totalAccuracy / evaluatedAnswersCount) : 0;

  console.log(`[evaluateInterview] Updating overall result for session: ${sessionId}`);
  await sessionRef.set({
    overallRelevance,
    overallAccuracy,
    resultReady: true,
    evaluatedAnswersCount,
    resultUpdatedAt: FieldValue.serverTimestamp(),
    resultVersion: "nlp-v1"
  }, { merge: true });

  return {
    success: true,
    sessionId,
    overallRelevance,
    overallAccuracy,
    evaluatedAnswersCount,
  };
}

module.exports = { evaluateInterviewSession };