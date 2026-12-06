# ShadowLord: Eternal Kingdom

**Primary engine: Unity 6 (6000.0.32f1), Android.** The active migration project is in [`unity/`](unity/README.md). The former Godot project is retained temporarily as a reference only and is no longer the target for new game features or Android releases.

The Unity migration begins with Shadow Village, a third-person Necromancer prototype, mobile touch movement, and the permanent-death Shadow Army foundation. This is an early migration slice, not a completed MMORPG or a verified Android APK.

## Shadow rarity and power

Each successful Shadow extraction rolls a rarity: Common 60%, Rare 25%, Epic 10%, Legendary 4%, or Mythic 1%. Rarity is permanent for that recruited Shadow. Power multipliers affect maximum starting HP and attack damage: Common 1.00x, Rare 1.15x, Epic 1.35x, Legendary 1.65x, Mythic 2.00x. Higher rarity also gives a modest visual size increase. These values are prototype balance settings and have not yet been play-tested in Unity.

## Shadow evolution

Shadows evolve automatically at level 5 (Awakened) and level 15 (Abyssal). Evolution stage is retained in the Shadow data, adds visual scale and a 10% basic-damage bonus from Awakened onward, and upgrades the signature skill at Abyssal: Wolf Pounce deals triple damage, Skeleton Bone Cleave reaches 4.5m with stronger splash damage, and Slime Venom lasts five poison ticks instead of three. The roster displays evolution stage and upgraded skill name. These are prototype mechanics pending Unity play-testing.


## Boss encounters and boss Shadow recruitment

Whispering Forest through Demon Realm each have a zone boss (Wolf Boss, Skeleton Guardian, Abyss Demon, Kingdom Guardian, and Demon King). Bosses are stronger than regular monsters and are intended as major progression encounters. A boss cannot be extracted while above 25% of its maximum HP; weaken it first, then use EXTRACT while close. A recruited boss Shadow receives Legendary rarity (80%) or Mythic rarity (20%), a further 1.5x rarity power factor, and double starting HP. Boss Shadows use **Cataclysm**, an area attack hitting enemies within 5.5m every 8 seconds; Abyssal evolution increases its damage. Boss recruitment still respects the 12-Shadow roster limit and boss Shadows can die permanently like other Shadows. These values are prototype balance settings pending Unity play-testing.


## Hidden Dungeon and controlled leveling

A secret dungeon entrance is placed off the main path in Abyss Dungeon and is invisible until the player discovers its trigger area. Entry requires player level 30 and completion of the `abyss_seal` quest. The dungeon has three level-based difficulties: Normal (level 30–39), Hard (level 40–49), and Nightmare (level 50+). Each run has three finite waves; higher tiers raise monster levels, health, and wave counts, ending with a Demon King and additional abyss demons. Dungeon spawns are controlled manually rather than continuously respawning. After clearing all waves, players can leave through the exit portal. A 30-minute local cooldown is saved with PlayerPrefs to discourage repeated unlimited farming. This is an offline prototype cooldown and can be bypassed by modifying local save data; a real online game will need server-authoritative cooldowns and reward validation. Hard entry consumes 1 Abyss Sigil and Nightmare consumes 3. Demon King has a 35% chance to drop one sigil; Nightmare has a 20% chance to replace its final boss with the empowered Abyssal Sovereign, which guarantees 2 sigils. Sigils are stored in the local player save. The mobile HUD includes a BAG button showing Abyss Sigils, healing herbs, slime gel, wolf fangs, and iron ore; healing herbs can be used from the inventory to restore 45 HP. Inventory UI and dungeon behavior still require Unity Editor/device testing. The equipment panel offers Shadow Staff (100 coins), Bone Armor (120), and Soul Ring (150), plus level-40 Abyss Staff (500), Abyss Armor (550), and Abyss Amulet (600). Weapon bonuses increase Necromancer attack and spell damage; armor reduces incoming monster damage; accessories raise effective HP and MP. Equipped gear is saved locally. The Necromancer skill tree grants 1 skill point per character level-up, with three branches (Dark Magic, Soul Magic, Shadow Summoning), each capped at rank 5. Dark Magic increases player damage, Soul Magic expands maximum MP and reduces spell costs, and Shadow Summoning increases recruited Shadow power and roster capacity. Skill ranks and points are saved locally. Main quest progress is saved between sessions. Completing the Forest Boss quest unlocks Soul Magic and grants bonus skill points/materials; defeating the Skeleton Guardian unlocks Shadow Summoning. Later Abyss and Kingdom boss quests grant Abyss Sigils and additional skill points. Shadow Village now has a Merchant NPC for Healing Herbs, Iron Ore and starter gear, plus a Blacksmith NPC. The Blacksmith upgrades equipped weapons and armor up to +5 using Iron Ore and coins; upgrades increase weapon damage or armor mitigation and are saved in the player profile.


