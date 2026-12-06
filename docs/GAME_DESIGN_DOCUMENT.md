# ShadowLord: Eternal Kingdom
## Game Design Document — Unity Production Roadmap

**Genre:** Online fantasy MMORPG with Necromancer shadow collection, auto-hunting, action encounters, collection, crafting, trading, and cooperative events.  
**First platform:** Android.  
**Primary engine:** Unity 6 (6000.0 LTS family), URP, C#.  
**Visual direction:** polished HD 2.5D/isometric fantasy presentation with an optional third-person exploration camera for the first playable slice. Original art, characters, world, names, and lore.

## Core fantasy
The player is a Necromancer who defeats monsters and binds their echoes into an undead Shadow Army. Shadows keep the monster's identity and combat role, patrol bounded territories, and auto-farm while the player explores. A shadow whose HP reaches zero is permanently lost; the player must hunt and extract another creature.

## First playable slice
- Unity Android project with mobile-first performance settings.
- Cinematic title/login flow and character selection to follow after the first playable world scene.
- Shadow Village starter map, town hall, market, hunter lodge, fountain, forest edge, and locked Whispering Forest portal.
- Controllable Necromancer, third-person camera, touch movement, HUD.
- Monster encounters, extraction, shadow roster, bounded auto-farming, and permanent shadow death.

## Long-term progression
Maps unlock by level, quests, and boss defeats: Shadow Village, Whispering Forest, Cursed Cemetery, Abyss Dungeon, Forgotten Kingdom, Demon Realm. Lord/Necromancer level target 1–100. Shadow growth, equipment, quests, crafting, trade, guilds, co-op bosses, and scheduled events expand in milestones.

## Engineering rules
- Keep Android performance scalable; profile low/mid-range devices.
- Never present placeholder meshes as final character art.
- Server-authoritative backend owns accounts, progression, XP, inventory, currency, market, and combat outcomes.
- Permanent shadow death is a core rule; no free resurrection.
- A feature is complete only after runtime, save/load, reconnect where relevant, and Android device tests pass.
