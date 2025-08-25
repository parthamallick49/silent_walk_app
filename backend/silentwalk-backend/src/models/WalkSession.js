const mongoose = require("mongoose");

const LatLngSchema = new mongoose.Schema({
  latitude: Number,
  longitude: Number,
  timestamp: Date
}, { _id: false });

const WalkSessionSchema = new mongoose.Schema({
  walkerId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, index: true },
  guardianIds: [{ type: mongoose.Schema.Types.ObjectId, ref: "User" }], // registered users who can view
  startTime: { type: Date, default: Date.now },
  endTime: Date,
  isActive: { type: Boolean, default: true },
  lastKnownLocation: LatLngSchema,
  path: [LatLngSchema],
  motionStopped: { type: Boolean, default: false },
  notes: String,
  endPoint: LatLngSchema // optional ending point
}, { timestamps: true });

// Optionally create TTL index on sessions that ended long ago via a separate archival process.
// For path retention, consider a separate collection for huge volumes (not necessary for MVP).

module.exports = mongoose.models.WalkSession || mongoose.model("WalkSession", WalkSessionSchema);
