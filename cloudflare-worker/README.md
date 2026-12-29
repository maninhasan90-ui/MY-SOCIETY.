# MY SOCIETY Voice Room

## Room Rules

- Unlimited listeners can join a room.
- Maximum 10 speaker seats.
- Only authenticated Firebase users can join.
- Owner appears at the top center.
- Available seats can be claimed by listeners.
- Released seats become available to others.
- Empty rooms are closed automatically.

## Backend

- Cloudflare Workers
- Cloudflare Durable Objects
- Firebase Authentication
- Agora RTC AccessToken2

## Security

- Never expose Agora App Certificate.
- Verify Firebase ID tokens on the server.
- Allocate speaker seats atomically.
- Keep the existing Flutter login and chat unchanged.
Cloudflare deployment trigger test.
Build trigger test 2. 
