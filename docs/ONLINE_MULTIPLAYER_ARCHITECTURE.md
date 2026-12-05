# ShadowLord: Eternal Kingdom — Online Multiplayer Architecture

Status: architecture specification only. No production game server is deployed yet.

## Goal

Move the current Godot Android prototype from local/NPC simulation toward a persistent, authoritative online world. Players should eventually share a world, see one another, form parties and guilds, trade items, and join cooperative boss encounters.

## Recommended first backend

Use **Nakama + PostgreSQL** as the initial backend candidate.

- Nakama provides account authentication, sessions, friends, groups, chat, matchmaking, and authoritative multiplayer match infrastructure.
- PostgreSQL stores durable player, inventory, currency, guild, and market state.
- Godot 4.4 connects to Nakama through its supported client API over HTTPS and WebSocket.
- Deploy a development server first; production hosting, domain, TLS, backups, monitoring, and operating budget must be arranged before public launch.

This is a recommendation, not a claim that a server is already running. Keep backend credentials and admin keys out of the Android client and Git repository.

## Authority and anti-cheat rules

The server is the source of truth for:
- Gold, inventory quantities, item ownership, equipment, hunter progression, and quest rewards.
- Market listings, purchases, cancellations, and trade settlement.
- Guild membership, permissions, treasury, raid rewards, and event rankings.
- Player position/state in shared areas and combat outcomes in online encounters.

The client may request an action but must never decide its own reward, currency balance, item drop, damage result, or purchase settlement. Validate ownership, quantity, price, cooldown, level requirements, and request rate on the server. Use atomic database transactions for all currency/item transfers. Add idempotency keys to purchase and reward requests to prevent duplicate claims.

## Initial data model

- `users`: account identity and creation metadata.
- `player_profiles`: display name, level, region, appearance, last login.
- `player_wallets`: currency balances; changes recorded in a ledger.
- `player_inventory`: item instance, template, quantity, enhancement, owner.
- `hunter_rosters`: hunter instance, class, grade, level, equipment.
- `guilds` and `guild_members`: guild metadata, role, contribution.
- `market_listings`: seller, item instance/quantity, price, expiry, status.
- `currency_ledger` and `item_transfer_ledger`: auditable transaction history.
- `world_events` and `raid_results`: event state and validated results.

Use unique IDs for item instances. Never trust a client-supplied item name or price as proof of ownership/value.

## Online feature rollout

### Phase 1 — Accounts and persistence
1. Register/login and session refresh.
2. Create/load player profile.
3. Save/load server-owned gold, inventory, hunters, and progression.
4. Migrate local save data carefully; do not overwrite a server profile with stale local data.

Acceptance: two devices can log into the same account and see the same saved profile; a client cannot set its own gold or level.

### Phase 2 — Shared kingdom
1. Join a shared hub instance.
2. Replicate player presence and movement.
3. Show player names and online status.
4. Add reconnect, timeout, and server-side movement validation.

Acceptance: two separate devices see each other in the same hub and recover cleanly after reconnecting.

### Phase 3 — Social systems
1. Global, party, and guild chat with moderation/rate limits.
2. Friends, party invites, party leader, leave/kick rules.
3. Guild creation, roles, invitations, and persistent membership.

Acceptance: players on separate devices can chat, form a party, and join the same guild.

### Phase 4 — Secure trading and economy
1. Create/cancel listings and browse market.
2. Purchase with atomic gold debit and item transfer.
3. Direct player-to-player trade with both-side confirmation and server timeout.
4. Trade history, listing expiry, anti-scam checks, and rate limits.

Acceptance: concurrent purchase attempts cannot duplicate an item or spend the same gold twice.

### Phase 5 — Cooperative content
1. Matchmaking for dungeons and raid instances.
2. Server-authoritative enemy health, damage, drops, and rewards.
3. Daily/weekly event schedule and leaderboards.
4. Reconnect handling and instance cleanup.

Acceptance: multiple players participate in the same boss encounter and receive validated rewards exactly once.

## Security and operations checklist

- TLS for all public traffic; secure session tokens and refresh flow.
- Admin/server secrets only in hosting environment variables or secret manager.
- Database backups and tested restore procedure.
- Request validation, rate limits, anti-replay/idempotency, audit logs.
- Server-side moderation/reporting and account suspension tools.
- Metrics for concurrent users, latency, crashes, database load, and economy anomalies.
- Load testing before opening public registration.

## Important current prototype limitations

The existing kingdom, guild, NPC trade board, auto-hunting, and save file are local prototype systems. They are not yet shared between players. The current Actions build validates the Android/Godot project pipeline only; it does not prove online connectivity or device testing.

## Next implementation milestone

Set up a separate development Nakama + PostgreSQL environment, then add a Godot login/session client and a server-backed player profile. Do not expose a fake “Online” status until a real server connection and authenticated session have been verified.
