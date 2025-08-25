const Alert = require("../models/Alert");
const WalkSession = require("../models/WalkSession");
const User = require("../models/User");
const { sendToToken } = require("../utils/fcm");
const { emitToWalkRoom } = require("../utils/socket");

/**
 * Raise alert (motion_stop or SOS). This can be called by server worker or client.
 * body: { sessionId, alertType, message }
 */
exports.raiseAlert = async (req, res, next) => {
  try {
    const { sessionId, alertType, message } = req.body;
    const session = await WalkSession.findById(sessionId);
    if (!session) return res.status(404).json({ error: "session not found" });

    const alert = await Alert.create({
      walkerId: session.walkerId,
      sessionId: session._id,
      guardianIds: session.guardianIds,
      alertType,
      message
    });

    // push notifications to guardians
    const guardians = await User.find({ _id: { $in: session.guardianIds } });
    for (const g of guardians) {
      if (g.fcmToken) {
        try {
          await sendToToken(g.fcmToken, {
            notification: { title: "SilentWalk Alert", body: message || (alertType === "sos" ? "SOS triggered" : "Motion stopped") },
            data: { type: "alert", alertId: String(alert._id), sessionId: String(session._id) }
          });
        } catch (err) {
          console.warn("FCM send failed", err.message || err);
        }
      }
    }

    // emit via socket to session room
    emitToWalkRoom(session._id, "alert", { alertId: alert._id, alertType, message });

    res.status(201).json({ alertId: alert._id });
  } catch (err) { next(err); }
};
