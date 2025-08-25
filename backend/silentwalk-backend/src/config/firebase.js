const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");

function init(serviceAccountPath) {
  if (!serviceAccountPath) {
    console.warn("[fcm] no service account path provided; FCM disabled");
    return;
  }
  const p = path.resolve(serviceAccountPath);
  if (!fs.existsSync(p)) {
    console.warn("[fcm] service account file not found:", p);
    return;
  }
  const serviceAccount = require(p);
  try {
    admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
    console.log("[fcm] initialized");
  } catch (e) {
    console.warn("[fcm] initializeApp error (maybe already initialized)");
  }
}
module.exports = { init, admin }; // export admin for direct use if needed
