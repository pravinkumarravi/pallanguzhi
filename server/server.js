const http = require("http");
const { WebSocketServer } = require("ws");

const PORT = parseInt(process.env.PORT || "8080", 10);
const rooms = new Map(); // code -> { host, guest, settings, createdAt }
let waitingPlayer = null; // Single-slot FIFO quick-match queue

function makeCode() {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code = "";
  for (let i = 0; i < 6; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return rooms.has(code) ? makeCode() : code;
}

function sendJson(ws, obj) {
  if (ws && ws.readyState === 1) {
    ws.send(JSON.stringify(obj));
  }
}

const server = http.createServer((req, res) => {
  if (req.url === "/health" || req.url === "/") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(
      JSON.stringify({
        ok: true,
        service: "pallanguzhi-relay",
        rooms: rooms.size,
        waiting: waitingPlayer !== null && waitingPlayer.readyState === 1,
      })
    );
    return;
  }
  res.writeHead(404);
  res.end("Not Found");
});

const wss = new WebSocketServer({ server });

wss.on("connection", (ws) => {
  ws.roomCode = null;
  ws.role = 0;
  ws.settings = null;

  ws.on("message", (raw) => {
    let msg;
    try {
      msg = JSON.parse(raw.toString());
    } catch {
      return;
    }

    if (msg.type === "ping") {
      sendJson(ws, { type: "pong" });
      return;
    }

    // Automatic Quick-Match: pair immediately if someone is waiting, else wait
    if (msg.type === "quick_match") {
      const settings = {
        seeds: msg.seeds === 6 ? 6 : 5,
        format: msg.format === "single" ? "single" : "multi",
        pasu: Boolean(msg.pasu),
      };
      ws.settings = settings;

      if (waitingPlayer && waitingPlayer !== ws && waitingPlayer.readyState === 1) {
        const host = waitingPlayer;
        waitingPlayer = null;

        const code = makeCode();
        const matchSettings = host.settings || settings;
        rooms.set(code, { host, guest: ws, settings: matchSettings, createdAt: Date.now() });
        host.roomCode = code;
        host.role = 1;
        ws.roomCode = code;
        ws.role = 2;

        sendJson(host, { type: "start", role: 1, ...matchSettings });
        sendJson(ws, { type: "start", role: 2, ...matchSettings });
      } else {
        waitingPlayer = ws;
        sendJson(ws, { type: "waiting" });
      }
      return;
    }

    if (msg.type === "create") {
      const code = makeCode();
      const settings = {
        seeds: msg.seeds === 6 ? 6 : 5,
        format: msg.format === "single" ? "single" : "multi",
        pasu: Boolean(msg.pasu),
      };
      rooms.set(code, { host: ws, guest: null, settings, createdAt: Date.now() });
      ws.roomCode = code;
      ws.role = 1;
      sendJson(ws, { type: "created", code });
      return;
    }

    if (msg.type === "join") {
      const code = String(msg.code || "").trim().toUpperCase();
      const room = rooms.get(code);
      if (!room) {
        sendJson(ws, { type: "error", reason: "room_not_found" });
        return;
      }
      if (room.guest) {
        sendJson(ws, { type: "error", reason: "room_full" });
        return;
      }
      room.guest = ws;
      ws.roomCode = code;
      ws.role = 2;

      sendJson(room.host, { type: "start", role: 1, ...room.settings });
      sendJson(room.guest, { type: "start", role: 2, ...room.settings });
      return;
    }

    const room = ws.roomCode ? rooms.get(ws.roomCode) : null;
    if (!room) return;

    if (msg.type === "move" && typeof msg.pit === "number") {
      sendJson(room.host, { type: "move", pit: msg.pit });
      sendJson(room.guest, { type: "move", pit: msg.pit });
    } else if (msg.type === "next_round") {
      sendJson(room.host, { type: "next_round" });
      sendJson(room.guest, { type: "next_round" });
    } else if (msg.type === "restart") {
      sendJson(room.host, { type: "restart" });
      sendJson(room.guest, { type: "restart" });
    }
  });

  ws.on("close", () => {
    if (waitingPlayer === ws) {
      waitingPlayer = null;
    }
    if (!ws.roomCode) return;
    const room = rooms.get(ws.roomCode);
    if (!room) return;
    const other = ws.role === 1 ? room.guest : room.host;
    if (other) {
      sendJson(other, { type: "opponent_left" });
      other.roomCode = null;
    }
    rooms.delete(ws.roomCode);
  });
});

setInterval(() => {
  const cutoff = Date.now() - 3600 * 1000;
  for (const [code, room] of rooms.entries()) {
    if (!room.guest && room.createdAt < cutoff) {
      rooms.delete(code);
    }
  }
}, 60000);

server.listen(PORT, "0.0.0.0", () => {
  console.log(`Pallanguzhi relay listening on port ${PORT}`);
});
