const MAX_SPEAKERS = 10;
const MEMBER_TIMEOUT = 45000;

export class RoomCoordinator {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.env = env;
  }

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

    const { action, uid, name } = body;

    if (!uid || typeof uid !== "string") {
      return Response.json({ error: "User required" }, { status: 400 });
    }

    const now = Date.now();

    const result = await this.ctx.storage.transaction(async (tx) => {
      const members = (await tx.get("members")) || {};

      for (const [id, member] of Object.entries(members)) {
        if (now - member.lastSeen > MEMBER_TIMEOUT) {
          delete members[id];
        }
      }

      if (action === "join") {
        members[uid] = {
          role: "listener",
          name: name || "Member",
          lastSeen: now
        };
      } else if (action === "claim") {
        if (!members[uid]) {
          return { error: "Join room first" };
        }

        const occupied = Object.values(members)
          .filter((m) => m.role === "speaker").length;

        if (members[uid].role !== "speaker" && occupied >= MAX_SPEAKERS) {
          return { error: "All 10 speaker seats are occupied" };
        }

        members[uid].role = "speaker";
        members[uid].lastSeen = now;
      } else if (action === "release") {
        if (members[uid]) {
          members[uid].role = "listener";
          members[uid].lastSeen = now;
        }
      } else if (action === "heartbeat") {
        if (members[uid]) {
          members[uid].lastSeen = now;
        }
      } else if (action === "leave") {
        delete members[uid];
      } else if (action !== "state") {
        return { error: "Unknown action" };
      }

      await tx.put("members", members);

      const list = Object.entries(members).map(([id, m]) => ({
        uid: id,
        name: m.name,
        role: m.role
      }));

      return {
        listeners: list.filter((m) => m.role === "listener").length,
        speakers: list.filter((m) => m.role === "speaker"),
        members: list,
        empty: list.length === 0
      };
    });

    if (result.error) {
      return Response.json(result, { status: 409 });
    }

    if (result.empty) {
      await this.ctx.storage.deleteAll();
      await this.ctx.storage.deleteAlarm();
    } else {
      await this.ctx.storage.setAlarm(now + MEMBER_TIMEOUT);
    }

    return Response.json(result);
  }

  async alarm() {
    const now = Date.now();

    await this.ctx.storage.transaction(async (tx) => {
      const members = (await tx.get("members")) || {};

      for (const [uid, member] of Object.entries(members)) {
        if (now - member.lastSeen > MEMBER_TIMEOUT) {
          delete members[uid];
        }
      }

      if (Object.keys(members).length === 0) {
        await tx.deleteAll();
      } else {
        await tx.put("members", members);
        await this.ctx.storage.setAlarm(now + MEMBER_TIMEOUT);
      }
    });
  }
}
