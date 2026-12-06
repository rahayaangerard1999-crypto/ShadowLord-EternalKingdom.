# ShadowLord: Eternal Kingdom — Open World Farming & Trading MMORPG

## Core direction
ShadowLord is a questless open-world sandbox MMORPG. There are no main quests, side quests, daily quests, weekly quests, hidden quests, quest boards or mandatory task chains. Players choose their own activities.

The core loop is exploration, hunting, gathering, looting, leveling, equipping, upgrading and trading. Players build their own progression through time spent farming and choosing where to explore.

## Starting experience
- Start as an Adventurer in Desa Pemutih.
- New characters begin with an empty inventory and no starting coins or consumables.
- No quest tutorial, objective tracker, quest marker or mandatory task.
- Necromancer awakening is available at character level 10. This is a level milestone, not a quest reward.
- At level 20, choose one Necromancer specialization without a trial quest.
- Exactly one playable class: Necromancer, with six specialization paths: Shadow Monarch, Soul Reaper, Bone Commander, Plague Necromancer, Blood Necromancer and Wraith Caller.

## Loot-driven economy
- Monster farming grants XP and coins and drops materials, consumables, rare equipment and dungeon keys.
- All equipment and inventory items must originate from monster drops, resource gathering, crafting from gathered materials, or player trade. No quest rewards and no free shop-created items.
- Equipment drops are collected in inventory and equipped from there.
- Merchant NPC buys unwanted monster loot and equipment for coins.
- Blacksmith NPC upgrades equipped gear using monster-dropped Iron Ore and coins.
- Future crafting consumes gathered/looted materials and produces items from explicit recipes.
- In online mode, players can list, buy and sell items through a shared player market. NPCs are facilitators, not an infinite source of free stock.

## World structure
- One continuous world with roads connecting Desa Pemutih, Whispering Forest, Cursed Cemetery, Abyss frontier, Forgotten Kingdom and Demon Realm.
- Ordinary travel is by walking; no teleport portals between normal regions.
- Dangerous regions are naturally gated by geography and monster strength. Level requirements can serve as warnings or dungeon access rules, never quest completion.
- Hidden caves, resource nodes, monster nests, elites and bosses are discovered by exploration, not quest markers.
- Monster habitats have controlled spawn caps and respawn timers. Rare bosses have longer respawn windows.

## NPC roles
- Merchant: buys materials, consumables and unwanted equipment from players.
- Blacksmith: upgrades and later crafts gear from gathered/looted materials.
- Guild Master: handles guild creation, recruitment, contributions, boss hunts and offline simulated wars. Guild growth comes from hunting and contributions, not guild quests.
- Future NPCs may provide storage, repair, crafting, player-market access and transport services. They must not issue quest chains.

## Long-term progression
- Endless farming remains meaningful through gear rarity, equipment upgrades, crafting, Shadow Army development, specialization mastery, guild progression, dungeon tiers, world bosses and contested farming zones.
- Prevent instant infinite reward exploits with controlled spawns, drop rates and server-side validation when online.
- Safe settlements disable PvP. PvP may be enabled only in clearly marked contested wilderness zones.
- Real shared trading, player markets, guild wars and persistent territories require an authoritative online backend. The current prototype is offline and stores data locally with PlayerPrefs.

## Implementation status
The Unity branch has begun removing quest managers from the bootstrap, quest HUD elements, hidden quest landmarks and quest gates. Awakening, region access and dungeon entry are now intended to use level-based progression. The Merchant is a loot buyback trader, equipment is moving to monster drop tables and inventory equip actions, and the Blacksmith upgrades looted gear.

This remains an offline prototype. Unity compilation, Play Mode, Android device testing, online server architecture and final art/audio production are still required.
