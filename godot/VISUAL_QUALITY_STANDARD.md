# ShadowLord: Eternal Kingdom — Realistic Dark Fantasy Art Direction

## Visual target

The project is moving away from placeholder geometry and generic low-poly presentation toward a grounded, detailed, realistic dark-fantasy 3D RPG. The target is **high visual fidelity within a mobile performance budget**, not a claim of photorealism from procedural primitives.

## Non-negotiable visual standards

- No primitive-only hero, boss, NPC, building, weapon, or major prop in the final presentation.
- Hero and humanoid NPCs need authored, rigged meshes with believable anatomy, layered clothing/armor, readable silhouettes, facial details, and animation sets.
- Creatures need species-specific anatomy, materials, locomotion, attack tells, hit reactions, death animations, and evolution variants.
- Buildings need coherent architecture, modular wall/roof/door/window assets, trim, damage/wear, interior props, and readable scale.
- Environments need terrain variation, rocks, foliage, paths, water, environmental storytelling, atmospheric depth, and consistent material response.
- Materials should use physically based albedo, normal, roughness, and where justified metallic/height maps. Avoid flat single-color surfaces.
- Lighting should use a coherent time-of-day palette, contact shadows, carefully limited realtime lights, fog/volumetrics only where affordable, and restrained bloom.
- UI should feel like an in-world dark-fantasy product: consistent typography, spacing, iconography, hierarchy, responsive safe areas, and clear touch targets.
- Audio must support materials and spaces: footsteps by surface, armor movement, creature vocalizations, weapon impacts, ambient zones, and skill sound design.

## Asset production order

1. Player necromancer: production-quality base mesh, rig, face/hood, layered robes, staff, soul focus, locomotion/combat/cast/summon animations.
2. Starter village kit: modular houses, inn, smithy, shrine, walls, gates, lanterns, furniture, clutter, and NPCs.
3. Starter ecosystem: distinct slime, beast, undead, and demon silhouettes with proper rigs, materials, animation, and evolution variants.
4. Forest and terrain kit: ground materials, trees, undergrowth, rocks, roots, water, ruins, paths, and distant landscape.
5. Combat VFX and UI: readable hit effects, spell trails, soul extraction, shadow summon, status effects, inventory, map, and skill presentation.

## Android quality strategy

- Keep a scalable quality profile: Low, Balanced, High.
- Scale render resolution, shadow quality/distance, foliage density, particle count, reflection features, and post-processing independently.
- Prefer baked/static lighting and authored LODs for environment assets; reserve realtime shadows and dynamic lights for important actors and events.
- Use texture atlases, mipmaps, compressed mobile texture formats, mesh LODs, occlusion culling where useful, and pooled VFX.
- Keep touch controls and HUD inside device safe areas and test on actual target hardware.
- Do not equate a successful headless export with visual quality or real-device performance validation.

## Current technical reality

The existing Godot project is a gameplay prototype and contains procedural meshes and simple generated geometry. Those are useful for blockouts and tests, but cannot deliver the requested realistic finish by themselves. Production-quality imported models, PBR textures, rigs, animations, lighting passes, and repeated Android device profiling are required. CI passing only confirms the checks configured in the workflow; it does not certify photorealistic visuals, gameplay completeness, or stable FPS on a phone.

## Acceptance gate

A major area is not considered visually complete until it has:
- final-quality models and materials rather than primitive placeholders;
- appropriate animation and VFX;
- consistent lighting and environmental detail;
- readable UI at common Android resolutions;
- tested performance and memory use on a real Android device;
- no regression in gameplay or controls.
