
import { decodeProtectedHeader, importX509, jwtVerify } from "jose";
import { RtcTokenBuilder } from "agora-token";

const FIREBASE_PROJECT_ID = "my-society-c5e79";
const CERT_URL =
  "https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com";

const TOKEN_TTL = 3600;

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

  const age = Number(
    (response.headers.get("Cache-Control") || "")
      .match(/max-age=(\d+)/)?.[1] || 300
  );

  certExpiry = Date.now() + age * 1000;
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

  const key = await importX509(cert, "RS256");

  const { payload } = await jwtVerify(token, key, {
    algorithms: ["RS256"],
    audience: FIREBASE_PROJECT_ID,
    issuer: `https://securetoken.google.com/${FIREBASE_PROJECT_ID}`
  });

  if (!payload.sub || payload.sub.length > 128) {
    throw new Error("Invalid user");
  }

  return payload;
}

const json = (data, status = 200) =>
  Response.json(data, {
    status,
    headers: { "Cache-Control": "no-store" }
  });

async function callRoom(env, roomId, payload) {
  const id = env.ROOM_COORDINATOR.idFromName(roomId);
  const stub = env.ROOM_COORDINATOR.get(id);

  const response = await stub.fetch("https://room.internal/", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  });

  return {
    response,
    data: await response.json()
  };
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return json({
        status: "ok",
        service: "MY SOCIETY Voice Room",
        speakerSeatLimit: 10
      });
    }

    if (request.method !== "POST") {
      return json({ error: "POST required" }, 405);
    }

    const match = url.pathname.match(
      /^\/room\/([A-Za-z0-9_-]{3,48})(?:\/(create|token))?$/
    );

    if (!match) {
      return json({ error: "Not found" }, 404);
    }

    const [, roomId, endpoint = "action"] = match;

    const bearer = (
      request.headers.get("Authorization") || ""
    ).match(/^Bearer\s+(.+)$/i);

    if (!bearer) {
      return json({ error: "Authentication required" }, 401);
    }

    let user;

    try {
      user = await verifyFirebaseToken(bearer[1]);
    } catch {
      return json(
        { error: "Invalid or expired Firebase token" },
        401
      );
    }

    let body = {};

    if (endpoint !== "token") {
      try {
        body = await request.json();
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }
    }

    if (endpoint === "create") {
      const r = await callRoom(env, roomId, {
        action: "create",
        uid: user.sub,
        name: body.name
      });

      return json(r.data, r.response.status);
    }

    if (endpoint === "token") {
      const r = await callRoom(env, roomId, {
        action: "state",
        uid: user.sub
      });

      if (!r.response.ok) {
        return json(r.data, r.response.status);
      }

      const member = (r.data.members || []).find(
        m => m.uid === user.sub
      );

      if (!member) {
        return json(
          { error: "Join the room before requesting a token" },
          403
        );
      }

      if (!env.AGORA_APP_ID || !env.AGORA_APP_CERTIFICATE) {
        return json({ error: "Agora secrets missing" }, 500);
      }

      const canPublishAudio =
        member.role === "owner" || member.role === "speaker";

      const token = RtcTokenBuilder.BuildTokenWithUserAccountAndPrivilege(
        env.AGORA_APP_ID,
        env.AGORA_APP_CERTIFICATE,
        roomId,
        user.sub,
        TOKEN_TTL,
        TOKEN_TTL,
        canPublishAudio ? TOKEN_TTL : 0,
        0,
        0
      );

      if (!token) {
        return json(
          { error: "Agora token generation failed" },
          500
        );
      }

      return json({
        token,
        appId: env.AGORA_APP_ID,
        channelName: roomId,
        uid: user.sub,
        role: member.role,
        videoEnabled: false,
        expiresAt: Math.floor(Date.now() / 1000) + TOKEN_TTL
      });
    }

    if (
      ![
        "join",
        "claim",
        "release",
        "heartbeat",
        "leave",
        "state"
      ].includes(body.action)
    ) {
      return json({ error: "Invalid action" }, 400);
    }

    const r = await callRoom(env, roomId, {
      action: body.action,
      uid: user.sub,
      name: body.name
    });

    return json(r.data, r.response.status);
  }
};

export { RoomCoordinator } from "./room-coordinator.js";
