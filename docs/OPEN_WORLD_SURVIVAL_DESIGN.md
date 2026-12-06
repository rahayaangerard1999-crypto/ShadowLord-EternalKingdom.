# ShadowLord: Eternal Kingdom — Open World Survival MMORPG

## Core fantasy
The player begins as an unknown survivor in **Desa Pemutih**. They do not start as a Necromancer or any other class. They gather resources, hunt weak creatures, craft/buy basic equipment, complete survival tasks, and earn enough experience to awaken their first class. The long-term loop is continuous farming, upgrading, exploring, defending themselves, and competing with increasingly dangerous monsters and other players.

## First hours: Desa Pemutih
- Spawn point: the central safe square in Desa Pemutih.
- Starting identity: **Adventurer / Unclassed**. No class skill tree or class-exclusive weapon at the beginning.
- Starter activities: gather wood/ore/herbs, hunt low-level slimes and small beasts, sell drops, repair/upgrade starter gear, accept village requests, and learn dodge/basic combat.
- The village is a protected safe area. Monsters cannot enter its central safe area and player-versus-player damage is disabled there.
- The village has a Hunter Board, Merchant, Blacksmith, Healer, Class Awakening Shrine, and exits into the surrounding wilderness.
- First class awakening target: character level 10 plus completion of a short survival/hunter trial. The class choice is permanent in the prototype; later respecialization can be a separate progression feature.

## Class awakening
Initial class choices:
1. Warrior — close-range weapon combat, defense, and counterattacks.
2. Mage — ranged elemental magic and area damage.
3. Archer — ranged precision, traps, and kiting.
4. Assassin — mobility, critical strikes, and stealth.
5. Necromancer — dark magic and the Shadow extraction/army system.

The player must earn the class by surviving and farming; the game must not spawn them already as a Necromancer. Each class receives its own starter weapon, basic skill, class quest chain, and later advanced specialization/awakening. Necromancer-only systems (Shadow Army and extraction) become available only after choosing Necromancer.

## Open world structure
- One continuous explorable world with roads, wilderness, ruins, caves, villages, camps, and dungeons physically connected.
- Do not require a portal teleport to move between ordinary regions. Gates may visually mark dangerous borders, but travel is by walking/riding through the world.
- Regions become progressively more dangerous. Level and quest requirements warn/limit access to high-danger areas without turning every region into a separate scene.
- Suggested progression: Desa Pemutih outskirts → Whispering Forest → Cursed Cemetery → Abyss frontier → Forgotten Kingdom → Demon Realm.
- Hidden caves, elite monster nests, resource nodes, world bosses, and rare spawn areas reward exploration.
- Monsters respawn in controlled habitats. Rare elites and bosses have longer respawn/event windows so farming has a purpose without unlimited instant rewards.

## Survival and endless farming loop
1. Explore and gather materials.
2. Hunt monsters appropriate to the player's strength.
3. Collect XP, coins, crafting materials, and equipment drops.
4. Upgrade weapon, armor, accessories, potions, and skills.
5. Defend resource routes and safe settlements from elite monsters/invasions.
6. Move into more dangerous territory for better rewards.
7. Repeat at higher difficulty, including dungeons, bosses, and world events.

Farming should remain useful at endgame through equipment progression, crafting, rare drops, class mastery, guild contribution, territory resources, and seasonal objectives. Avoid infinite farming exploits: use controlled spawn limits, reward validation, and server-side persistence when multiplayer is online.

## Monster threat and player-versus-player
- Wilderness is dangerous: aggressive monsters can chase, ambush, and contest farming routes.
- Safe settlements and designated social hubs disable PvP.
- Outside safe zones, PvP may be enabled in clearly marked contested regions. Players should see a warning before entering.
- Death in PvP and PvE needs clear rules for respawn, durability/resource loss, and anti-grief protection; no permanent character deletion.
- Higher-danger regions can host elite monsters and contested resource nodes, creating a reason to fight or cooperate.
- Guilds can defend camps/territories and organize hunts. Real guild battles and player combat require a server-authoritative multiplayer backend.


## One class only: Necromancer specializations

The game has exactly one playable class: **Necromancer**. Do not offer Warrior, Mage, Archer, or Assassin as separate classes. Every new character begins as an unclassed Adventurer in Desa Pemutih, awakens as a Necromancer after the early survival progression, then chooses one Necromancer specialization. Specializations are different builds within the same class, not separate classes.

### Specialization paths
1. **Shadow Monarch** — commands a larger, stronger Shadow formation; specializes in army orders, formation buffs, and battlefield control.
2. **Soul Reaper** — specializes in direct dark-magic damage, soul marks, burst attacks, and bonus damage against weakened enemies.
3. **Bone Commander** — raises durable skeleton guards, shields, and bone warriors; excels at frontline defense and protecting farming routes.
4. **Plague Necromancer** — spreads poison, curses, weakening effects, and damage over time across groups of monsters.
5. **Blood Necromancer** — trades health or captured vitality for power, drains life from enemies, and survives through controlled life-steal.
6. **Wraith Caller** — summons spectral spirits, uses fear/slow effects, and focuses on mobility, distraction, and ranged spirit attacks.

### Unlock and progression rules
- Suggested first awakening: character level 10 plus completion of the Hunter's Trial in/near Desa Pemutih.
- Suggested specialization selection: level 20 plus a unique specialization trial. Before level 20, the player learns the shared Necromancer basics and Shadow extraction.
- The player chooses one main specialization. Its skill tree, passive bonuses, signature skill, and Shadow army behavior are unique.
- All specializations retain the shared Necromancer identity: dark magic, soul energy, and the ability to extract eligible defeated monsters into Shadows. The specialization changes how the army and magic are used, not the base class identity.
- Specialization switching should be possible later through a rare item or expensive NPC ritual, so early choices matter without permanently trapping a player.
- Higher mastery tiers unlock at milestone levels and through class quests. Each path gets distinct visual effects, animations, and Shadow formations, not just different names or colors.
- Balance each path for solo farming, group play, boss fights, and PvP. Avoid making one specialization strictly best in every situation.

### First implementation priority
Build the shared Necromancer awakening first, then implement two fully playable paths (Shadow Monarch and Plague Necromancer) as a vertical slice. Add Bone Commander, Soul Reaper, Blood Necromancer, and Wraith Caller after the shared skill, save, UI, and balancing systems are stable. Do not pretend all six paths are implemented until each has working skills and gameplay differences.

## Technical implementation order
1. Rebuild spawn identity and save migration: new characters start unclassed in Desa Pemutih; preserve existing local saves safely.
2. Implement class awakening flow, class-specific stats/skills, and Necromancer-only Shadow Army access.
3. Rebuild the world as a connected traversable land; remove automatic portal teleporting between normal regions.
4. Add safe-zone boundaries, wilderness aggro, monster patrol/ambush, and resource gathering.
5. Add repeatable farming progression, equipment crafting/upgrade, elite spawns, dungeons, and world events.
6. Add server-authoritative accounts, shared world, chat, trade, guilds, and PvP. Until then, local AI opponents can only simulate hostile players; they are not real online players.

## Current implementation gap
The current Unity branch is an early offline prototype. It currently creates the player as a Necromancer, uses portal-triggered teleporting for region travel, uses procedural primitive models, and stores progression locally with PlayerPrefs. The guild war feature is an AI power simulation, not a live battle. These systems must be refactored to match this design before the game can be called an open-world survival MMORPG. Unity compilation, Play Mode, device performance, and APK testing are still required.
