# Godot Core Gameplay Prototype

## Current implementation
- Godot 4 project, 2D isometric presentation.
- Keyboard movement: WASD or arrow keys.
- Real-time melee attack: Space.
- Slime enemies pursue and damage the player.
- Enemy HP bars, defeat rewards, XP, coins, level-up and respawn loop.
- Guild progression is stored locally by the GuildManager autoload.

## Run locally
1. Install Godot 4.x.
2. Clone this repository.
3. In Godot, import the project from the `godot/` folder.
4. Open the project and run the main scene (F6) or project (F5).

## Current limitations
This is a code-level prototype, not a finished game. It currently uses procedural placeholder drawings rather than final character/monster art, and does not yet include the complete inventory, equipment, necromancer summons, skills, merchants, regional gates, save system for player progression, music, or sound effects. The project has not yet been compiled or runtime-tested in the Godot editor in this workflow, and no Android APK has been produced.

## Next development milestones
1. Validate and fix the project in Godot 4.
2. Add player save/load, inventory, drops and equipment.
3. Add necromancer skills and summon AI.
4. Build connected exploration regions and dungeon gates.
5. Replace placeholder shapes with consistent production-quality 2D art and animation.
6. Add audio, settings, mobile touch controls, Android export and device testing.
