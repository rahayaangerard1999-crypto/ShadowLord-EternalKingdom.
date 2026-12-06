# ShadowLord: Eternal Kingdom

A mobile-first 3D open-world fantasy RPG being migrated from the existing Unity prototype to Godot 4.4.1. The original Unity branch remains preserved as the migration source.

## Migration
See [MIGRATION_FROM_UNITY.md](MIGRATION_FROM_UNITY.md) for the source-to-Godot feature map, preserved gameplay requirements and migration order.

## Current Godot foundation
- Godot 4.4.1, Android export pipeline, GL Compatibility renderer.
- Third-person player controller and touch input foundation.
- ENet host/join and dedicated-server foundation.
- Existing startup/loading UI and audio manager.
- Initial Godot-side Necromancer combat script scaffold: `scripts/necromancer_combat.gd`.
- Player visual identity changed from Warrior to Necromancer.

## Gameplay target
One playable class: Necromancer. Preserve the Unity prototype's combat, progression, monster-derived shadows, shadow commands, monster ecology, open-world regions, gathering/loot/economy, guilds and kingdom invasions. The game is not feature-complete until each system has been ported, connected to scenes and tested.

## Build
Open `godot/` in Godot 4.4.1. Android APK builds run through `.github/workflows/godot-android.yml` on `godot-migration` as well as the existing branches.

## Important
The existing Godot APK is an earlier prototype, not the completed migrated Unity game. Multiplayer remains a development foundation rather than a production MMO backend.
