const { GoogleGenerativeAI } = require("@google/generative-ai");

function getGeminiClient(apiKey) {
  if (!apiKey) {
    throw new Error("GEMINI_API_KEY is not set or passed");
  }

  return new GoogleGenerativeAI(apiKey);
}

function cleanJsonText(text) {
  if (!text) return "";
  
  // Try to find the first valid JSON object in the text
  const match = text.match(/\{[\s\S]*?\}/);
  if (match) {
    return match[0];
  }
  
  return text
    .replace(/```json/g, "")
    .replace(/```/g, "")
    .trim();
}

async function getGeminiRubricScore(
  questionText,
  correctAnswer,
  userAnswer,
  apiKey,
  retryCount = 0
) {
  const genAI = getGeminiClient(apiKey);

  const model = genAI.getGenerativeModel({
    model: "gemini-2.5-flash",
    generationConfig: {
      responseMimeType: "application/json",
      temperature: 0.3,
    },
  });

  const prompt = `You are an expert technical interviewer evaluating a candidate's answer.

Question: "${questionText}"

Correct Answer: "${correctAnswer}"

Candidate's Answer: "${userAnswer}"

Evaluate the candidate's answer based on these criteria:

1. RELEVANCE (0 to 100): Does the answer address the question and stay on topic?
2. ACCURACY (0 to 100): How correct is the answer compared to the correct answer?

Rules:
1. Relevance means how well the user answer addresses the actual question and stays on topic.
2. Accuracy means how correct the user answer is compared with the correctAnswer.
3. Penalize incorrect claims.
4. Penalize unrelated content.
5. Penalize very short answers.
6. Return ONLY valid JSON and do not return markdown. Do not return explanation outside JSON.

Return ONLY valid JSON with this exact structure:
{
  "relevanceScore": 0,
  "accuracyScore": 0,
  "feedback": "one short sentence"
}`;

  try {
    const result = await model.generateContent(prompt);
    const text = cleanJsonText(result?.response?.text());
    let parsed;
    try {
      parsed = JSON.parse(text);
    } catch (e) {
      console.error("Failed to parse JSON response:", text);
      return {
        relevanceScore: 0,
        accuracyScore: 0,
        feedback: "Could not evaluate answer."
      };
    }

    // Clamp score fields if needed or handle NaN
    const rScore = typeof parsed.relevanceScore === 'number' && !isNaN(parsed.relevanceScore) ? parsed.relevanceScore : 0;
    const aScore = typeof parsed.accuracyScore === 'number' && !isNaN(parsed.accuracyScore) ? parsed.accuracyScore : 0;

    return {
      relevanceScore: Math.max(0, Math.min(100, Math.round(rScore))),
      accuracyScore: Math.max(0, Math.min(100, Math.round(aScore))),
      feedback: typeof parsed.feedback === "string" && parsed.feedback.trim() !== "" ? parsed.feedback : "Answer evaluated",
    };
  } catch (error) {
    console.error("Error getting Gemini rubric score:", error);

    if (retryCount === 0) {
      await new Promise((resolve) => setTimeout(resolve, 1000));
      return getGeminiRubricScore(
        questionText,
        correctAnswer,
        userAnswer,
        apiKey,
        retryCount + 1
      );
    }

    console.error("Falling back after scoring failure:", error.message);
    return {
       relevanceScore: 0,
       accuracyScore: 0,
       feedback: "Score evaluation failed."
    };
  }
}

module.exports = {
  getGeminiRubricScore,
};