# ShadowLord: Eternal Kingdom
## Game Design Document — Vision & Production Roadmap

**Genre:** Online fantasy kingdom-management MMORPG with auto-hunting, action encounters, collection, crafting, trading, and cooperative events.  
**First platform:** Android.  
**Engine direction:** Godot 4.4, subject to performance and networking validation.  
**Visual direction:** polished HD pixel-art 2.5D/isometric presentation. Original art, characters, world, names, and lore; do not copy assets or branding from other games.

## 1. Core fantasy
The player is the last Lord of a fallen realm. Rebuild the kingdom, recruit named Hunters, send squads to explore dangerous regions, gather resources, craft equipment, trade with other players, and unite guilds against world threats.

## 2. Core gameplay loop
1. Recruit Hunters and assign roles.
2. Choose a region, target, formation, and loot priorities.
3. Hunters auto-hunt and earn XP, gold, and drops.
4. Gather, refine, craft, enhance, and equip items.
5. Sell or trade eligible items through a server-authoritative market.
6. Upgrade the castle and facilities to unlock more capacity and regions.
7. Complete quests, dungeons, raids, and scheduled events.
8. Progress into harder regions, stronger bosses, and endgame systems.

## 3. Progression
- Lord level target: 1–100, with milestone unlocks and ascension after the cap.
- Hunter levels: 1–100, automatic XP and level-up; class-specific attributes and skills.
- Hunter classes: Warrior, Mage, Archer, Assassin; further classes may be added after balance testing.
- Hunter grades: F, E, D, C, B, A, S, SS. Grades describe recruitment rarity/potential, not an automatic win.
- Hunter growth: promotion, skill specialization, awakening, equipment, and duplicate conversion/awakening with safeguards.
- Castle and facilities: upgradeable, with capacity and feature unlocks.
- Dungeon progression: floors and difficulty tiers; boss mechanics should reward team composition, not only raw stats.

## 4. Recruitment and kingdom population
- Long-term design target: 100+ individually identifiable Hunters in a developed kingdom.
- Recruitment sources: Tavern, Royal Recruitment, story rewards, events, and rare summoning.
- Each Hunter has a name, portrait, class, grade, level, traits, equipment, and assignment.
- Roles: combat squads, guards, miners, woodcutters, herbalists, crafters, and alchemists.
- Start with a small roster and expand capacity through castle upgrades.
- Do not simulate every Hunter at full detail at all times; use scalable background simulation and show active squads in the world.

## 5. Auto-hunting and offline progress
- Auto-hunting is the default loop. Players set region, target priority, formation, skills, potion rules, and loot filters.
- Hunters automatically fight, gain XP, collect drops, and continue while supplies and squad conditions allow.
- Offline rewards must be capped and calculated by trusted server logic once online.
- Manual boss/raid encounters may offer optional active control for players who want more involvement.
- Avoid unlimited offline rewards that make active play irrelevant.

## 6. Items, gathering, crafting, and economy
Item families:
- Materials: ores, wood, fibers, monster parts, herbs, crystals.
- Consumables: health/mana potions, food, temporary buffs.
- Equipment: weapons, armor, accessories, gems, runes.
- Special drops: boss cores, relics, recipes, cosmetics, mounts, pets.

Rarity: Common, Uncommon, Rare, Epic, Legendary, Mythic. Rarity must be visually clear and balanced by useful drop sources.

Professions: Mining, Woodcutting, Herbalism, Blacksmithing, Alchemy, Cooking, and Enchanting.

Crafting loop: gather -> refine -> craft -> enhance -> equip or trade. Failed enhancement must not destroy premium/rare equipment by default; use transparent risk rules and protection materials.

Trading:
- Player market, direct trade, auction listings, guild storage.
- Server validates ownership, currency, item eligibility, and transaction completion atomically.
- Two-step confirmation for direct trades; show both sides' final offer before acceptance.
- Market tax and listing limits can control inflation.
- Bind selected story/event rewards where necessary; ordinary farming drops can be tradeable.
- Never trust client-submitted prices, inventory, XP, or currency.

