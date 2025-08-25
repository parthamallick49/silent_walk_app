const mongoose = require("mongoose");

const ContactSchema = new mongoose.Schema({
  name: String,
  phone: String,
  relation: String
}, { _id: false });

const UserSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, unique: true, sparse: true },
  phone: { type: String, unique: true, sparse: true },
  passwordHash: { type: String, required: true },
  // Both arrays allow a user to be walker and guardian for others
  guardians: [{ type: mongoose.Schema.Types.ObjectId, ref: "User" }], // user's guardians (user ids)
  walkers: [{ type: mongoose.Schema.Types.ObjectId, ref: "User" }],   // user's walkers (user ids) -- useful for guardian
  fcmToken: { type: String }, // push token for notifications
  emergencyContacts: [ContactSchema],
  settings: {
    stillnessSeconds: { type: Number, default: 45 },
    shareIntervalSeconds: { type: Number, default: 5 },
    batteryMode: { type: String, enum: ["auto","eco","performance"], default: "auto" },
    retentionDays: { type: Number, default: Number(process.env.LOCATION_TTL_DAYS || 30) }
  }
}, { timestamps: true });

module.exports = mongoose.models.User || mongoose.model("User", UserSchema);
