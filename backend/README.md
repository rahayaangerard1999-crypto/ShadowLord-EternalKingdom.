# ShadowLord development backend

This folder provides a **local development stack** for Nakama + PostgreSQL. It does not deploy a public server and does not yet connect the Godot client to authenticated Nakama sessions.

## Requirements

- Docker Engine
- Docker Compose plugin

## Start locally

From the repository root:

1. Copy `backend/.env.example` to `backend/.env`.
2. Replace both placeholder values with long, unique local development secrets.
3. Run:

   ```sh
   docker compose --env-file backend/.env -f backend/docker-compose.yml up -d
   ```

4. Check startup:

   ```sh
   docker compose --env-file backend/.env -f backend/docker-compose.yml ps
   docker compose --env-file backend/.env -f backend/docker-compose.yml logs -f nakama
   ```

5. Nakama client API is available locally at `http://127.0.0.1:7350`. The development console is exposed at `http://127.0.0.1:7351`.

Stop with:

```sh
docker compose --env-file backend/.env -f backend/docker-compose.yml down
```

Keep the PostgreSQL volume if you want to preserve local development data. To intentionally erase it, use `down -v`.

## Important security notes

- Do not commit `.env`, production passwords, server keys, admin credentials, or database dumps.
- The console port is for local development only. Do not expose it publicly.
- Do not publish the server key inside the Android APK. A game client must use public client authentication/session flows, while privileged server operations stay on the backend.
- Before public testing, configure a domain, TLS, firewall rules, backups, monitoring, and production secrets outside this repository.

## Current integration status

The Godot project currently contains an ENet host/join prototype. That is suitable for a controlled LAN experiment, not a persistent global MMORPG. Nakama is not yet wired into the Godot client. The next milestone is adding the Godot Nakama SDK, account registration/login, session handling, and a server-owned player profile before enabling shared-world features.
