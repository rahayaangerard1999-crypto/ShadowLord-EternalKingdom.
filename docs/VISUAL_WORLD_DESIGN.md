# ShadowLord: Eternal Kingdom — Visual & World Design Plan
Version: 1.0
Target: Godot 4.4.1, Android first, scalable 3D action/idle MMORPG-style RPG

## 1. Visual direction
Stylized fantasy 3D with readable silhouettes, detailed armor and cloth layers, visible faces/helmets, distinct weapons, warm lighting, soft shadows and atmospheric scenery. No primitive capsules or boxes as final player, hunter, NPC or monster visuals; primitives are allowed only for invisible collision/debug helpers.

Mobile readability: hero height about 1.8–2.1 units; face, hands, boots and weapon readable at gameplay distance. Use distance LOD, reduced background contrast, baked/static lighting, compressed textures, pooled VFX and capped particles. Target stable 30 FPS on entry-level Android with Low/Balanced/High presets.

## 2. Playable classes
All classes share a humanoid skeleton and animation state machine, but have different meshes, outfit pieces, palettes, weapons, VFX and silhouettes.

### Warrior — frontline
Broad shoulders, sturdy chest armor, layered waist cloth, armored boots, visible face/helmet. Longsword + shield; later greatsword/heavy armor. Steel, crimson and gold. Skills: block, shield bash, cleave, taunt, spinning strike. Animations: idle, walk, run, turn, hit, block, light/heavy attack, skill, victory, death.

### Mage — ranged magic
Long robe, mantle, hood/hat, belt pouches, staff/spellbook. Indigo, violet and cyan. Skills: fire bolt, frost nova, lightning chain, arcane shield. Animations: idle, walk/run, cast, channel, hit, skill, victory, death.

### Archer — precision ranged
Fitted leather tunic, hood, quiver, bracers, light boots, bow and arrows. Forest green, leather brown and gold. Skills: aimed shot, multi-shot, trap, piercing arrow, roll. Animations: idle, walk/run, draw, release, reload, skill, hit, death.

### Assassin — agile melee
Layered dark armor, scarf/hood, twin daggers, agile stance. Charcoal, dark teal and crimson. Skills: dash, backstab, poison blade, shadow step, multi-hit. Animations: crouched idle, walk/run, dual slash, dash, evade, skill, hit, death.

Later customization: face/hair, skin tone options, hairstyles, armor dye, capes and weapon cosmetics. Do not delay the first playable milestone for customization.

## 3. Recruitable hunters
Recruits are humanoid models, not capsules or floating labels. Each has class, rank, nameplate, weapon, equipment silhouette, level and role. Show idle/work/combat states; followers keep spacing and avoid overlap. Roster UI shows portrait/full-body preview, role, level, rank, equipment and upgrade state. Initial active party cap: 3.

## 4. World map and zones
Create a connected starter region with distinct landmarks, traversal paths, enemy families, gathering nodes and boss gates.

### Eternal Kingdom — safe hub
Main castle/throne hall, town square, blacksmith, armorer, potion shop, merchant stalls, guild/recruit board, quest board, inn and training yard. NPCs have outfits and idle/talk/work loops. Stone roads, banners, lanterns, fountain, crates, carts, fences, trees and flower beds. No hostile random spawns in central safe zone.

### Whispering Woods — level 1–10
Dense trees, ferns, mushrooms, fallen logs, stream, ruined shrine and cave entrance. Gather herbs, mushrooms, softwood and ore. Monsters: Forest Slime, Wild Boar, Thorn Wolf, Bandit Scout. Elite: Ancient Treant. Boss: Rootfang, corrupted forest guardian.

### Ashen Quarry — level 10–20
Rocky quarry, mine rails, scaffolds, ore carts, crystals, forge ruins and lava cracks. Gather iron ore, coal and ember crystal. Monsters: Cave Bat, Rock Golem, Kobold Miner, Ember Hound. Elite: Obsidian Brute. Boss: Molgrath, Furnace Golem.

### Frostfall Ruins — level 20–30
Snowy broken fortress, frozen lake, icy bridges, blue runestones and pines. Gather frost herbs, silver ore and ice crystal. Monsters: Frost Wolf, Skeleton Guard, Ice Wraith, Ruin Archer. Elite: Frozen Knight. Boss: Glaciera, Icebound Queen.

