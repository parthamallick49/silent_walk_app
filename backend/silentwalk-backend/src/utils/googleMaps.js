const axios = require("axios");
const KEY = process.env.GOOGLE_MAPS_API_KEY;
const BASE = "https://maps.googleapis.com/maps/api";

async function getWalkingDirections(origin, destination) {
  if (!KEY) throw new Error("GOOGLE_MAPS_API_KEY not set");
  const params = {
    origin: `${origin.latitude},${origin.longitude}`,
    destination: `${destination.latitude},${destination.longitude}`,
    key: KEY,
    mode: "walking"
  };
  const url = `${BASE}/directions/json`;
  const r = await axios.get(url, { params });
  return r.data;
}

module.exports = { getWalkingDirections };
