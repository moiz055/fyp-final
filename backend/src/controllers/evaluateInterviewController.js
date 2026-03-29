const {
  getSession,
  getSessionAnswers,
  updateAnswerEvaluation,
  updateSessionResult
} = require("../services/firestoreService");
const { evaluateSingleAnswer } = require("../services/scoringService");
const { isBlank } = require("../utils/textUtils");

async function evaluateInterview(req, res) {
  try {
    const sessionId = (req.body && req.body.sessionId ? String(req.body.sessionId) : "").trim();

    if (!sessionId) {
      return res.status(400).json({
        success: false,
        error: "sessionId is required"
      });
    }

    console.log(`[evaluateInterview] start session=${sessionId}`);

    const session = await getSession(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        error: "Session not found"
      });
    }

    const answers = await getSessionAnswers(sessionId);
    console.log(`[evaluateInterview] fetched ${answers.length} answers`);

    let relevanceTotal = 0;
    let accuracyTotal = 0;
    let evaluatedAnswersCount = 0;

    for (const answer of answers) {
      const payload = await evaluateSingleAnswer(answer);

      await updateAnswerEvaluation(sessionId, answer.id, payload);
      console.log(
        `[evaluateInterview] answer=${answer.id} status=${payload.evaluationStatus} relevance=${payload.relevanceScore} accuracy=${payload.accuracyScore}`
      );

      const hasUserAnswer = !isBlank(answer.userAnswer);
      const includeInOverall = hasUserAnswer && payload.evaluationStatus === "evaluated";

      if (includeInOverall) {
        relevanceTotal += payload.relevanceScore;
        accuracyTotal += payload.accuracyScore;
        evaluatedAnswersCount += 1;
      }
    }

    const overallRelevance =
      evaluatedAnswersCount > 0 ? Math.round(relevanceTotal / evaluatedAnswersCount) : 0;
    const overallAccuracy =
      evaluatedAnswersCount > 0 ? Math.round(accuracyTotal / evaluatedAnswersCount) : 0;

    const sessionPayload = {
      overallRelevance,
      overallAccuracy,
      resultReady: true,
      evaluatedAnswersCount,
      resultUpdatedAt: new Date()
    };

    await updateSessionResult(sessionId, sessionPayload);

    console.log(
      `[evaluateInterview] completed session=${sessionId} overallRelevance=${overallRelevance} overallAccuracy=${overallAccuracy} evaluatedAnswers=${evaluatedAnswersCount}`
    );

    return res.json({
      success: true,
      sessionId,
      overallRelevance,
      overallAccuracy,
      evaluatedAnswersCount
    });
  } catch (error) {
    console.error("[evaluateInterview] unexpected error", error);
    return res.status(500).json({
      success: false,
      error: "Failed to evaluate interview"
    });
  }
}

module.exports = {
  evaluateInterview
};
