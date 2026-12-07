# Shadow Lord: Eternal Kingdom — Indonesia-First Development Roadmap

## Product target
A polished Android-first, 2D isometric dark-fantasy action RPG, initially released for Indonesian players. The first release is an offline single-player game. Online trading, shared guild wars, PvP and persistent multiplayer are explicitly out of scope until the offline game is proven fun, stable and financially viable.

## Non-negotiable design
- No quests of any kind: no main, side, daily, weekly, hidden, guild or board quests.
- One playable class: Necromancer. Awakening at level 10; specialization choice at level 20.
- Progression comes from exploration, hunting, gathering, drops, equipment, upgrades and discovering dungeons.
- Mobile-first controls, readable HUD, responsive combat, clear feedback and stable frame rate.
- Consistent 2D isometric dark-fantasy art direction. Do not ship placeholder geometric player/enemy art as final art.
- Indonesian language for the first release. Prepare text for later English localization.

## Budget policy
- Use Godot 4 and free/open-source tools.
- Use original AI-assisted art and assets with documented commercial-use rights; inspect licenses before using third-party assets.
- Avoid paid plugins, contractors, servers and advertising until the vertical slice has passed player testing.
- Do not inflate APK size to hit a target. Optimize assets and ship only content that improves the game.
- Keep source assets, editable project files and license notes in the repository.

## Milestones and acceptance gates

### M0 — Stabilize the foundation
- Keep one Godot project as the source of truth.
- Validate project import and main-scene startup in CI.
- Add a repeatable Android debug export configuration when the required SDK/templates are available.
- Track defects and do not describe CI headless startup as proof of visual quality or device compatibility.

**Gate:** clean Godot import, no parser errors, main scene starts, known limitations documented.

### M1 — Visual vertical slice (highest priority)
- Establish a visual bible: palette, camera angle, sprite scale, outline/detail level, lighting and VFX language.
- Integrate the selected player character art as a real in-game sprite; create idle, walk, attack, hit and death animations.
- Replace the slime placeholder with at least one fully illustrated enemy and add one elite enemy.
- Add one summon with idle/follow/attack/death states.
- Add authored attack trails, hit sparks, rune summon circle, death dissolve and skill burst effects.
- Build one polished test arena with ground variation, props, trees, shadows and lighting.

**Gate:** a 2–3 minute gameplay capture looks coherent; no player or enemy placeholder polygons remain in the slice; all sprites have consistent scale and readable silhouettes.

### M2 — Playable offline MVP
- Responsive touch joystick and separate attack/skill/interact controls.
- Combat targeting, enemy telegraphs, damage feedback, death and respawn.
- Inventory, item pickup, equipment slots, stats and save/load.
- Merchant buyback and blacksmith upgrade loop.
- Necromancer awakening at level 10 and specialization choice at level 20.
- One starter region: Desa Pemutih and a complete nearby hunting area.
- Music, UI sounds, combat sounds, settings and launcher icon.

**Gate:** a new player can install, understand controls, hunt, loot, equip, save and resume without a quest system or progression-breaking bug.

### M3 — Content expansion
- Add Whispering Forest, Cursed Cemetery and then later regions in tested content packs.
- Add monster families, bosses, dungeon keys, drop tables, crafting/upgrades and summon progression.
- Tune XP, gold, drop rates and difficulty from actual playtests.

**Gate:** content is stable and progression/economy has no obvious exploit or dead end.

### M4 — Indonesia launch readiness
- Test on low-, mid- and high-range Android devices; profile memory, loading, heat, battery and frame pacing.
- Fix crashes, save corruption, touch/UI issues and performance regressions.
- Prepare Indonesian store listing, screenshots, trailer, privacy policy, support contact and age/content ratings.
- Export a signed Android App Bundle (AAB) for Google Play; keep signing credentials private and backed up.
- Run a small closed test before public release and use feedback to decide launch readiness.

**Gate:** release candidate passes device tests, save/restore checks and store compliance review.

### M5 — Revenue after retention is proven
- Start with fair optional cosmetics and/or a modest one-time supporter purchase.
- Consider rewarded ads only where fully optional and never during combat or as a progression requirement.
- Do not sell power in a way that makes farming or progression feel pay-to-win.
- Measure crashes, retention, session length and purchase conversion before expanding monetization.

## Current repository status (honest snapshot)
- Godot 4 project and main scene exist.
- Current gameplay script is a small prototype with procedural placeholder drawings, basic movement/combat, slime enemies, XP/coins, material drops, local save data and touch input.
- The current scene is not a finished RPG. Final character art, real sprite animations, summon gameplay, full inventory/equipment, regions/dungeons, audio, Android export and device QA are not complete.
- Existing CI checks headless editor import and main-scene startup only. They do not verify visual quality, gameplay balance, Android export or real-device performance.

## Immediate next tasks
1. Freeze new feature expansion until the visual vertical slice is accepted.
2. Integrate the user-selected character artwork as an actual sprite asset (not just a reference image).
3. Replace placeholder player and enemy rendering with imported sprite assets and animation resources.
4. Build and review the first complete combat scene before expanding the world.
