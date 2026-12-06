# Shadow Lord: Eternal Kingdom — Version 0.5.0

## Major gameplay and usability upgrade

- Added an in-game menu overlay with inventory, equipment, forge, dungeon, save, and audio controls.
- Added weapon upgrades (up to +10) that scale player and summon damage.
- Added armor upgrades (up to +10) that reduce incoming damage.
- Added a three-wave dungeon run with an elite Abyssal Knight, escalating enemy stats, floor progression, and clear rewards.
- Added inventory status for gold, potions, and shadow crystals.
- Added a responsive menu panel and persistent menu access control.
- Expanded save data with weapon/armor progression, dungeon floor, and player position; added save failure warnings and value clamping.
- Preserved the 2D isometric direction, existing boss encounter, loot, audio manager, touch controls, and autosave.

## Validation boundaries

Godot headless validation and Android export are required through GitHub Actions. A successful CI build does not establish physical-device compatibility or production Play Store signing. Frame-based character sprite animation, a full item/equipment drop table, additional maps, and device performance profiling remain future work.
