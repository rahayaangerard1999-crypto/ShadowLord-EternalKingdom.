# ShadowLord: Eternal Kingdom

A 3D online fantasy RPG prototype built with Godot 4.

## Current prototype
- Third-person 3D player controller.
- Keyboard and on-screen touch movement controls.
- Simple fantasy test arena.
- ENet host/join multiplayer foundation.
- Dedicated-server command-line mode.

## Requirements
- Godot 4.4.1 (standard build).
- Android export templates for Android APK export.
- Android SDK command-line tools and JDK 17.

## Open the project
Open this folder in Godot: `godot/`.

## Run locally
Press Play in the Godot editor. Choose **Host Game (LAN)** on one device, then enter the host's LAN IP on another device and choose **Join Server**. Both devices must be on a network that allows UDP traffic on port 7777.

For a dedicated server, run the project with the user argument `--server` on a machine reachable by clients. Configure the firewall/router to allow UDP port 7777.

## Android
Use Project > Export > Android and export the preset named **Android**. The APK targets arm64 Android devices and requests Internet permission.

## Important multiplayer note
This is an early networking foundation, not a production MMO backend. ENet host/join currently uses direct IP connectivity. Public online play requires a reachable server, a stable hosting provider, server monitoring, account/authentication, persistence, anti-cheat, and security hardening. Never expose a development server with sensitive credentials.

## Next milestones
1. Add character selection, animations, and a real environment.
2. Add server-authoritative combat, monsters, and loot.
3. Add account/login and persistent player data.
4. Deploy a dedicated server and test real internet multiplayer.


Build pipeline is maintained in `.github/workflows/godot-android.yml` and runs on changes to this project.
