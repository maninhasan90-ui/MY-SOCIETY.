
import { DurableObject } from "cloudflare:workers";

const MAX_SPEAKERS = 10;
const MEMBER_TIMEOUT = 60000;

const cleanName = n =>
  typeof n === "string" && n.trim()
    ? n.trim().slice(0, 40)
    : "Member";

export class RoomCoordinator extends DurableObject {
  async fetch(request) {
    if (request.method !== "POST") {
      return Response.json({ error: "POST required" }, { status: 405 });
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return Response.json({ error: "Invalid JSON" }, { status: 400 });
    }

    const { action, uid } = body;

    if (typeof uid !== "string" || !uid || uid.length > 128) {
      return Response.json({ error: "User required" }, { status: 400 });
    }

    if (!["create", "join", "claim", "release", "heartbeat", "leave", "state"].includes(action)) {
      return Response.json({ error: "Unknown action" }, { status: 400 });
    }

    const now = Date.now();

    const result = await this.ctx.storage.transaction(async tx => {
      const ownerUid = await tx.get("ownerUid");
      const members = (await tx.get("members")) || {};

      for (const [id, member] of Object.entries(members)) {
        if (now - member.lastSeen > MEMBER_TIMEOUT) {
          delete members[id];
        }
      }

      if (action === "create") {
        if (ownerUid && ownerUid !== uid) {
          return { error: "Room already belongs to another owner", status: 409 };
        }

        if (!ownerUid) await tx.put("ownerUid", uid);

        members[uid] = {
          role: "owner",
          name: cleanName(body.name),
          lastSeen: now
        };
      } else {
        if (!ownerUid) {
          return { error: "Room does not exist. Create it first.", status: 404 };
        }

        if (action === "join") {
          members[uid] = {
            role: uid === ownerUid ? "owner" : "listener",
            name: cleanName(body.name),
            lastSeen: now
          };
        }

        if (action === "claim") {
          if (!members[uid]) {
            return { error: "Join room first", status: 409 };
          }

          if (uid === ownerUid) {
            return { error: "Owner already has speaking permission", status: 409 };
          }

          const count = Object.values(members)
            .filter(m => m.role === "speaker").length;

          if (members[uid].role !== "speaker" && count >= MAX_SPEAKERS) {
            return { error: "All 10 speaker seats are occupied", status: 409 };
          }

          members[uid].role = "speaker";
          members[uid].lastSeen = now;
        }

        if (action === "release" && members[uid] && uid !== ownerUid) {
          members[uid].role = "listener";
          members[uid].lastSeen = now;
        }

        if ((action === "heartbeat" || action === "state") && members[uid]) {
          members[uid].lastSeen = now;
        }

        if (action === "leave") {
          delete members[uid];
        }
      }

      await tx.put("members", members);

      const list = Object.entries(members).map(([id, m]) => ({
        uid: id,
        name: m.name,
        role: m.role
      }));

      return {
        ownerUid,
        owner: list.find(m => m.role === "owner") || null,
        listeners: list.filter(m => m.role === "listener").length,
        speakers: list.filter(m => m.role === "speaker"),
        members: list,
        speakerSeatLimit: MAX_SPEAKERS
      };
    });

    if (result.error) {
      const status = result.status || 409;
      delete result.status;
      return Response.json(result, { status });
    }

    // Keep ownerUid permanently; expire only temporary member presence.
    await this.ctx.storage.setAlarm(now + MEMBER_TIMEOUT);

    return Response.json(result);
  }

  async alarm() {
    const now = Date.now();

    await this.ctx.storage.transaction(async tx => {
      const members = (await tx.get("members")) || {};

      for (const [uid, member] of Object.entries(members)) {
        if (now - member.lastSeen > MEMBER_TIMEOUT) {
          delete members[uid];
        }
      }

      await tx.put("members", members);
    });

    // Do not delete ownerUid when the room becomes empty.
    await this.ctx.storage.setAlarm(now + MEMBER_TIMEOUT);
  }
}
