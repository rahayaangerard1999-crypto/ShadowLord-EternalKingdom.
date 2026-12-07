# Shadow Lord: Eternal Kingdom — Asset Catalog

All artwork in this directory is original project artwork created for this repository. SVG files are scalable vector assets and can be recolored/resized without raster loss. The player sprite atlas `characters/hero_directions.png` is the supplied hero reference asset.

## Characters and enemies
- `characters/hero_directions.png` — player directional atlas.
- `characters/necromancer.svg`, `characters/blood_mage.svg`, `characters/bone_summoner.svg`, `characters/shadow_reaper.svg`, `characters/plague_lord.svg`, `characters/abyss_walker.svg`, `characters/soul_weaver.svg` — class and awakening concept portraits.
- `monsters/` — slime, skeleton, wraith, brute, demon hound, corrupted knight, crypt spider, ancient treant, Abyss King, Ashen Wyvern, Grave Marshal, Void Stalker and Moss Titan. Ashen Wyvern has a four-frame hover atlas used by the renderer.

## Biome environment
- Whispering Forest: pine/blackroot trees, rocks, mushrooms, altar and lantern.
- Cursed Cemetery: gravestones, crypts, broken fence, dead trees and spectral altar.
- Forgotten Kingdom: ruins, columns, banners and royal fountain.
- Abyss Frontier / Demon Realm: bone pillars, obelisks, obsidian crystals, lava vents and demon braziers.
- Dungeon: floor tiles, cracked tiles, rune tiles, pillars, braziers, chest, gate and ruins.

## Equipment and loot
- Weapons: iron sword, necrotic staff, obsidian blade and Dragon Slayer.
- Armor/accessories: steel helmet, royal helmet, shadow chestplate, void armor, ranger boots, soul boots, rune ring, phoenix ring and Abyss Talisman.
- Materials/relics: slime core, herb, dark essence, soul gem, soul shard, ancient key, demon core and Abyss Seal.
- Consumables: health potion and greater potion.

## Combat effects and skills
- Existing: slash arc, necromancy burst, abyss portal, black flame burst, bone shatter, soul chain, poison cloud, meteor impact and necrotic wave.
- Added: Arcane Nova, Soul Rend, Bone Storm, Void Rift, Meteor Sigil and Necrotic Barrier.
- Skill icons include necrotic bolt, bone prison, soul drain, shadow step, ultimate and summon wraith.

## Branding
- `ui/logo_shadow_lord.svg` — in-game title mark.
- `ui/icon.svg` — application icon configured in `project.godot`.

## Integration status
The current Godot scene loads and renders the expanded enemy archetypes and regional landmarks, and displays the title mark in the HUD. Some item/effect/class illustrations remain catalog assets and are not yet connected to gameplay systems. SVG artwork is static; animated frame atlases, audio, full equipment slots, skill trees, and Android release signing still require implementation and testing.
