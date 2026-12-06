# Shadow Lord: Eternal Kingdom — 2D Isometric Acceptance Checklist

This checklist tracks implementation evidence on `isometric-2d`. A successful Android export is a build check, not proof that a gameplay system is complete.

## Current verified baseline

- [x] Android export workflow can produce an APK from the Godot project (run #153, commit `90a69fe`).
- [x] Project startup scene points to `res://scenes/isometric_world.tscn`, a `Node2D` scene.
- [x] 2D isometric starter-yard prototype exists.
- [x] Basic touch movement and action buttons exist.
- [x] Basic slime combat, HP, training dummy XP, and archery XP exist.
- [x] Player progression has a persistent save file and level/XP data.
- [x] Necromancer specialization data is restricted to Shadow Monarch and Plague Necromancer.
- [x] Original 3D implementation remains on `godot-migration`.

## Current implementation batch

- [x] Fix training-yard collision so the player can move inside the yard.
- [x] Keep the south gate as the only opening in the starter enclosure.
- [x] Improve the training hall, masonry, tree, and Necromancer pixel-style drawing details.
- [x] Make the touch-control positions adapt to the current viewport.
- [x] Connect the 2D HUD and player damage to persistent progression data.
- [ ] Verify the newest commits with the Android CI workflow and inspect the exported APK.

## Required production acceptance — not yet complete

### World and presentation
- [ ] Replace primitive procedural placeholder drawing with a cohesive, original pixel-art tileset and character/monster sprites.
- [ ] Add terrain transitions, props, collision layers, depth sorting, lighting, weather, day/night, and map boundaries.
- [ ] Complete Desa Elarion: exactly one starter training hall, stone perimeter, gate, training dummies, archery targets, weapon rack, torches, and readable environmental textures.
- [ ] Add animated player movement, attack, hit, death, monster, and shadow sprite states.
- [ ] Add responsive camera, safe-area-aware mobile HUD, settings, pause, loading, and accessibility options.

### Character and combat
- [ ] Complete Necromancer controls, targeting, basic attacks, mana, cooldowns, skills, status effects, loot, and combat feedback.
- [ ] Enforce awakening at level 10 and the two level-20 paths: Shadow Monarch and Plague Necromancer.
- [ ] Complete character stats, equipment, inventory, skills, save/load, death/respawn, and balance tests.

### Shadows and monster ecology
- [ ] Raise eligible defeated monsters while preserving species, abilities, and stats.
- [ ] Implement Follow, Guard, Hunt, patrol radius, auto-farm, persistent roster, and permanent shadow death.
- [ ] Implement monster hunger, feeding, hunting, reproduction, XP/growth, evolution, packs/factions, territory, invasions, and level-based intelligence.
- [ ] Add simulation limits and performance tests for large monster populations.

### Economy and kingdom
- [ ] Implement gathering, drops, materials, crafting, equipment progression, and player trading without infinite-stock vendors or quest-reward currency loops.
- [ ] Implement kingdom resources, buildings, production, upgrades, territory, and invasion defenses.
- [ ] Implement quests, dungeons, group encounters, and progression rewards without undermining the intended player-driven economy.

### Online systems and Android release
- [ ] Port and integrate authentication, authoritative multiplayer state, chat, friends, guilds, trading, and anti-cheat validation for the 2D runtime.
- [ ] Add reconnect, offline/error states, server persistence, and backend deployment/configuration.
- [ ] Verify music, SFX, launcher icon, permissions, package identity, signing, and Android lifecycle.
- [ ] Test installation and gameplay on real Android devices at low, medium, and high graphics settings.
- [ ] Run regression, performance, memory, network, save-corruption, and release-build tests.

## Rule for marking complete

Only mark a requirement complete after the feature is implemented in the active 2D runtime and has a reproducible test. Documentation, unused legacy 3D scripts, and successful APK export alone do not count as feature completion.