### Dreadmoor Swamp — level 30–40
Misty marsh, dead trees, toxic pools, hanging roots, ruined watchtower and sunken crypt. Gather venom sacs, bog herbs and darkwood. Monsters: Mire Slime, Swamp Lurker, Plague Crow, Bog Witch. Elite: Rotting Abomination. Boss: Varkhul, Mire Tyrant.

### Shadow Citadel — level 40+
Black-stone fortress, crimson banners, broken statues, soul braziers and portals. Monsters: Shadow Knight, Void Stalker, Cursed Mage, Soul Reaper. Elite: Dread Captain. Raid boss: The Eternal Sovereign.

## 5. Monster roster and behavior
Every monster needs its own silhouette, face/eyes, material palette, locomotion, attack tell, hit reaction, death animation and loot identity. No recolored cubes as final enemies.

Starter: Forest Slime (rounded translucent body/core, squash-hop); Wild Boar (four-legged, tusks, charge); Thorn Wolf (quadruped, thorn mane, pack pounce); Bandit Scout (humanoid leather gear, dagger/bow, flank); Ancient Treant (bark humanoid, branch arms, glowing eyes, ground slam).

Quarry: Cave Bat (winged swoop); Rock Golem (stone humanoid, crystal joints, heavy slam); Kobold Miner (small reptilian humanoid, pickaxe, group tactics); Ember Hound (ember-cracked canine, leap/bite).

Frostfall: Frost Wolf (icy quadruped, breath mist); Skeleton Guard (armored skeleton, sword/shield, block); Ice Wraith (spectral floater, frost projectile); Ruin Archer (skeletal ranged volleys).

Dreadmoor: Mire Slime (bubbling swamp mass, toxic puddle); Swamp Lurker (amphibious ambusher); Plague Crow (large bird, dive bomb); Bog Witch (robed caster, poison cloud).

Endgame: Shadow Knight (armored greatsword humanoid); Void Stalker (lean shadow beast, blink strike); Cursed Mage (floating ritual caster); Soul Reaper (cloaked wraith, scythe).

Bosses need an arena entrance, name/health bar, readable telegraphs, 2–3 phases, stagger windows, distinctive hit/death effects and reward chest. Upgrade the existing Slime King prototype only if it becomes a fully modeled creature with clear silhouette and phase visuals.

## 6. Props, VFX and ambient life
Interactive ore veins, herb patches, trees and chests. Weapon trails, impact sparks, elemental bursts, damage numbers, hit flashes and boss telegraphs. Ambient birds, butterflies, leaves, fireflies, chimney smoke and water movement within mobile budgets. Footsteps by surface, weapon impacts, monster calls and layered music.

## 7. Camera and UI
Third-person camera frames the hero at a readable size; avoid distant framing that hides face/armor. Mobile thumb controls, large attack/skill buttons, target lock, interact prompt and quest tracker. Support 16:9 and tall phones. Roster/inspect screen shows a full-body turntable model.

## 8. Asset policy and structure
Prefer licensed rigged GLB/glTF models with animation clips. KayKit Character Pack Adventures can be evaluated as a starter humanoid set after verifying its included license; map roles to suitable models and retain license/attribution text as required. Use original or properly licensed monster/environment assets. Never assume an asset is free based on search results. Organize assets in characters, monsters, environment, props, vfx and audio folders. Replace primitive visuals in actual scenes and verify scale, materials, skeleton, animation, camera and Android import.

## 9. Milestones
1. Art foundation: import licensed humanoid GLBs; Warrior/Mage/Archer/Assassin visible in world and roster; verify animation playback.
2. Starter region: hub + Whispering Woods with real environment assets, props, gathering points and paths.
3. Starter monsters: Slime, Boar, Wolf, Bandit and Treant models with animations and attack tells.
4. Combat/progression: class skills, drops, crafting, hunter recruiting and level scaling.
5. Expand Quarry, Frostfall, Dreadmoor and Citadel with unique enemies and bosses.
6. Polish/performance: LOD, mobile presets, profiling on actual Android, no black screen and acceptable loading.

## 10. Visual acceptance criteria
- No visible capsule/box placeholder as a character or monster.
- Player/recruits have recognizable anatomy, clothing/armor, hands, feet, face/helmet and class weapon.
- Idle, walk/run and at least one attack animation visibly play on device.
- Starter monsters have distinct silhouettes, movement and attacks.
- Hub and starter forest have landmarks, paths, vegetation, props and gathering nodes.
- Camera keeps player and nearby enemies easy to see on phone.
- Android export succeeds and is manually checked on a real device; CI success alone is not visual approval.
