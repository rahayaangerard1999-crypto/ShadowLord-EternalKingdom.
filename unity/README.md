# ShadowLord: Eternal Kingdom — Unity 6

Primary engine: Unity 6 (6000.0.32f1), Android landscape target. This folder is the active Unity migration project.

## Implemented development prototype systems
- Unity Editor menu **ShadowLord → Generate Shadow Village Scene** creates the starter scene and adds it to Build Settings.
- Title screen with an offline guest Necromancer entry point (not account login).
- Shadow Village blockout and five additional region blockouts: Whispering Forest, Cursed Cemetery, Abyss Dungeon, Forgotten Kingdom, and Demon Realm.
- Level/quest-gated region travel through portal triggers.
- Third-person Necromancer controller, touch movement, camera drag, and mobile action buttons.
- Basic attack, Soul Bolt, Dark Nova, healing consumable, and shadow auto-hunt toggle.
- Monster chase/attack/health/reward loop, regional spawns, and boss prototypes. Slimes now pulse and bob, wolves animate their legs/tails, skeletons sway their arms, and bosses hover subtly; these are lightweight procedural idle motions on placeholder meshes, not final rigged animations.
- EXP, level progression, HP/MP, coins, material inventory, death penalty and town respawn.
- Local quest chain, quest progress and map unlock requirements.
- Shadow extraction that clones the defeated monster's visible form, purple tint, bounded auto-hunting with a home-territory leash, configurable patrol radius (8–40m), recall-all command, and permanent removal when killed. Mobile Shadow Army panel shows recruited count, each shadow's level/HP, patrol radius, and auto-farm state, with Recall All and farm toggle controls. Formation commands now include Follow (stay with the player), Guard (defend a 10m home radius), and Hunt (patrol the configured territory and engage nearby monsters). Shadows gain XP when they deal the last recorded damage to a monster, level up with increasing XP requirements, gain HP, and evolve visually/nomenclature at levels 5 and 15. The roster displays XP progress. Monster-derived Shadow types have distinct combat skills: Wolf Pounce deals a heavy single-target strike, Skeleton Bone Cleave damages nearby enemies, and Slime Venom applies damage over time. Skills trigger on a five-second combat cooldown and appear in the roster.
- Local save data through PlayerPrefs.
- Generated ambient placeholder audio.

## Open the project
1. Install Unity Hub and Unity Editor 6000.0.32f1 with Android Build Support, Android SDK & NDK tools, and OpenJDK.
2. Open this `unity/` folder as a Unity project.
3. Wait for script compilation.
4. Use **ShadowLord → Generate Shadow Village Scene**.
5. Open `Assets/Scenes/ShadowVillage.unity` and press Play.
6. Select Android as the build platform and create an APK after resolving any editor/compiler issues.

## Important status
This is an expanding gameplay prototype, **not a finished MMORPG and not yet a verified APK**. No Unity Editor compile, Play Mode test, Android device test, performance test, or release build has been run in this environment. The source-level checks performed so far only verify file presence and balanced braces/parentheses; they do not prove Unity compilation.

Still required for a complete release: real account registration/login; secure server-authoritative multiplayer and persistent shared world; finished character/monster/NPC models and animation; polished environments and VFX; full combat balance and boss patterns; complete shadow command/formation and farming rules; equipment, inventory UI and crafting; player-to-player trading and economy; guilds, parties, chat and events; character selection; authored soundtrack and sound effects; anti-cheat, QA, device optimization, production backend deployment, and signed Android release.

Procedural primitives, placeholder enemy shapes and generated ambient tones are temporary scaffolding, not final art/audio. The legacy `godot/` directory remains only as a migration reference; active client development belongs in Unity.
