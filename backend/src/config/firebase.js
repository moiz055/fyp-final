const admin = require("firebase-admin");
const path = require("path");

if (!admin.apps.length) {
  const shouldUseServiceAccountJson =
    process.env.NODE_ENV !== "production" || Boolean(process.env.GOOGLE_APPLICATION_CREDENTIALS);

  if (shouldUseServiceAccountJson) {
    const serviceAccount = require(path.join(
      __dirname,
      "../../moiz-fyp-firebase-adminsdk-fbsvc-dcb21512dc.json"
    ));

    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
  } else {
    admin.initializeApp();
  }

  console.log("[firebase] Firebase Admin initialized");
}

const db = admin.firestore();

module.exports = { admin, db };
