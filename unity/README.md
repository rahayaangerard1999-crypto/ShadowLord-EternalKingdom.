# ShadowLord: Eternal Kingdom — Unity migration

This folder is the new primary game project. Engine target: **Unity 6 (6000.0.32f1), Android**.

## Open
1. Install Unity Hub and Unity Editor 6000.0.32f1 with Android Build Support, Android SDK & NDK tools, and OpenJDK.
2. Open this `unity/` folder as a Unity project.
3. In Unity, create a scene named `ShadowVillage`, create an empty GameObject named `ShadowLordBootstrap`, attach `Assets/Scripts/ShadowLordBootstrap.cs`, and save it as `Assets/Scenes/ShadowVillage.unity`.
4. Add that scene first in Build Settings, set Android as the build platform, then build an APK.

## Current migration slice
- Unity runtime bootstrap for Shadow Village environment and third-person camera.
- Procedural humanoid Necromancer placeholder with capsule/sphere anatomy (not final art assets).
- Mobile touch movement and camera drag.
- Shadow Army data prototype; extracted shadows are lost permanently when killed.
- HUD layout placeholder.

## Important
This is a migration foundation, not a finished MMORPG. Final production requires authored character/monster models, animations, UI art, audio, persistence, authoritative multiplayer services, Android device profiling, and QA. The legacy `godot/` directory is retained temporarily as a reference only; Unity is the new primary engine.
