# Godot Core Gameplay Prototype

## Current implementation
- Godot 4 project with a 2D isometric camera/presentation rendered in the main scene.
- Keyboard movement: WASD or arrow keys.
- Keyboard melee attack: Space.
- Mobile touch joystick on the lower-left area.
- Mobile attack control on the lower-right area.
- Loot pickup: E on keyboard or the upper-right touch button.
- Slime enemies pursue the player, attack at close range and show health bars.
- Melee hit feedback includes a purple slash, impact particles and a death burst.
- Defeating enemies grants XP and coins and can drop slime cores, herbs or dark essence.
- Player levels up and restores HP on level-up.
- Player level, XP, coins and material inventory are saved locally in `user://shadow_lord_player.cfg`.

## Run locally
1. Install Godot 4.4.1 or a compatible Godot 4.x release.
2. Import the project from the `godot/` folder.
3. Run the main scene (F6) or the project (F5).

## Current limitations — do not mistake this for a finished game
- The player and slime are still drawn from procedural primitive shapes. The selected hero artwork has not yet been integrated as a real animated sprite.
- There are no final character/monster sprite sheets or production animation sets.
- The current loot counters are a minimal material inventory, not a complete item bag with equipment slots, stats, sorting or item details.
- Necromancer awakening, six specializations, summon AI, skills, merchants, blacksmith, world regions, level-gated dungeons and bosses are not implemented in this prototype.
- There is no finished settings menu, audio, launcher icon or signed Android release build.
- The player save file is local/offline and has not been tested for migration, corruption recovery or device changes.
- CI headless import/startup checks do not prove visual quality, gameplay balance, Android export readiness or real-device performance.

## Next priority
1. Build a consistent art direction and integrate the selected hero as a real in-game sprite.
2. Replace procedural player/enemy shapes with illustrated sprite assets and animation states.
3. Build one polished combat arena with a complete enemy, summon and readable VFX.
4. Finish the mobile control/HUD layout and test it on Android hardware.
5. Expand systems and regions only after the visual/gameplay vertical slice passes review.

See [Indonesia-first production roadmap](INDONESIA_LAUNCH_ROADMAP.md) for milestones and release gates.
