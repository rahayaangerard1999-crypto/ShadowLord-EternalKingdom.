# Unity → Godot Migration

Target engine: Godot 4.4.1 (Android, GL Compatibility).
Working branch: `godot-migration`.
Source of truth for the old implementation: `unity-migration` branch, under `unity/`.
The original Unity branch is intentionally preserved; no Unity source is deleted.

## Migration rules
- Port behavior, not Unity C# files verbatim. Unity MonoBehaviour/Prefab/ScriptableObject APIs must be redesigned as Godot GDScript/Nodes/Resources/Scenes.
- Reuse game rules, names, progression, balancing, and visual/audio assets where compatible.
- Keep Android touch controls and low-end-device performance as first-class requirements.
- No quest-driven progression, dungeon dependency, or forced portals: open-world farming, hunting, looting, trading, and exploration are the core loop.
- Keep the existing Godot multiplayer foundation, but do not label it a production MMO until authoritative persistence and security are implemented.

## Unity source inventory and Godot destination

| Unity source | Godot destination | Status |
|---|---|---|
| ShadowLordBootstrap.cs, UnityProjectSetup.cs | scenes/world + scripts/world_builder.gd | Rebuild scene/world with Godot nodes |
| ShadowLordPlayerController.cs | scripts/player.gd | Existing controller; convert identity to Necromancer |
| ShadowLordCombat.cs | scripts/necromancer_combat.gd | First Godot port scaffold |
| ShadowLordMonster.cs | scripts/monster_ecology.gd + scenes/monster.tscn | To port: combat, hunger, hunting, breeding, raids |
| ShadowLordMonsterSpawner.cs | scripts/monster_spawner.gd | To port |
| ShadowArmyManager.cs | scripts/shadow_army.gd | To port: extraction, Follow/Guard/Hunt, permanent death, XP/evolution |
| ShadowLordGameManager.cs | scripts/player_progression.gd | To port: save, XP, level, HP/MP, currency, awakening |
| ShadowLordClassProgression.cs | scripts/necromancer_progression.gd | To port: level 10 awakening, level 20 specialization |
| ShadowLordHUD.cs, ShadowLordMainMenu.cs, ShadowLordMobileActions.cs | UI scenes + scripts/ui/ | To port and optimize for touch |
| ShadowLordInventoryPanel.cs, ShadowLordSkillTreePanel.cs | UI inventory/skill scenes | To port |
| ShadowLordGuildManager.cs, ShadowLordGuildNPC.cs, ShadowLordGuildTerritory.cs, ShadowLordGuildUI.cs | scripts/guild_*.gd + UI scenes | To port |
| ShadowLordInvasionManager.cs | scripts/kingdom_invasion.gd | To port |
| ShadowLordGatherableNode.cs | scripts/gatherable_node.gd | To port |
| ShadowLordTownNPC.cs, ShadowLordTownServiceUI.cs | town NPC/service scenes | To port |
| ShadowLordWorldBuilder.cs, ShadowLordWorldManager.cs, ShadowLordWorldClock.cs | scripts/world_builder.gd, world_regions.gd, world_clock.gd | To port; preserve open-world travel |
| ShadowLordAudio.cs | scripts/audio_manager.gd | Existing Godot audio manager; compare and complete |
| ShadowLordCharacterAnimator.cs, ShadowLordMonsterAnimator.cs | AnimationTree/AnimationPlayer scenes | Rebuild in Godot |

## Required gameplay behavior to preserve
- Single playable class: Necromancer; awakening at level 10 and specialization at level 20.
- Shadow Monarch and Plague Necromancer are the first specialization implementations.
- Defeated eligible monsters can be raised as shadows, retaining species identity and abilities.
- Shadow commands: Follow, Guard, Hunt; patrol radius and auto-farm; shadow death is permanent.
- Monsters need food, hunt prey, reproduce, gain strength/XP, evolve, form groups/factions, and raid other territories.
- Item economy comes from gathering, hunting, loot, crafting, and player trade; no quest rewards or infinite-stock vendors.
- Desa Elarion is a safe starting settlement; wilderness/contested regions govern PvP.
- Mobile-ready HUD, loading screen, music, SFX, and launcher icon.

## Migration order
1. Player identity, input, camera, combat, progression, save.
2. Monster scenes, AI/ecology, spawning, loot.
3. Shadow raising, army AI, permanent death, evolution.
4. Open-world regions, gathering, NPC services, economy.
5. Guilds, territory, invasions, events, multiplayer authority.
6. Android performance, audio, loading/UI, device testing.

The current Godot APK build is a previous prototype build, not proof that every Unity feature has been migrated.