## 7. Events and live operations
- Daily: login track, hunting contracts, daily dungeon, rotating bounty.
- Weekly: world boss, guild challenge, gathering/crafting festival, hunter tournament.
- Seasonal: original story chapters, themed maps, cosmetics, bosses, and community goals.
- Multiplayer: cooperative raids, guild-versus-guild objectives, leaderboard seasons, trade festivals.
- Every event needs a visible schedule/countdown, rules, contribution tracking, rewards preview, leaderboard rules, and reward history.
- Keep rewards fair for free players; paid cosmetics must not be required for competitive progression.
- Avoid pay-to-win mechanics and manipulative limited-time pressure.

## 8. World and narrative
Original chapter arc:
1. The Fallen Crown — rebuild the first settlement.
2. Cursed Wilds — discover the source of corruption.
3. Deepforge Mines — recover ancient crafting knowledge.
4. The Lost Kingdom — uncover the old royal lineage.
5. Eternal Eclipse — confront the first great Shadow Sovereign.
Further chapters should be added as complete, playable updates.

## 9. Visual and audio direction
- HD pixel-art 2.5D/isometric world with readable silhouettes and detailed environments.
- Distinct idle, walk, attack, hit, skill, victory, and defeat animations.
- Strong but restrained spell effects, boss telegraphs, hit feedback, and loot pickup effects.
- Day/night and weather variation where performance allows.
- Unique visual language for rarity, class, region, and event.
- Mobile-first UI: readable inventory, map, market, squad management, quests, and event panels.
- Original soundtrack and sound effects; accessibility options for effects volume and reduced screen shake.
- Target stable performance on mid-range Android devices; quality settings and scalable effects.

## 10. Online architecture and fairness
- Online features require an authoritative backend; local/LAN ENet prototype is not a production global MMO service.
- Server owns accounts, progression, XP, inventory, currency, drops, market, event timers, and combat outcomes.
- Use secure authentication, validated requests, rate limits, audit logs, backups, and anti-duplication protections.
- Start with a small regional test server and limited concurrent-player target; load-test before expanding.
- Do not claim global MMO readiness until persistence, security, matchmaking, reconnects, moderation, and load testing pass.

## 11. Production roadmap
### Milestone A — Playable vertical slice
- Polished title/menu and one small kingdom scene.
- One controllable/auto-hunting squad.
- 4 Hunter classes, basic monster AI, XP, auto-leveling.
- Basic drops, inventory, equipment, and one dungeon.
- Android build and device testing.

### Milestone B — Kingdom progression
- Recruitment, Hunter roster, 100+ roster data model.
- Castle/facility upgrades and worker assignments.
- Gathering, crafting, equipment enhancement, quests.
- Save/load and offline reward prototype.

### Milestone C — Online foundation
- Account identity and persistent server-side character data.
- Server-authoritative inventory, XP, currency, and combat validation.
- Small-scale co-op boss and guild prototype.
- Reconnect handling, anti-duplication, and load testing.

### Milestone D — Economy and live events
- Player market, direct trade, auction house.
- Daily/weekly/seasonal events and leaderboards.
- Moderation, reporting, customer support, analytics, localization.

### Milestone E — Global launch readiness
- Closed alpha, regional beta, device/performance matrix.
- Security review, privacy policy, terms, age rating, store compliance.
- Localization, accessibility, crash monitoring, backup/restore drills.
- Public launch only after reliability and fairness criteria are met.

## 12. Definition of done
A feature is not complete because it appears in a menu. It must work end-to-end, save correctly, survive reconnect/restart where relevant, pass tests, and be verified in an Android build. CI green is necessary but does not prove runtime correctness on a phone.

## 13. First implementation priority
Build Milestone A as a polished, stable, playable vertical slice before attempting 100+ fully simulated Hunters or a global MMO backend. Keep systems modular so later recruitment, economy, events, and online services can be added without rewriting the foundation.
