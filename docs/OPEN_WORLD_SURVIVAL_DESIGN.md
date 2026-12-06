# ShadowLord: Eternal Kingdom — Open World Farming & Trading MMORPG

## Core direction
ShadowLord is a questless open-world sandbox MMORPG. There are no main quests, side quests, daily quests, weekly quests, hidden quests, quest boards or mandatory task chains. Players choose their own activities.

The core loop is exploration, hunting, gathering, looting, leveling, equipping, upgrading and trading. Players build their own progression through time spent farming and choosing where to explore.

## Starting experience
- Start as an Adventurer in Desa Elarion.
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
- One continuous open world with roads and overlapping terrain connecting Desa Elarion, Whispering Forest, Cursed Cemetery, Abyss Frontier, Forgotten Kingdom and Demon Wastes.
- Ordinary travel is by walking; no teleport portals between normal regions.
- Every outdoor region is accessible from the beginning; there are no character-level locks on ordinary world regions. Danger is controlled by monster strength, elite encounters and boss power, so entering a high-level region early is possible but risky.
- Hidden caves, resource nodes, monster nests, elites and bosses are discovered by exploration, not quest markers.
- Monster habitats have controlled spawn caps and respawn timers. Rare bosses have longer respawn windows.

## Open-world freedom\n- Desa Elarion is the only starting safe settlement. Once players leave its boundary, they can explore any outdoor region in any order.\n- Ordinary regions do not require levels, quests, keys or portal activation.\n- Players travel continuously on foot along roads and terrain; no ordinary zone-to-zone teleportation.\n- High-level areas remain dangerous through enemy strength, not invisible access restrictions.\n\n## Living monster ecosystem
- Monsters of the same species can naturally breed when they meet, subject to habitat population caps and breeding cooldowns.
- Offspring inherit part of their parents' level and strength.
- Monsters gain hunting XP and level up when they kill other monsters. Their health, damage, movement speed, size and rewards scale with level.
- Strong individuals can evolve into Alpha leaders and, at higher levels, Territory Guardians.
- Nearby same-species monsters coordinate around the strongest pack leader and share hostile targets when possible.
- Habitat spawners periodically send small raid groups toward nearby habitats. Raiders must kill local defenders to build territory pressure.
- After repeated successful raids, a habitat can be conquered by the attacking faction. Its territory marker changes color and future normal spawns adopt the new dominant faction; the habitat also gains population capacity and danger.
- Breeding, leveling, raids and territorial control are currently simulated in the active Unity session. Persistent world-state saving and authoritative online simulation remain future work.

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

### Persistent habitat ecology
- Each habitat tracks its own monster population and a 0–100 ecology health value.
- Low populations degrade habitat health and slow natural respawns; healthy populations recover habitat health.
- Habitats can become depleted and, if their local population reaches zero after prolonged decline, enter temporary extinction.
- Extinct habitats pause normal spawning, then recover through slime recolonization after a recovery period.
- Habitat health, faction control, level, population cap, and extinction state persist locally with PlayerPrefs. This is local-device persistence, not shared server-authoritative world state.

### Monster survival and evolving intelligence
- Monsters consume hunger over time and autonomously seek other species as prey when hungry.
- Successful hunts restore health and hunger; monsters gain hunting XP and levels from kills.
- Intelligence scales with level: higher-level monsters scan farther, prioritize wounded prey, coordinate target choices through pack leaders, and retreat from stronger threats when badly injured.
- Different monster species have different hunger rates. Starvation gradually damages health and can kill a monster without awarding player loot.
