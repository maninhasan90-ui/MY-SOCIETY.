
import { decodeProtectedHeader, importX509, jwtVerify } from "jose";

const FIREBASE_PROJECT_ID = "my-society-c5e79";
const CERT_URL =
  "https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com";

let certCache = null;
let certExpiry = 0;

async function getFirebaseCerts() {
  if (certCache && Date.now() < certExpiry) {
    return certCache;
  }

  const response = await fetch(CERT_URL);

  if (!response.ok) {
    throw new Error("Firebase certificate fetch failed");
  }

  certCache = await response.json();

  const cacheControl = response.headers.get("Cache-Control") || "";
  const maxAge = Number(
    cacheControl.match(/max-age=(\d+)/)?.[1] || 300
  );

  certExpiry = Date.now() + maxAge * 1000;

  return certCache;
}

async function verifyFirebaseToken(token) {
  const header = decodeProtectedHeader(token);

  if (header.alg !== "RS256" || !header.kid) {
    throw new Error("Invalid token header");
  }

  const certs = await getFirebaseCerts();
  const cert = certs[header.kid];

  if (!cert) {
    certCache = null;
    certExpiry = 0;
    throw new Error("Unknown signing key");
  }

  const publicKey = await importX509(cert, "RS256");

  const { payload } = await jwtVerify(token, publicKey, {
    algorithms: ["RS256"],
    audience: FIREBASE_PROJECT_ID,
    issuer: `https://securetoken.google.com/${FIREBASE_PROJECT_ID}`
  });

  if (!payload.sub || payload.sub.length > 128) {
    throw new Error("Invalid user");
  }

  return payload;
}

function json(data, status = 200) {
  return Response.json(data, {
    status,
    headers: {
      "Cache-Control": "no-store"
    }
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return json({
        status: "ok",
        service: "MY SOCIETY Voice Room",
        listeners: "unlimited",
        speakerSeats: 10
      });
    }

    if (
      request.method !== "POST" ||
      !url.pathname.startsWith("/room/")
    ) {
      return json({ error: "Not found" }, 404);
    }

    const roomName = url.pathname.split("/")[2];

    if (
      !roomName ||
      roomName.length > 64 ||
      !/^[a-zA-Z0-9_-]+$/.test(roomName)
    ) {
      return json({ error: "Invalid room name" }, 400);
    }

    const authorization = request.headers.get("Authorization") || "";
    const match = authorization.match(/^Bearer\s+(.+)$/i);

    if (!match) {
      return json({ error: "Authentication required" }, 401);
    }

    let user;

    try {
      user = await verifyFirebaseToken(match[1]);
    } catch {
      return json({ error: "Invalid or expired Firebase token" }, 401);
    }

    let body;

    try {
      body = await request.json();
    } catch {
      return json({ error: "Invalid JSON" }, 400);
    }

    const allowedActions = [
      "join",
      "claim",
      "release",
      "heartbeat",
      "leave",
      "state"
    ];

    if (!allowedActions.includes(body.action)) {
      return json({ error: "Invalid action" }, 400);
    }

    const id = env.ROOM_COORDINATOR.idFromName(roomName);
    const room = env.ROOM_COORDINATOR.get(id);

    const internalRequest = new Request(
      "https://room.internal/",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          action: body.action,
          uid: user.sub,
          name:
            typeof body.name === "string"
              ? body.name.slice(0, 40)
              : "Member"
        })
      }
    );

    return room.fetch(internalRequest);
  }
};
export { RoomCoordinator } from "./room-coordinator.js";
