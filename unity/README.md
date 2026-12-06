# ShadowLord: Eternal Kingdom — Unity 6

Primary engine: Unity 6 (6000.0.32f1), Android target. This folder is the active Unity migration project.

## Current prototype systems
- Runtime starter scene bootstrap and Shadow Village blockout.
- Third-person Necromancer controller, touch movement and camera drag.
- Basic attack and shadow-extraction mobile buttons.
- Basic monster spawner and enemy chase/attack/health/reward loop.
- Local player level/XP/coins/material inventory save using PlayerPrefs.
- Starter quest chain and map unlock conditions.
- Shadow roster prototype with bounded patrol and permanent removal when a shadow is killed.
- Placeholder generated ambient audio.
- Unity Editor menu: **ShadowLord → Generate Shadow Village Scene** creates the first scene and adds it to Build Settings; it also sets Android app identity and orientation.

## Open the project
1. Install Unity Hub and Unity Editor 6000.0.32f1 with Android Build Support, Android SDK & NDK tools, and OpenJDK.
2. Open this `unity/` folder as a Unity project.
3. Wait for script compilation.
4. Use **ShadowLord → Generate Shadow Village Scene**.
5. Open `Assets/Scenes/ShadowVillage.unity` and press Play.
6. Set Android as the build platform and create an APK after fixing any editor/compiler issues.

## Important limitations — not a finished MMORPG
This is a code foundation and early playable prototype only. It has not yet been compiled or tested in Unity Editor or on an Android device. Scene generation, runtime behavior, UI layout, input, save/load, performance, and Android export still require verification.

The following production features are not complete: real login/registration and account security; server-authoritative persistent multiplayer; complete world/map geometry and portals; finished humanoid/monster models and animation; full combat/skills/boss AI; complete shadow AI and safe auto-farming; equipment and item UI; trading/economy; guilds/party/chat; events; cinematic login/character selection; polished UI; authored soundtrack/SFX; analytics, anti-cheat, QA and release pipeline.

Procedural primitive meshes and generated ambient tones are placeholders, not final art/audio. The legacy `godot/` folder remains only as a migration reference; new game development belongs in Unity.