The world also contains three hidden quest shrines: Echoes Beneath the Roots (level 8, hunt 5 wolves), The Forgotten Oath (level 22, defeat 6 skeletons), and Whispers from Below (level 35, defeat 3 Abyss Demons). These quests are discovered by exploring secret sites, track kill progress on the HUD, award XP/coins/materials, and save discovery, progress and completion locally. Hidden quests remain separate from the main quest chain.


## Guild System (offline prototype)

- A Guild Hall and Guild Master NPC are generated in Shadow Village.
- Players can create one local guild (3-20 character name), donate coins for Guild EXP, and level the guild.
- Guild Patrol quest: defeat 10 monsters for 300 Guild EXP, 300 coins, and 5 Iron Ore (one-time per local save).
- Guild Warden challenge unlocks at Guild Level 2. Defeating the Guild Guardian awards 1,200 player XP, 800 coins, 1 Abyss Sigil, and 500 Guild EXP.
- Guild name, level, EXP, contribution, quest progress, and boss wins are saved locally with PlayerPrefs.
- This is a solo/offline guild simulation: membership, chat, invitations, guild wars, and shared online boss instances require a server-authoritative multiplayer backend and are not implemented yet.


## Guild roster, ranks, wars and territory (offline simulation)

- Guild roster recruits up to 3 + guild level NPC companions (maximum 10) for 100 coins each. Members have names, roles, levels, and ranks.
- Guild donations increase contribution; the first recruited member advances from Member to Veteran and Officer at contribution milestones.
- Guild War is an offline AI-rival simulation, unlocked at Guild Level 2 with at least two recruited members. Outcomes are power-based with a randomized rival power; defeat is possible.
- Victory claims Ashen Frontier, awards 750 Guild EXP, 600 coins, and 8 Iron Ore, and increments war wins and medals. Defeats are recorded.
- The Ashen Frontier outpost banner changes appearance when the local guild owns the territory.
- This is not online PvP: there are no real player guilds, invites, shared roster, territory persistence across accounts, or live siege battles. Those require an authoritative multiplayer backend.


## New primary direction: Desa Pemutih Open World Survival MMORPG

The current design target is now an open-world survival MMORPG. New characters begin as unclassed Adventurers in **Desa Pemutih**, farm and survive until they earn a class awakening (target level 10 plus a hunter trial), then continue farming to improve gear and survive dangerous monsters and hostile players. Initial class choices: Warrior, Mage, Archer, Assassin, and Necromancer. Necromancer-only Shadow Army features unlock only after choosing that class.

The world is intended to be one continuous traversable land: normal region travel should use roads and wilderness, not portal teleports. Villages are safe zones; PvP is reserved for clearly marked wilderness/contested areas. Real player combat, shared guild wars, and persistent shared territories require an authoritative online backend. Until then, hostile player encounters can only be simulated by AI.

Detailed design and implementation order: [docs/OPEN_WORLD_SURVIVAL_DESIGN.md](docs/OPEN_WORLD_SURVIVAL_DESIGN.md). This is the new target design, not a claim that the current prototype already implements it.


## Single class direction: Necromancer specializations

ShadowLord now targets one playable class only: **Necromancer**. Characters begin unclassed in Desa Pemutih, awaken as Necromancers through progression, then specialize into one of six paths: Shadow Monarch (Shadow army commander), Soul Reaper (direct dark-magic burst), Bone Commander (durable skeleton frontline), Plague Necromancer (poison and curses), Blood Necromancer (life-drain and sustain), or Wraith Caller (spectral summons and control). All paths retain the core ability to extract eligible defeated monsters into Shadows, but their skills, passives, army behavior, and combat roles differ. Suggested unlock: Necromancer awakening at level 10; specialization trial at level 20. These are design targets; the current prototype does not yet implement all six specializations. See [the full design](docs/OPEN_WORLD_SURVIVAL_DESIGN.md).
