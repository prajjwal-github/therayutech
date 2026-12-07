# AI pose server in the video call

The AI server (repo `therayutech`, folder `upper_body_ai`) runs on this VM next
to the Spring services, as the `therayu-ai` service in `docker-compose.yml`.

```
Patient app ──camera frames (small JPEG, WebSocket)──▶ therayu-ai
     ▲                                                     │
     └──────────── body points + angles (JSON) ◀───────────┘
     │
     └── forwards each result over the call's "ai" data channel ──▶ Doctor app
```

The doctor app never connects to the AI server. It switches the AI on and off
over the call's `ai-ctl` data channel, and the patient app does the rest.

## One-time setup on 72.61.172.11

1. Clone `therayutech` next to `TherayuDevelopment` (or set `THERAYU_AI_DIR`
   in `.env` to its `upper_body_ai` folder).
2. Add to the host `.env` (never commit these):

   ```
   # Same base64 value as jwt.secret in doctor/src/main/resources/application*.properties
   THERAYU_JWT_SECRET=...
   # Browser origins of the two web apps, comma-separated
   THERAYU_AI_ALLOWED_ORIGINS=https://<patient-web-domain>,https://<doctor-web-domain>
   # Optional: CPU cap for the AI container (default 2)
   THERAYU_AI_CPUS=2
   ```

3. Build and start only this service:

   ```
   docker compose up -d --build therayu-ai
   curl -s http://127.0.0.1:8765/health
   ```

4. Give it an HTTPS name. Browsers refuse `ws://` from an `https://` page, so
   the apps use `wss://ai.therayu.com/ws` by default. Point a DNS record at the
   VM and add a site to the reverse proxy that already serves
   `api.doctor.therayu.com`. For nginx:

   ```nginx
   server {
       listen 443 ssl;
       server_name ai.therayu.com;
       # ssl_certificate ... (same certbot setup as the api.* sites)

       location / {
           proxy_pass http://127.0.0.1:8765;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection "upgrade";
           proxy_set_header Host $host;
           proxy_read_timeout 3600s;   # a call can last an hour
           proxy_buffering off;
       }
   }
   ```

   Another hostname works too: build the apps with
   `--dart-define=AI_WS_URL=wss://<host>/ws`.

## Capacity

About one CPU core per patient with AI switched on (roughly 30 ms of work per
frame at 10 frames a second, hands off). `THERAYU_AI_CPUS` caps the container
so the Spring services keep their share; raise it, or move the service to its
own VM, when more calls need AI at the same time.

## If it is down

The video call does not depend on it. The patient's self-view shows
"AI unavailable" and the doctor's AI panel says the patient's app could not
reach the AI server; audio and video carry on.
