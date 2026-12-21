'use strict';
// Observe successful host polls only. Never expose tickets or player names.
const rooms = new Map();
function capture(stream, limit) {
  let bytes = 0, chunks = [];
  stream.on('data', chunk => {
    bytes += chunk.length;
    if (bytes <= limit) chunks.push(chunk);
  });
  return () => {
    if (bytes > limit) return null;
    try { return JSON.parse(Buffer.concat(chunks).toString()); }
    catch { return null; }
    finally { chunks = []; }
  };
}
function observe(req, path) {
  if (!['/room/start','/room/roster'].includes(path)) return () => {};
  const request = capture(req, 2048);
  return response => {
    const code = request()?.code;
    if (!/^[A-Z2-9]{6}$/.test(code) || response.statusCode !== 200) return;
    if (path === '/room/start') { rooms.delete(code); return; }
    const result = capture(response, 8192);
    response.once('end', () => {
      const roster = result();
      if (Array.isArray(roster)) rooms.set(code, {count: roster.length, seen: Date.now()});
    });
  };
}
function list(now = Date.now()) {
  const available = [];
  for (const [code, room] of rooms) {
    if (now - room.seen > 15000) rooms.delete(code);
    else if (room.count < 12) available.push({code, count: room.count});
  }
  return available;
}
module.exports = {observe, list};
