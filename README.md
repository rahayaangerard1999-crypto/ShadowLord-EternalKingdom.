# Shadow Lord: Eternal Kingdom

**Shadow Lord: Eternal Kingdom** is an Android-first, 2D isometric dark-fantasy action RPG built with Godot 4.

> Development status: active prototype. The repository is not yet a release candidate.

## Current playable systems

- Isometric world movement, keyboard input and Android touch controls.
- Necromancer progression, XP, levels, coins and six specialization choices.
- Melee combat, dodge/invulnerability, combo feedback and active skills.
- Twelve enemy archetypes, ranged attacks, enemy hit feedback and respawning.
- Abyss King dungeon encounter with three escalating attack phases and a boss health display.
- Equipment across five slots, rarity tiers, inventory, gear stats and loot drops.
- Health potions, materials, player save/load and a safe overworld return after defeat.
- Combat telegraphs, hit effects, loot readability and critical-health feedback.

## Design commitments

- No quests: no main, side, daily, weekly, hidden or guild quest chains.
- One playable base class: Necromancer. Awakening and specialization unlock through character progression.
- Progress through exploration, hunting, gathering, loot, equipment upgrades and dungeon discovery.
- Mobile-first interface and controls, with readable combat cues.
- Dark-fantasy art direction; placeholder visuals are not considered final production art.

## Project layout

- Godot project: `godot/`
- Main scene: `godot/scenes/main.tscn`
- Main gameplay script: `godot/scripts/main.gd`
- Game design: `docs/OPEN_WORLD_SURVIVAL_DESIGN.md`
- Core gameplay notes: `docs/GODOT_CORE_GAMEPLAY.md`
- Launch planning: `docs/INDONESIA_LAUNCH_ROADMAP.md`

## Run locally

1. Install Godot 4.4.1 or a compatible Godot 4.x release.
2. Open the `godot/` directory as a project in Godot.
3. Import the project and run the main scene.

## Automated validation

GitHub Actions runs a headless Godot import and main-scene startup check when game files change. A passing check confirms only that the project imports and starts in headless mode; it does **not** prove visual quality, balanced gameplay, Android compatibility, performance on physical devices or store readiness.

## Not release-ready yet

Before public release, the project still needs production-quality character and environment animation, distinct and fully realized region biomes, complete music and sound effects, accessibility and language review, performance profiling on low-end Android devices, device QA, signed Android release builds, privacy/data-safety review, store assets and a tested update/backup process.

## Android publishing

Google Play distribution requires a correctly signed Android App Bundle (AAB), store listing assets and compliance preparation. Do not treat a successful headless CI run as an Android release build. See `docs/INDONESIA_LAUNCH_ROADMAP.md` before planning a launch.
