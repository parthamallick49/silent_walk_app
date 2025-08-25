// socket helpers: will set global io in server.js and here we expose helpers
function emitToWalkRoom(walkId, event, payload) {
  if (!global.io) return;
  const nsp = global.io.of("/walk");
  nsp.to(String(walkId)).emit(event, payload);
}

module.exports = { emitToWalkRoom };
