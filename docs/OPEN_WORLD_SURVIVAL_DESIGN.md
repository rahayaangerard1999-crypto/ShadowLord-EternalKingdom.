# ShadowLord: Eternal Kingdom — Open World Farming & Trading MMORPG

## Core direction
ShadowLord is a questless open-world sandbox MMORPG. There are no main quests, side quests, daily quests, weekly quests, hidden quests, quest boards, or mandatory task chains. The player chooses what to do at all times.

The core loop is:
1. Explore the connected world.
2. Hunt monsters and gather resources.
3. Loot XP, coins, materials, consumables, rare equipment and crafting components.
4. Level up through farming.
5. Equip and upgrade gear using materials earned in the world.
6. Sell unwanted loot to NPC merchants or trade with other players when online trading is implemented.
7. Travel to harder regions for better loot and repeat.

## Starting experience
- Start as an Adventurer in Desa Pemutih.
- No quest tutorial or quest objectives.
- Learn movement and basic combat naturally by exploring the safe village and nearby hunting grounds.
- Necromancer awakening is available at character level 10. It is a level milestone, not a quest reward.
- At level 20, choose one Necromancer specialization. No specialization trial or quest is required.
- Only one playable class: Necromancer, with Shadow Monarch, Soul Reaper, Bone Commander, Plague Necromancer, Blood Necromancer and Wraith Caller specializations.

## Loot and progression economy
- Monster kills are the primary source of XP, coins, monster materials, healing herbs, rare keys and equipment.
- Equipment is not bought from a vendor in the intended economy. It drops from monsters and bosses, then is equipped from inventory.
- The village Merchant buys player loot: slime gel, wolf fangs, ores, herbs, dungeon sigils and unwanted equipment.
- The Blacksmith upgrades equipped weapons and armor using monster-dropped ore plus coins.
- Do not grant items, XP or coins for completing quests, because quests do not exist.
- Do not add starter consumables or equipment from quest rewards. The starting character begins with an empty loot bag; basic resources are earned by farming.
- Rare equipment has a low drop chance; bosses and high-level monsters have better loot tables.
- Future crafting should consume only gathered or monster-dropped materials and produce gear with clear recipes.

## World structure
- One continuous world with roads connecting Desa Pemutih, Whispering Forest, Cursed Cemetery, Abyss frontier, Forgotten Kingdom and Demon Realm.
- Ordinary region travel is by walking, not teleport portals.
- Access to dangerous regions is based on character level and world geography, not quest completion.
- Hidden caves, monster nests, resource nodes, elite monsters and bosses are discovered by exploration, not quest markers.
- Monster habitats use controlled spawn caps and respawn timers. Rare bosses have longer respawn windows.
- Hidden dungeons are entered by reaching their level requirement and supplying any required loot key; no quest prerequisite.

## NPC roles
- Merchant: buys player loot and unwanted equipment for coins.
- Blacksmith: upgrades equipped gear using loot materials.
- Guild Master: creates guilds, recruits NPC companions in the offline prototype, handles donations and simulated guild wars. Guild progress comes from hunting and contributions, not guild quests.
- Future NPCs may provide storage, item repair, crafting, trading access, transport services and market listings. They must not issue quest chains.

## Long-term play
- Endless farming should have meaningful progression through gear rarity, equipment upgrades, crafting, Shadow Army development, specialization mastery, guild progression, dungeon tiers, world bosses and contested farming zones.
- Avoid instant infinite reward exploits with controlled spawns, drop rates and server-side validation once multiplayer is online.
- Safe settlements disable PvP. PvP may be enabled only in clearly marked contested wilderness zones.
- Real shared trading, player markets, guild wars and persistent territories require an authoritative online backend. The current Unity prototype is offline and stores data locally with PlayerPrefs.

## Implementation status
The current branch has started removing quest managers from the bootstrap, quest HUD elements, hidden quest landmarks and quest gates. Awakening, regional access and dungeon entry are being changed to level-based progression. The Merchant is being changed into a loot buyback trader, and equipment is being moved to monster drop tables and inventory equip actions.

This remains an offline prototype. Unity compilation, Play Mode, Android device testing, online server architecture and final art/audio production are still required.
