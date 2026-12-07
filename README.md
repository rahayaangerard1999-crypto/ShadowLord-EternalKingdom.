# Shadow Lord: Eternal Kingdom

Godot 4, Android-first 2D isometric dark-fantasy action RPG.

## Current status
This repository contains an early playable prototype, not a release-ready game. It currently has basic movement and melee combat, slime enemies, XP/coins, material drops, local player saving and touch input. Character art, real sprite animations, summons, complete inventory/equipment, regions, dungeons, audio and Android release builds are still in development.

## Project
- Godot project: `godot/`
- Main scene: `godot/scenes/main.tscn`
- Current gameplay script: `godot/scripts/main.gd`
- Design: `docs/OPEN_WORLD_SURVIVAL_DESIGN.md`
- Godot status: `docs/GODOT_CORE_GAMEPLAY.md`
- Indonesia-first production plan: `docs/INDONESIA_LAUNCH_ROADMAP.md`

## Design principles
- No quests of any kind.
- One playable class: Necromancer; awakening at level 10 and specialization at level 20.
- Explore, hunt, gather, collect loot, upgrade equipment and discover dungeons.
- Mobile-first controls and readable interface.
- Consistent 2D isometric dark-fantasy visuals; placeholder shapes are not acceptable as final art.

## Run locally
1. Install Godot 4.4.1 or a compatible Godot 4.x release.
2. Import the project from the `godot/` directory.
3. Run the main scene.

## Validation
GitHub Actions performs a headless Godot import and main-scene startup check. A passing CI run is not proof of visual quality, Android export readiness or real-device compatibility.

## Android publishing
The release target is Indonesia first. Google Play distribution requires a signed Android App Bundle (AAB), store assets and compliance preparation. See the production roadmap before treating the project as launch-ready.
