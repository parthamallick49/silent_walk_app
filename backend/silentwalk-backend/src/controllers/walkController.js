const WalkSession = require("../models/WalkSession");
const User = require("../models/User");
const { sendToToken } = require("../utils/fcm");
const { emitToWalkRoom } = require("../utils/socket");

/**
 * Start a walk:
 * body: { guardianIds (array of userIds), notes? }
 */
exports.startWalk = async (req, res, next) => {
  try {
    const walkerId = req.user.id;
    const { guardianIds = [], notes, startPoint, endPoint } = req.body;

    if (!startPoint) {
      return res.status(400).json({ message: "Start point is required" });
    }

    const start = {
      latitude: startPoint.latitude,
      longitude: startPoint.longitude,
      timestamp: startPoint.timestamp ? new Date(startPoint.timestamp) : new Date(),
    };

    const path = [start];

    const session = await WalkSession.create({
      walkerId,
      guardianIds,
      startTime: new Date(),
      isActive: true,
      notes,
      path,
      lastKnownLocation: start,
      endPoint, // optional if added to schema
    });

    res.status(201).json(session);
  } catch (err) {
    next(err);
  }
};



/**
 * Add location points:
 * params: sessionId
 * body: { points: [{ latitude, longitude, timestamp (ISO) }] }
 */
exports.addLocations = async (req, res, next) => {
  try {
    const walkerId = req.user.id;
    const { sessionId } = req.params;
    const { points } = req.body;

    if (!Array.isArray(points) || !points.length) return res.status(400).json({ error: "points required" });

    const session = await WalkSession.findOne({ _id: sessionId, walkerId, isActive: true });
    if (!session) return res.status(404).json({ error: "Active session not found" });

    // Append points to session.path and update lastKnownLocation
    const docs = points.map(p => ({
      latitude: p.latitude,
      longitude: p.longitude,
      timestamp: p.timestamp ? new Date(p.timestamp) : new Date()
    }));

    // push and limit memory: for high-volume you might write points to separate collection, but this is MVP
    session.path.push(...docs);
    const last = docs[docs.length - 1];
    session.lastKnownLocation = last;
    session.motionStopped = false; // receiving points => not stopped
    await session.save();

    // emit last point to session room so guardians see update live
    emitToWalkRoom(session._id, "point", last);

    res.json({ inserted: docs.length });
  } catch (err) { next(err); }
};

/**
 * End walk
 */
exports.endWalk = async (req, res, next) => {
  try {
    const walkerId = req.user.id;
    const { sessionId } = req.params;
    const session = await WalkSession.findOne({ _id: sessionId, walkerId, isActive: true });
    if (!session) return res.status(404).json({ error: "Active session not found" });

    session.isActive = false;
    session.endTime = new Date();
    await session.save();

    emitToWalkRoom(session._id, "walk_ended", { sessionId: session._id });

    // Return the ended session object
    res.json(session);
  } catch (err) { next(err); }
};


/**
 * Get active sessions for guardian or walker
 */
exports.getSessionsForUser = async (req, res, next) => {
  try {
    const uid = req.user.id;
    const sessions = await WalkSession.find({
      $or: [{ walkerId: uid }, { guardianIds: uid }]
    }).sort({ startTime: -1 }).limit(50).lean();

    // Return array directly
    res.json(sessions);
  } catch (err) { next(err); }
};

