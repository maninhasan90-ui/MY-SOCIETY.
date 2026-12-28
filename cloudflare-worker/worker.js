export default {
  async fetch(request) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return Response.json({
        status: "ok",
        service: "MY SOCIETY Voice Room",
        listeners: "unlimited",
        speakerSeats: 10
      });
    }

    return Response.json(
      { error: "Not found" },
      { status: 404 }
    );
  }
};
