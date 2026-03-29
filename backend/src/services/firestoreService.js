const { db } = require("../config/firebase");

function sessionRef(sessionId) {
  return db.collection("interview_sessions").doc(sessionId);
}

async function getSession(sessionId) {
  const snap = await sessionRef(sessionId).get();
  if (!snap.exists) {
    return null;
  }
  return {
    id: snap.id,
    ...snap.data()
  };
}

async function getSessionAnswers(sessionId) {
  const answersSnap = await sessionRef(sessionId)
    .collection("answers")
    .orderBy("index", "asc")
    .get();

  return answersSnap.docs.map((doc) => ({
    id: doc.id,
    ...doc.data()
  }));
}

async function updateAnswerEvaluation(sessionId, answerId, payload) {
  await sessionRef(sessionId)
    .collection("answers")
    .doc(answerId)
    .set(payload, { merge: true });
}

async function updateSessionResult(sessionId, payload) {
  await sessionRef(sessionId).set(payload, { merge: true });
}

module.exports = {
  getSession,
  getSessionAnswers,
  updateAnswerEvaluation,
  updateSessionResult
};
