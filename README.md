# ShadowLord: Eternal Kingdom

**Unity 6 Android project — Open World Farming & Trading MMORPG prototype**

ShadowLord is designed as a questless open-world MMORPG. There are no main quests, side quests, daily quests, weekly quests, hidden quests, quest boards or mandatory task chains.

## Core gameplay
- Start as an Adventurer in Desa Elarion with an empty inventory and no starting coins.
- Hunt monsters, gather loot, earn XP and coins, level up and move into more dangerous regions.
- Monster farming is the source of materials, consumables, rare equipment and dungeon keys.
- Equip weapons, armor and accessories obtained from monster drops.
- Sell unwanted loot to the village Merchant.
- Upgrade equipped gear at the Blacksmith using monster-dropped materials and coins.
- At level 10, awaken as a Necromancer. At level 20, choose one of six Necromancer specializations.
- Leave Desa Elarion and freely explore every outdoor region in any order. All regions are open from the start; dangerous monsters, not level gates, create the challenge. Travel between regions on foot along connected roads.
- Build a Shadow Army while the living monster ecosystem breeds, hunts, levels and evolves on its own.
- Monster packs coordinate around their strongest nearby leader, launch raids into neighboring habitats and can change a territory's dominant faction after repeated successful hunts.
- Conquered habitats spawn the new dominant faction and gain higher population capacity and danger. These territory changes are currently runtime prototype state, not yet saved between sessions.

## NPC economy
- **Merchant:** buys monster materials, consumables and unwanted equipment from the player.
- **Blacksmith:** upgrades looted equipment using looted Iron Ore and coins.
- **Guild Master:** manages guild creation, companions, contributions, boss hunts and offline simulated guild wars.

The current prototype has NPC loot buyback, local inventory and offline progression. Shared player-to-player trading, player market listings and real guild wars require an authoritative online backend.

## Unity project
- Project path: `unity/`
- Unity version: `6000.0.32f1`
- Target platform: Android
- Branch: `unity-migration`

Open the project in Unity 6, allow scripts to compile, then use the available ShadowLord scene-generation menu to create the prototype scene. Unity Editor compilation, Play Mode, Android device testing and APK builds have not yet been verified in this environment.

## Important prototype limitations
- Character and monster visuals are currently procedural placeholders, not production rigged assets.
- Save data uses local PlayerPrefs and is not secure for online play.
- The game is not yet a real online shared-world MMORPG.
- Audio, launcher icon, final art, networking, anti-cheat, persistence backend and mobile performance testing still need production work.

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
