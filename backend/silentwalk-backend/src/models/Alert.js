const mongoose = require("mongoose");

const AlertSchema = new mongoose.Schema({
  walkerId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
  sessionId: { type: mongoose.Schema.Types.ObjectId, ref: "WalkSession" },
  guardianIds: [{ type: mongoose.Schema.Types.ObjectId, ref: "User" }],
  alertType: { type: String, enum: ["motion_stop","sos"], required: true },
  message: String
}, { timestamps: true });

module.exports = mongoose.models.Alert || mongoose.model("Alert", AlertSchema);
