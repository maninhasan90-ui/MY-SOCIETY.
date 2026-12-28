
import { DurableObject } from "cloudflare:workers";

const MAX_SPEAKERS = 10;
const MEMBER_TIMEOUT = 45000;

export class RoomCoordinator extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
  }

  async fetch(request) {
    if (request.method !== "POST") {
      return Response.json(
        { error: "POST required" },
        { status: 405 }
      );
    }

    let body;

    try {
      body = await request.json();
    } catch {
      return Response.json(
        { error: "Invalid JSON" },
        { status: 400 }
      );
    }

    const { action, uid, name } = body;

    if (!uid || typeof uid !== "string") {
      return Response.json(
        { error: "User required" },
        { status: 400 }
      );
    }

    const allowedActions = [
      "join",
      "claim",
      "release",
      "heartbeat",
      "leave",
      "state"
    ];

    if (!allowedActions.includes(action)) {
      return Response.json(
        { error: "Unknown action" },
        { status: 400 }
      );
    }

    const now = Date.now();

    const result = await this.ctx.storage.transaction(
      async (tx) => {
        const members = (await tx.get("members")) || {};

        for (const [id, member] of Object.entries(members)) {
          if (now - member.lastSeen > MEMBER_TIMEOUT) {
            delete members[id];
          }
        }

        if (action === "join") {
          members[uid] = {
            role: "listener",
            name: typeof name === "string"
              ? name.slice(0, 40)
              : "Member",
            lastSeen: now
          };
        }

        else if (action === "claim") {
          if (!members[uid]) {
            return { error: "Join room first" };
          }

          const occupied = Object.values(members)
            .filter((member) => member.role === "speaker")
            .length;

          if (
            members[uid].role !== "speaker" &&
            occupied >= MAX_SPEAKERS
          ) {
            return {
              error: "All 10 speaker seats are occupied"
            };
          }

          members[uid].role = "speaker";
          members[uid].lastSeen = now;
        }

        else if (action === "release") {
          if (members[uid]) {
            members[uid].role = "listener";
            members[uid].lastSeen = now;
          }
        }

        else if (action === "heartbeat") {
          if (members[uid]) {
            members[uid].lastSeen = now;
          }
        }

        else if (action === "leave") {
          delete members[uid];
        }

        else if (action === "state") {
          if (members[uid]) {
            members[uid].lastSeen = now;
          }
        }

        await tx.put("members", members);

        const list = Object.entries(members).map(
          ([id, member]) => ({
            uid: id,
            name: member.name,
            role: member.role
          })
        );

        return {
          listeners: list.filter(
            (member) => member.role === "listener"
          ).length,

          speakers: list.filter(
            (member) => member.role === "speaker"
          ),

          members: list,
          empty: list.length === 0
        };
      }
    );

    if (result.error) {
      return Response.json(result, { status: 409 });
    }

    if (result.empty) {
      await this.ctx.storage.deleteAll();
      await this.ctx.storage.deleteAlarm();
    } else {
      await this.ctx.storage.setAlarm(
        now + MEMBER_TIMEOUT
      );
    }

    return Response.json(result);
  }

  async alarm() {
    const now = Date.now();

    const result = await this.ctx.storage.transaction(
      async (tx) => {
        const members = (await tx.get("members")) || {};

        for (const [uid, member] of Object.entries(members)) {
          if (now - member.lastSeen > MEMBER_TIMEOUT) {
            delete members[uid];
          }
        }

        const empty = Object.keys(members).length === 0;

        if (!empty) {
          await tx.put("members", members);
        }

        return { empty };
      }
    );

    if (result.empty) {
      await this.ctx.storage.deleteAll();
      await this.ctx.storage.deleteAlarm();
    } else {
      await this.ctx.storage.setAlarm(
        now + MEMBER_TIMEOUT
      );
    }
  }
}
