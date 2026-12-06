# Shadow Lord: Eternal Kingdom — 2D Isometric Migration

## Direction
- Preserve the existing game identity, lore, progression, Necromancer awakening, Shadow Monarch / Plague Necromancer paths, monster ecology, Shadow Army, economy, crafting, and kingdom systems.
- Replace the 3D presentation and third-person controls with 2D isometric pixel-art presentation.
- Starter area remains Desa Elarion with one training hall, a stone enclosure, a gate, training dummies, and an archery target.

## Branch strategy
- `godot-migration` is the preserved 3D baseline.
- `isometric-2d` is the new migration branch.
- Do not delete the 3D baseline while the 2D prototype is being validated.

## Architecture
1. Core: scene flow, save/load, event routing, settings.
2. Isometric world: tile coordinates, depth sorting, terrain, environment.
3. Actors: player, NPCs, monsters, shadows; shared stats and data definitions.
4. Combat: hit resolution, skills, cooldowns, status effects, loot.
5. Monster ecology: hunger, hunting, packs, breeding, territory, growth, evolution.
6. Shadow Army: raising, persistent species data, commands, patrol, auto-hunt, permanent death.
7. Kingdom: buildings, resources, production, crafting, defense, trade.
8. Progression: XP, levels, awakening at 10, specialization at 20.
9. Mobile UI: touch movement, contextual actions, inventory, roster, settings.
10. Presentation: pixel-art sprites, animation sets, VFX, music, SFX, launcher icon.

## Migration rules
- Reuse domain logic only after removing 3D-only dependencies such as Node3D, Vector3, MeshInstance3D, and CharacterBody3D.
- Convert world positions to 2D isometric coordinates through a single coordinate utility.
- Keep gameplay data separate from visuals so sprites can be replaced without rewriting gameplay.
- Build and validate in small increments. Never describe a feature as complete until it has been tested.
