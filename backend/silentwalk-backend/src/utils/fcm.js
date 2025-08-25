const { admin } = require("../config/firebase");

async function sendToToken(token, payload) {
  if (!admin || !admin.messaging) {
    console.warn("[fcm] admin not initialized, skipping push");
    return null;
  }
  try {
    const message = {
      token,
      data: payload.data || {},
      notification: payload.notification || undefined
    };
    const r = await admin.messaging().send(message);
    return r;
  } catch (err) {
    console.error("[fcm] sendToToken error", err.message || err);
    throw err;
  }
}

module.exports = { sendToToken };
