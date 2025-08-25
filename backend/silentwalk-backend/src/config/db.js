const mongoose = require("mongoose");
const { MONGODB_URI } = process.env;

async function connect() {
  if (!MONGODB_URI) throw new Error("MONGODB_URI not set");
  await mongoose.connect(MONGODB_URI, { dbName: "silentwalk" });
  console.log("[mongo] connected");
}
module.exports = { connect };
