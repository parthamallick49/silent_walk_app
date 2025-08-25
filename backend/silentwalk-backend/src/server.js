require("dotenv").config();
const http = require("http");
const app = require("./app");
const db = require("./config/db");
const firebase = require("./config/firebase");

const PORT = process.env.PORT || 8080;

(async () => {
  try {
    await db.connect();

    // init firebase admin (for FCM)
    firebase.init(process.env.FCM_SERVICE_ACCOUNT_PATH);

    const server = http.createServer(app);
    const { Server } = require("socket.io");
    const io = new Server(server, { cors: { origin: process.env.CORS_ORIGIN || "*" } });
    global.io = io;

    // socket namespace for walk live updates
    io.of("/walk").on("connection", (socket) => {
      console.log("socket connected:", socket.id);

      // client should join rooms: { type: "session", id: sessionId } or personal room
      socket.on("join_session", ({ sessionId }) => {
        if (!sessionId) return;
        socket.join(String(sessionId));
        console.log("socket joined session", sessionId);
      });

      socket.on("leave_session", ({ sessionId }) => {
        if (!sessionId) return;
        socket.leave(String(sessionId));
      });

      // optional: personal rooms for guardians: socket.join(`user_${userId}`)
      socket.on("disconnect", () => {
        // console.log("socket disconnected", socket.id);
      });
    });

    // Ensure TTL indexes are set (for example on old data). Location TTL isn't used here; path retention via session.settings
    // You can create other indexes via Mongoose models if desired.

    server.listen(PORT, () => console.log(`SilentWalk API listening on ${PORT}`));
  } catch (err) {
    console.error("startup error", err);
    process.exit(1);
  }
})();
