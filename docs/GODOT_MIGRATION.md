# Shadow Lord: Eternal Kingdom — Godot Migration

## Decision
The active target engine is Godot 4 with GDScript. The intended game view remains 2D isometric. Unity is no longer the target for new gameplay development.

## What is in this first migration commit
- A Godot 4 project entry point in `godot/project.godot`.
- A procedural 2D isometric test scene with keyboard movement.
- A Godot autoload for offline guild data, JSON persistence, donations, NPC recruitment, boss-win progression and simulated guild wars.
- Guild progression does not include a quest chain, consistent with the questless open-world design.

## Important limitation
The previous GitHub repository did not contain a complete Unity project. It contained two C# guild scripts, a design document, a README and a 7 KB cloud-build ZIP. Therefore this is a new Godot foundation and a port of the available guild logic, not a complete automatic conversion of the old Unity game.

## Next migration stages
1. Establish and test the Godot project in Godot 4.
2. Port player stats, inventory, loot, monster AI, combat and save data as their source files become available.
3. Build the connected isometric world and region progression.
4. Replace procedural placeholders with finished character, monster, summon, environment and UI assets.
5. Add audio, Android export presets, performance profiling and device testing.

Do not describe an Android APK as built or tested until an actual Godot export and device test have succeeded.
