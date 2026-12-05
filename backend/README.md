# ShadowLord development backend

This folder provides a **local development stack** for Nakama + PostgreSQL. It does not deploy a public server and does not yet connect the Godot client to authenticated Nakama sessions.

## Requirements

- Docker Engine
- Docker Compose plugin

## Start locally

From the repository root:

1. Copy `backend/.env.example` to `backend/.env`.
2. Replace `POSTGRES_PASSWORD` with a long, unique local password. Keep `NAKAMA_SERVER_KEY=defaultkey` for this development client; if you change it, also change `CLIENT_API_KEY` in `godot/scripts/nakama_auth.gd` to the exact same value. The Nakama client key is public client configuration, not an admin credential.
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


## Nakama Godot SDK used by Android CI

The Android workflow downloads the official Heroic Labs Nakama Godot SDK v3.4.0 into `godot/addons/` before Godot validates and exports the project. The project autoloads `Nakama.gd`; the account session created by the existing email login is restored by the SDK and used to open a realtime socket. The client then joins the named match `eternal-kingdom-global` through `NakamaMultiplayerBridge`, which provides Godot's high-level MultiplayerAPI over Nakama realtime.

For local editor development, download the official SDK release from:
https://github.com/heroiclabs/nakama-godot/releases/tag/v3.4.0

Extract its `addons/` directory into `godot/addons/`. Keep the SDK's Apache-2.0 license and notices with the project.

## Realtime world status and limitations

- The Android build workflow installs the SDK automatically; the source repository does not vendor the SDK files.
- The named match is a Nakama relayed realtime match. It is not yet a persistent authoritative MMO world; match lifetime and server-side game rules still need to be implemented.
- The client needs a reachable Nakama host/domain and an active Nakama + PostgreSQL deployment. `127.0.0.1` only refers to the same device/computer and will not reach a remote host from an Android phone.
- Current movement replication is a prototype. Before public release, move player state validation and game/economy authority to trusted server-side runtime code.


## Named realtime match handler

The backend mounts `backend/data` at Nakama's data directory and loads Lua runtime modules from `/nakama/data/modules`. The module `eternal_kingdom.lua` registers the match handler `eternal_kingdom_global`, which is the match name requested by the Godot client. It currently relays Godot multiplayer packets for development and caps a room at 24 peers. This is a relay prototype, not server-authoritative gameplay; do not expose it publicly without server-side validation, anti-cheat controls, and production hardening.

After adding or changing the Lua module, restart Nakama:

```sh
docker compose --env-file backend/.env -f backend/docker-compose.yml up -d --force-recreate nakama
docker compose --env-file backend/.env -f backend/docker-compose.yml logs -f nakama
```
