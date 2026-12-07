extends Node2D
## Playable 2D isometric survival-combat prototype for Shadow Lord: Eternal Kingdom.
## Controls: WASD/arrows move, Space attack, E interact (reserved).

const TILE_W := 96.0
const TILE_H := 48.0
const WORLD_RADIUS := 18
const PLAYER_SPEED := 245.0
const PLAYER_MAX_HP := 100
const ATTACK_RANGE := 92.0
const ATTACK_DAMAGE := 35
const ATTACK_COOLDOWN := 0.42

var player_pos := Vector2.ZERO
var player_hp := PLAYER_MAX_HP
var player_level := 1
var player_xp := 0
var xp_to_next := 100
var coins := 0
var attack_timer := 0.0
var attack_flash := 0.0
var hit_flash := 0.0
var notice := "WASD / arrows: move   SPACE: attack"
var enemies: Array[Dictionary] = []
var enemy_projectiles: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var touch_move_id := -1
var hero_atlas: Texture2D
var slime_texture: Texture2D
var skeleton_texture: Texture2D
var wraith_texture: Texture2D
var brute_texture: Texture2D
var boss_texture: Texture2D
var hound_texture: Texture2D
var knight_texture: Texture2D
var spider_texture: Texture2D
var treant_texture: Texture2D
var obelisk_texture: Texture2D
var bone_pile_texture: Texture2D
var ruined_arch_texture: Texture2D
var summon_texture: Texture2D
var health_potion_texture: Texture2D
var essence_texture: Texture2D
var coin_texture: Texture2D
var sword_texture: Texture2D
var slash_texture: Texture2D
var burst_texture: Texture2D
var portal_texture: Texture2D
var forest_rock_texture: Texture2D
var gravestone_texture: Texture2D
var tree_texture: Texture2D
var dungeon_floor_texture: Texture2D
var dungeon_cracked_texture: Texture2D
var dungeon_rune_texture: Texture2D
var dungeon_pillar_texture: Texture2D
var dungeon_brazier_texture: Texture2D
var dungeon_chest_texture: Texture2D
var dungeon_gate_texture: Texture2D
var dungeon_ruins_texture: Texture2D
var dead_tree_texture: Texture2D
var broken_fence_texture: Texture2D
var bone_pillar_texture: Texture2D
var lava_vent_texture: Texture2D
var kingdom_banner_texture: Texture2D
var wyvern_texture: Texture2D
var grave_marshal_texture: Texture2D
var void_stalker_texture: Texture2D
var moss_titan_texture: Texture2D
var altar_texture: Texture2D
var fountain_texture: Texture2D
var lantern_texture: Texture2D
var blackroot_texture: Texture2D
var crystal_texture: Texture2D
var brazier_texture: Texture2D
var logo_texture: Texture2D
var hero_facing := 0 # 0 front, 1 left, 2 right, 3 back
var touch_origin := Vector2.ZERO
var touch_vector := Vector2.ZERO
var vfx: Array[Dictionary] = []
var loot_drops: Array[Dictionary] = []
var inventory: Dictionary = {"slime_core": 0, "herb": 0, "dark_essence": 0, "abyss_seal": 0, "health_potion": 2}
var save_timer := 0.0
var bag_open := false
var pause_open := false
var specialization_open := false
var specialization := 0
var player_invulnerable := 0.0
var dodge_cooldown := 0.0
var combo_count := 0
var combo_timer := 0.0
var equipment_level := 0
var equipment_attack := 0
var equipped_gear: Dictionary = {"weapon": {}, "helmet": {}, "armor": {}, "boots": {}, "ring": {}}
var gear_bag: Array[Dictionary] = []
var summon_cooldown := 0.0
var dungeon_active := false
var dungeon_boss_defeated := false
var dungeon_boss_spawned := false
var summon_phase := 0.0
var skill_cooldowns := {"soul_nova": 0.0, "bone_storm": 0.0, "shadow_step": 0.0}
var skill_flash := 0.0

func _ready() -> void:
	rng.randomize()
	if ResourceLoader.exists("res://assets/characters/hero_directions.png"):
		hero_atlas = load("res://assets/characters/hero_directions.png") as Texture2D
	if ResourceLoader.exists("res://assets/monsters/forest_slime.svg"):
		slime_texture = load("res://assets/monsters/forest_slime.svg") as Texture2D
	skeleton_texture = load("res://assets/monsters/skeleton_warrior.svg") as Texture2D
	wraith_texture = load("res://assets/monsters/wraith.svg") as Texture2D
	brute_texture = load("res://assets/monsters/ember_brute.svg") as Texture2D
	boss_texture = load("res://assets/monsters/abyss_king.svg") as Texture2D
	hound_texture = load("res://assets/monsters/demon_hound.svg") as Texture2D
	knight_texture = load("res://assets/monsters/corrupted_knight.svg") as Texture2D
	spider_texture = load("res://assets/monsters/crypt_spider.svg") as Texture2D
	treant_texture = load("res://assets/monsters/ancient_treant.svg") as Texture2D
	obelisk_texture = load("res://assets/environment/demon_obelisk.svg") as Texture2D
	bone_pile_texture = load("res://assets/environment/demon_bone_pile.svg") as Texture2D
	ruined_arch_texture = load("res://assets/environment/ruined_arch.svg") as Texture2D
	summon_texture = load("res://assets/characters/necromancer_summon.svg") as Texture2D
	health_potion_texture = load("res://assets/items/health_potion.svg") as Texture2D
	essence_texture = load("res://assets/items/dark_essence.svg") as Texture2D
	coin_texture = load("res://assets/items/ancient_coin.svg") as Texture2D
	sword_texture = load("res://assets/items/iron_sword.svg") as Texture2D
	slash_texture = load("res://assets/effects/slash_arc.svg") as Texture2D
	burst_texture = load("res://assets/effects/necromancy_burst.svg") as Texture2D
	portal_texture = load("res://assets/effects/abyss_portal.svg") as Texture2D
	forest_rock_texture = load("res://assets/environment/forest_rock.svg") as Texture2D
	gravestone_texture = load("res://assets/environment/cemetery_gravestone.svg") as Texture2D
	if ResourceLoader.exists("res://assets/environment/forest_pine.svg"):
		tree_texture = load("res://assets/environment/forest_pine.svg") as Texture2D
	dungeon_floor_texture = load("res://assets/environment/dungeon_floor.svg") as Texture2D
	dungeon_cracked_texture = load("res://assets/environment/dungeon_floor_cracked.svg") as Texture2D
	dungeon_rune_texture = load("res://assets/environment/dungeon_rune_tile.svg") as Texture2D
	dungeon_pillar_texture = load("res://assets/environment/dungeon_pillar.svg") as Texture2D
	dungeon_brazier_texture = load("res://assets/environment/dungeon_brazier.svg") as Texture2D
	dungeon_chest_texture = load("res://assets/environment/dungeon_chest.svg") as Texture2D
	dungeon_gate_texture = load("res://assets/environment/dungeon_gate.svg") as Texture2D
	dungeon_ruins_texture = load("res://assets/environment/dungeon_ruins.svg") as Texture2D
	dead_tree_texture = load("res://assets/environment/forest_dead_tree.svg") as Texture2D
	broken_fence_texture = load("res://assets/environment/cemetery_broken_fence.svg") as Texture2D
	bone_pillar_texture = load("res://assets/environment/abyss_bone_pillar.svg") as Texture2D
	lava_vent_texture = load("res://assets/environment/demon_realm_lava_vent.svg") as Texture2D
	kingdom_banner_texture = load("res://assets/environment/forgotten_kingdom_banner.svg") as Texture2D
	wyvern_texture = load("res://assets/monsters/ashen_wyvern_atlas.svg") as Texture2D
	grave_marshal_texture = load("res://assets/monsters/grave_marshal.svg") as Texture2D
	void_stalker_texture = load("res://assets/monsters/void_stalker.svg") as Texture2D
	moss_titan_texture = load("res://assets/monsters/moss_titan.svg") as Texture2D
	altar_texture = load("res://assets/environment/whispering_altar.svg") as Texture2D
	fountain_texture = load("res://assets/environment/royal_fountain.svg") as Texture2D
	lantern_texture = load("res://assets/environment/soul_lantern.svg") as Texture2D
	blackroot_texture = load("res://assets/environment/blackroot_tree.svg") as Texture2D
	crystal_texture = load("res://assets/environment/obsidian_crystal.svg") as Texture2D
	brazier_texture = load("res://assets/environment/demon_brazier.svg") as Texture2D
	logo_texture = load("res://assets/ui/logo_shadow_lord.svg") as Texture2D
	_load_player_data()
	_spawn_initial_enemies()
	queue_redraw()

func _process(delta: float) -> void:
	if pause_open:
		queue_redraw()
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	for skill in skill_cooldowns.keys():
		skill_cooldowns[skill] = maxf(0.0, float(skill_cooldowns[skill]) - delta)
	skill_flash = maxf(0.0, skill_flash - delta)
	attack_flash = maxf(0.0, attack_flash - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	player_invulnerable = maxf(0.0, player_invulnerable - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	if combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - delta)
		if combo_timer <= 0.0:
			combo_count = 0
	_handle_movement(delta)
	_update_enemies(delta)
	_update_enemy_projectiles(delta)
	_update_summon(delta)
	_update_vfx(delta)
	_update_loot(delta)
	save_timer += delta
	if save_timer >= 8.0:
		save_timer = 0.0
		_save_player_data()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var size := get_viewport_rect().size
			var point: Vector2 = event.position
			if _touch_button_rect("pause", size).has_point(point):
				pause_open = not pause_open
				bag_open = false
				specialization_open = false
				if pause_open:
					_save_player_data()
			elif pause_open:
				if _pause_action_rect("resume", size).has_point(point):
					pause_open = false
				elif _pause_action_rect("save", size).has_point(point):
					_save_player_data()
					notice = "Progres berhasil disimpan."
				elif _pause_action_rect("close", size).has_point(point):
					pause_open = false
			elif _touch_button_rect("bag", size).has_point(point):
				bag_open = not bag_open
				specialization_open = false
			elif player_level >= 20 and specialization == 0 and _touch_button_rect("class", size).has_point(point):
				specialization_open = not specialization_open
				bag_open = false
			elif specialization_open:
				var panel_top := size.y * 0.5 - 150.0
				var panel_left := size.x * 0.5 - 160.0
				if point.x >= panel_left and point.x <= panel_left + 320.0 and point.y >= panel_top + 78.0 and point.y < panel_top + 258.0:
					var choice := int((point.y - panel_top - 78.0) / 30.0) + 1
					if choice >= 1 and choice <= 6:
						specialization = choice
						notice = "Spesialisasi: " + _specialization_name(specialization)
						_save_player_data()
				specialization_open = false
			elif bag_open:
				var slot_to_equip := _inventory_gear_slot_at(point, size)
				if slot_to_equip != "":
					_equip_best_gear(slot_to_equip)
				elif _inventory_upgrade_rect(size).has_point(point):
					_upgrade_equipment()
				else:
					bag_open = false
			elif _touch_button_rect("dodge", size).has_point(point):
				_dodge()
			elif _touch_button_rect("potion", size).has_point(point):
				_use_health_potion()
			elif _touch_button_rect("loot", size).has_point(point):
				if dungeon_active:
					_leave_dungeon()
				elif player_pos.distance_to(Vector2(650.0, 0.0)) <= 100.0:
					_enter_dungeon()
				else:
					_collect_nearby_loot()
			elif _touch_button_rect("skill_1", size).has_point(point):
				_cast_skill("soul_nova")
			elif _touch_button_rect("skill_2", size).has_point(point):
				_cast_skill("bone_storm")
			elif _touch_button_rect("skill_3", size).has_point(point):
				_cast_skill("shadow_step")
			elif point.x < size.x * 0.48 and point.y > size.y * 0.48:
				touch_move_id = event.index
				touch_origin = point
				touch_vector = Vector2.ZERO
			elif point.x > size.x * 0.52 and point.y > size.y * 0.48:
				_attack()
		elif event.index == touch_move_id:
			touch_move_id = -1
			touch_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == touch_move_id:
		touch_vector = (event.position - touch_origin).limit_length(62.0) / 62.0
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			pause_open = not pause_open
			if pause_open:
				bag_open = false
				specialization_open = false
				_save_player_data()
			return
		if pause_open:
			return
		if event.keycode == KEY_SPACE:
			_attack()
		elif event.keycode == KEY_SHIFT:
			_dodge()
		elif event.keycode == KEY_Q:
			_cast_skill("soul_nova")
		elif event.keycode == KEY_R:
			_cast_skill("bone_storm")
		elif event.keycode == KEY_F:
			_cast_skill("shadow_step")
		elif event.keycode == KEY_H:
			_use_health_potion()
		elif event.keycode == KEY_E:
			if dungeon_active:
				_leave_dungeon()
			elif player_pos.distance_to(Vector2(650.0, 0.0)) <= 100.0:
				_enter_dungeon()
			else:
				_collect_nearby_loot()
		elif event.keycode == KEY_I or event.keycode == KEY_TAB:
			bag_open = not bag_open
		elif event.keycode >= KEY_1 and event.keycode <= KEY_6 and player_level >= 20 and specialization == 0:
			specialization = event.keycode - KEY_0
			notice = "Spesialisasi: " + _specialization_name(specialization)
			_save_player_data()
		elif event.keycode == KEY_U:
			_upgrade_equipment()

func _inventory_upgrade_rect(viewport_size: Vector2) -> Rect2:
	var panel_size := Vector2(380.0, 420.0)
	var panel_pos := (viewport_size - panel_size) * 0.5
	return Rect2(panel_pos + Vector2(202.0, 344.0), Vector2(158.0, 42.0))

func _pause_action_rect(action: String, viewport_size: Vector2) -> Rect2:
	var panel_pos := viewport_size * 0.5 - Vector2(180.0, 130.0)
	match action:
		"resume":
			return Rect2(panel_pos + Vector2(24.0, 88.0), Vector2(132.0, 48.0))
		"save":
			return Rect2(panel_pos + Vector2(24.0, 148.0), Vector2(132.0, 48.0))
		"close":
			return Rect2(panel_pos + Vector2(180.0, 88.0), Vector2(132.0, 48.0))
	return Rect2()

func _touch_button_rect(button: String, viewport_size: Vector2) -> Rect2:
	match button:
		"pause":
			return Rect2(viewport_size.x - 320.0, 54.0, 88.0, 42.0)
		"bag":
			return Rect2(viewport_size.x - 108.0, 54.0, 88.0, 42.0)
		"class":
			return Rect2(viewport_size.x - 222.0, 54.0, 96.0, 42.0)
		"skill_1":
			return Rect2(viewport_size.x - 304.0, viewport_size.y - 180.0, 56.0, 48.0)
		"skill_2":
			return Rect2(viewport_size.x - 240.0, viewport_size.y - 180.0, 56.0, 48.0)
		"skill_3":
			return Rect2(viewport_size.x - 176.0, viewport_size.y - 180.0, 56.0, 48.0)
		"loot":
			return Rect2(viewport_size.x - 150.0, viewport_size.y - 226.0, 122.0, 38.0)
		"potion":
			return Rect2(viewport_size.x - 150.0, viewport_size.y - 274.0, 122.0, 38.0)
		"dodge":
			return Rect2(viewport_size.x - 376.0, viewport_size.y - 180.0, 64.0, 48.0)
	return Rect2()

func _handle_movement(delta: float) -> void:
	var direction := touch_vector
	if touch_move_id < 0:
		direction = Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			direction.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			direction.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			direction.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			direction.y += 1.0
	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		if absf(direction.x) > absf(direction.y):
			hero_facing = 2 if direction.x > 0.0 else 1
		else:
			hero_facing = 3 if direction.y < 0.0 else 0
		# Convert screen-relative input into the isometric world's two axes.
		player_pos += Vector2(direction.x + direction.y * 2.0, -direction.x + direction.y * 2.0) * PLAYER_SPEED * delta
		var bound := float(WORLD_RADIUS) * TILE_W * 0.5
		player_pos.x = clampf(player_pos.x, -bound, bound)
		player_pos.y = clampf(player_pos.y, -bound * 0.5, bound * 0.5)


func _dodge() -> void:
	if dodge_cooldown > 0.0 or pause_open or bag_open or specialization_open:
		return
	var direction := touch_vector
	if touch_move_id < 0:
		direction = Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			direction.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			direction.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			direction.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			direction.y += 1.0
	if direction.length_squared() <= 0.001:
		var facing := _facing_vector()
		player_pos += facing * 190.0
	else:
		direction = direction.normalized()
		var iso_direction := Vector2(direction.x + direction.y * 2.0, -direction.x + direction.y * 2.0).normalized()
		player_pos += iso_direction * 190.0
	var bound := float(WORLD_RADIUS) * TILE_W * 0.5
	player_pos.x = clampf(player_pos.x, -bound, bound)
	player_pos.y = clampf(player_pos.y, -bound * 0.5, bound * 0.5)
	dodge_cooldown = 2.4
	player_invulnerable = maxf(player_invulnerable, 0.62)
	_spawn_vfx("slash", player_pos, Color(0.28, 0.82, 1.0), 0.42, 1.35, _iso(_facing_vector()).normalized())
	_spawn_vfx("impact", player_pos, Color(0.38, 0.55, 1.0), 0.3, 0.8)
	notice = "SHADOW DODGE — serangan dihindari."

func _enter_dungeon() -> void:
	if player_level < 10:
		notice = "Gerbang Abyss terkunci. Minimal level 10."
		return
	dungeon_active = true
	player_pos = Vector2.ZERO
	loot_drops.clear()
	enemies.clear()
	enemy_projectiles.clear()
	if not dungeon_boss_defeated:
		enemies.append({"pos": Vector2(0, -190), "kind": "dungeon_boss", "hp": 900, "max_hp": 900, "speed": 42.0, "attack_cd": 1.4, "attack_pattern": 0, "phase": 1, "alive": true, "bob": 0.0, "respawn": 0.0})
		dungeon_boss_spawned = true
		notice = "RUANGAN RAJA ABYSS — kalahkan penjaga kuno!"
	else:
		notice = "Ruang Raja Abyss telah ditaklukkan."

func _leave_dungeon() -> void:
	dungeon_active = false
	player_pos = Vector2(650.0, 0.0)
	enemy_projectiles.clear()
	enemies.clear()
	_spawn_initial_enemies()
	notice = "Kembali ke Hutan Berbisik."

func _spawn_initial_enemies() -> void:
	var kinds := ["slime", "skeleton", "wraith", "brute", "demon_hound", "corrupted_knight", "crypt_spider", "ancient_treant", "ashen_wyvern", "grave_marshal", "void_stalker", "moss_titan"]
	var health := [70, 95, 82, 150, 115, 180, 78, 210, 190, 230, 165, 260]
	var speeds := [56.0, 48.0, 76.0, 30.0, 92.0, 38.0, 68.0, 24.0, 62.0, 34.0, 88.0, 22.0]
	for i in range(kinds.size()):
		var angle := TAU * float(i) / float(kinds.size())
		var distance := rng.randf_range(230.0, 620.0)
		var index := i % kinds.size()
		# Spawn around the current checkpoint, not the world origin after leaving a dungeon.
		enemies.append({
			"pos": player_pos + Vector2(cos(angle), sin(angle)) * distance,
			"kind": kinds[index], "hp": health[index], "max_hp": health[index],
			"speed": speeds[index], "attack_cd": rng.randf_range(0.2, 1.0), "windup": 0.0, "windup_active": false,
			"alive": true, "bob": rng.randf_range(0.0, TAU), "respawn": 0.0
		})

func _update_enemies(delta: float) -> void:
	for enemy in enemies:
		if not enemy.alive:
			if str(enemy.get("kind", "")) == "dungeon_boss" and dungeon_boss_defeated:
				continue
			enemy.respawn = maxf(0.0, float(enemy.get("respawn", 0.0)) - delta)
			if float(enemy.respawn) <= 0.0:
				enemy.alive = true
				enemy.hp = enemy.max_hp
				enemy.pos = player_pos + Vector2(rng.randf_range(-420.0, 420.0), rng.randf_range(-240.0, 240.0))
			continue
		enemy.attack_cd = maxf(0.0, float(enemy.attack_cd) - delta)
		enemy.hit_flash = maxf(0.0, float(enemy.get("hit_flash", 0.0)) - delta)
		enemy.windup = maxf(0.0, float(enemy.get("windup", 0.0)) - delta)
		enemy.bob = fposmod(float(enemy.bob) + delta * 2.8, TAU)
		var offset: Vector2 = player_pos - enemy.pos
		var distance := offset.length()
		var enemy_kind := str(enemy.get("kind", "slime"))
		var ranged := enemy_kind == "wraith" or enemy_kind == "ashen_wyvern" or enemy_kind == "void_stalker" or enemy_kind == "grave_marshal"
		if enemy_kind == "dungeon_boss" and distance <= 320.0 and distance > 70.0 and enemy.attack_cd <= 0.0:
			var boss_hp_ratio := float(enemy.hp) / float(enemy.max_hp)
			var boss_phase := 3 if boss_hp_ratio <= 0.30 else (2 if boss_hp_ratio <= 0.65 else 1)
			var previous_phase := int(enemy.get("phase", 1))
			if boss_phase > previous_phase:
				enemy.phase = boss_phase
				var phase_color := Color(1.0, 0.12, 0.28) if boss_phase == 3 else Color(0.76, 0.22, 1.0)
				_spawn_vfx("death", enemy.pos, phase_color, 1.0, 1.8)
				_spawn_combat_text("ABYSS KING — PHASE %d" % boss_phase, enemy.pos + Vector2(0, -82), phase_color)
				notice = "ABYSS KING MEMASUKI FASE %d! Serangannya semakin ganas." % boss_phase
			var burst_count := 6 if boss_phase == 3 else (4 if boss_phase == 2 else 3)
			var spread_angle := 0.16 if boss_phase == 3 else (0.24 if boss_phase == 2 else 0.22)
			var projectile_speed := 305.0 if boss_phase == 3 else (265.0 if boss_phase == 2 else 235.0)
			var projectile_damage := 17 if boss_phase == 3 else (14 if boss_phase == 2 else 12)
			var projectile_tint := Color(1.0, 0.12, 0.32) if boss_phase == 3 else (Color(0.82, 0.24, 1.0) if boss_phase == 2 else Color(0.65, 0.22, 1.0))
			var radial_attack := boss_phase >= 2 and int(enemy.get("attack_pattern", 0)) % 2 == 1
			var radial_count := 12 if boss_phase == 3 else 8
			if radial_attack:
				for shot in range(radial_count):
					var radial_angle := TAU * float(shot) / float(radial_count)
					enemy_projectiles.append({"pos": enemy.pos + Vector2(0, -34), "vel": Vector2.RIGHT.rotated(radial_angle) * projectile_speed * 0.82, "life": 2.2, "damage": projectile_damage, "tint": projectile_tint})
			else:
				var base_angle := offset.angle()
				for shot in range(burst_count):
					var spread := (float(shot) - float(burst_count - 1) * 0.5) * spread_angle
					enemy_projectiles.append({"pos": enemy.pos + Vector2(0, -34), "vel": Vector2.RIGHT.rotated(base_angle + spread) * projectile_speed, "life": 2.0, "damage": projectile_damage, "tint": projectile_tint})
			enemy.attack_pattern = int(enemy.get("attack_pattern", 0)) + 1
			enemy.attack_cd = 1.65 if boss_phase == 3 else (2.15 if boss_phase == 2 else 2.65)
			_spawn_vfx("impact", enemy.pos, projectile_tint, 0.42, 1.25)
		elif ranged:
			if distance < 145.0 and distance > 0.001:
				enemy.pos -= offset.normalized() * float(enemy.speed) * 0.8 * delta
			elif distance > 270.0 and distance < 560.0:
				enemy.pos += offset.normalized() * float(enemy.speed) * delta
			if distance <= 360.0 and distance > 70.0 and enemy.attack_cd <= 0.0:
				var shot_color := Color(0.48, 0.24, 1.0) if enemy_kind == "void_stalker" else (Color(0.35, 0.82, 1.0) if enemy_kind == "wraith" else Color(1.0, 0.38, 0.18))
				var shot_damage := 13 if enemy_kind == "grave_marshal" else (11 if enemy_kind == "ashen_wyvern" else 9)
				enemy_projectiles.append({"pos": enemy.pos + Vector2(0, -22), "vel": offset.normalized() * (300.0 if enemy_kind == "ashen_wyvern" else 250.0), "life": 2.0, "damage": shot_damage, "tint": shot_color})
				enemy.attack_cd = 2.0 if enemy_kind == "grave_marshal" else 2.35
				_spawn_vfx("impact", enemy.pos + offset.normalized() * 18.0, shot_color, 0.22, 0.55)
		elif distance > 48.0 and distance < 560.0:
			enemy.windup_active = false
			enemy.windup = 0.0
			enemy.pos += offset.normalized() * float(enemy.speed) * delta
		elif distance <= 48.0:
			if enemy.attack_cd <= 0.0:
				if not bool(enemy.get("windup_active", false)):
					enemy.windup_active = true
					enemy.windup = 0.28
				elif float(enemy.get("windup", 0.0)) <= 0.0:
					var enemy_damage := 22 if enemy_kind == "dungeon_boss" else (6 if enemy_kind == "slime" else (9 if enemy_kind == "skeleton" else 14))
					if player_invulnerable <= 0.0:
						var received_damage := maxi(1, enemy_damage - _gear_stat_total("defense") - (3 if specialization == 4 else (2 if specialization == 6 else 0)))
						_break_combo()
						player_hp -= received_damage
						_spawn_combat_text("-%d" % received_damage, player_pos + Vector2(0, -24), Color(1.0, 0.34, 0.34))
						_spawn_vfx("impact", player_pos, Color(1.0, 0.18, 0.28), 0.34, 1.1)
						player_invulnerable = 0.75
					enemy.windup_active = false
					enemy.windup = 0.0
					enemy.attack_cd = 1.15
					hit_flash = 0.18
					if player_hp <= 0:
						_handle_player_defeat()
		else:
			enemy.windup_active = false
			enemy.windup = 0.0

func _update_enemy_projectiles(delta: float) -> void:
	for i in range(enemy_projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = enemy_projectiles[i]
		projectile.pos = projectile.pos + projectile.vel * delta
		projectile.life = float(projectile.life) - delta
		if float(projectile.life) <= 0.0:
			enemy_projectiles.remove_at(i)
			continue
		if player_pos.distance_to(projectile.pos) <= 22.0:
			if player_invulnerable <= 0.0:
				var raw_damage := int(projectile.damage)
				var received_damage := maxi(1, raw_damage - _gear_stat_total("defense") - (3 if specialization == 4 else (2 if specialization == 6 else 0)))
				_break_combo()
				player_hp -= received_damage
				_spawn_combat_text("-%d" % received_damage, player_pos + Vector2(0, -24), Color(1.0, 0.34, 0.34))
				_spawn_vfx("impact", player_pos, projectile.tint, 0.36, 1.0)
				player_invulnerable = 0.75
				hit_flash = 0.18
				if player_hp <= 0:
					_handle_player_defeat()
			enemy_projectiles.remove_at(i)
		else:
			enemy_projectiles[i] = projectile

func _attack() -> void:
	if attack_timer > 0.0:
		return
	attack_timer = ATTACK_COOLDOWN
	attack_flash = 0.28
	var facing := _facing_vector()
	var slash_pos := player_pos + facing * 34.0
	_spawn_vfx("slash", slash_pos, Color(0.72, 0.35, 1.0), 0.34, 1.0, _iso(facing).normalized())
	var target_index := -1
	var best_distance := ATTACK_RANGE
	for i in range(enemies.size()):
		var enemy := enemies[i]
		if not enemy.alive:
			continue
		var to_enemy: Vector2 = enemy.pos - player_pos
		var distance := to_enemy.length()
		if distance >= best_distance or distance <= 0.001:
			continue
		# Attack only in the character's facing arc; no more hitting enemies behind the hero.
		if facing.dot(to_enemy.normalized()) < 0.05:
			continue
		best_distance = distance
		target_index = i
	if target_index >= 0:
		_spawn_vfx("impact", enemies[target_index].pos, Color(0.82, 0.56, 1.0), 0.42, 1.0)
		_register_combat_hit(enemies[target_index].pos)
		var hit_damage := int(round((ATTACK_DAMAGE + equipment_attack + _specialization_damage_bonus() + _gear_stat_total("attack")) * (1.0 + _combo_damage_bonus())))
		enemies[target_index].hp = int(enemies[target_index].hp) - hit_damage
		enemies[target_index].hit_flash = 0.14
		_spawn_combat_text("-%d" % hit_damage, enemies[target_index].pos, Color(1.0, 0.82, 0.48))
		if int(enemies[target_index].hp) <= 0:
			if str(enemies[target_index].get("kind", "")) == "dungeon_boss":
				dungeon_boss_defeated = true
				enemies[target_index].alive = false
				loot_drops.append({"pos": enemies[target_index].pos, "kind": "abyss_seal", "life": 9999.0, "bob": 0.0})
				var abyss_gear := _create_gear_drop(true)
				abyss_gear["name"] = "Abyss Sovereign " + str(abyss_gear["slot"]).capitalize()
				loot_drops.append({"pos": enemies[target_index].pos + Vector2(22, -12), "kind": "gear", "gear": abyss_gear, "life": 9999.0, "bob": 0.0})
				coins += 250
				player_xp += 300
				_check_level_up()
				_save_player_data()
				_spawn_vfx("death", enemies[target_index].pos, Color(0.72, 0.18, 1.0), 1.6, 2.8)
				notice = "RAJA ABYSS TUMBANG! +300 XP, +250 koin. Ambil Segel Abyss!"
				return
			enemies[target_index].alive = false
			enemies[target_index].respawn = 8.0
			_spawn_vfx("death", enemies[target_index].pos, Color(0.48, 0.16, 0.86), 0.9, 1.8)
			var defeated_kind := str(enemies[target_index].get("kind", "slime"))
			var coin_reward := 5 if defeated_kind == "slime" else (8 if defeated_kind == "skeleton" else (10 if defeated_kind == "wraith" else 16))
			var xp_reward := 20 if defeated_kind == "slime" else (28 if defeated_kind == "skeleton" else (32 if defeated_kind == "wraith" else 45))
			coins += coin_reward
			var drop_type := "slime_core" if defeated_kind == "slime" else ("herb" if defeated_kind == "skeleton" else "dark_essence")
			loot_drops.append({"pos": enemies[target_index].pos, "kind": drop_type, "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
			if defeated_kind == "brute" and rng.randf() < 0.45:
				loot_drops.append({"pos": enemies[target_index].pos + Vector2(18, 8), "kind": "dark_essence", "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
			if rng.randf() < 0.16:
				loot_drops.append({"pos": enemies[target_index].pos + Vector2(-16, 12), "kind": "health_potion", "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
			if rng.randf() < 0.14:
				loot_drops.append({"pos": enemies[target_index].pos + Vector2(16, -10), "kind": "gear", "gear": _create_gear_drop(), "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
			player_xp += xp_reward
			_check_level_up()
			_save_player_data()
			notice = "%s dikalahkan! +%d XP, +%d koin." % [_enemy_display_name(enemies[target_index]), xp_reward, coin_reward]
		else:
			notice = "Serangan mengenai %s." % _enemy_display_name(enemies[target_index])
	else:
		notice = "Tidak ada monster di depan. Putar arah lalu serang."


func _cast_skill(skill: String) -> void:
	if player_level < 5:
		notice = "Skill aktif terbuka mulai level 5."
		return
	if float(skill_cooldowns.get(skill, 0.0)) > 0.0:
		notice = "Skill masih cooldown: %.1f dtk." % float(skill_cooldowns[skill])
		return
	var facing := _facing_vector()
	var hits := 0
	if skill == "soul_nova":
		skill_cooldowns[skill] = 8.0
		skill_flash = 0.55
		_spawn_vfx("death", player_pos, Color(0.62, 0.24, 1.0), 0.9, 2.0)
		for i in range(enemies.size()):
			if enemies[i].alive and player_pos.distance_to(enemies[i].pos) <= 175.0:
				_apply_skill_damage(i, 58 + _specialization_damage_bonus())
				hits += 1
		notice = "SOUL NOVA! %d musuh terkena ledakan jiwa." % hits
	elif skill == "bone_storm":
		skill_cooldowns[skill] = 11.0
		skill_flash = 0.7
		_spawn_vfx("impact", player_pos + facing * 52.0, Color(0.82, 0.82, 1.0), 1.0, 2.3)
		for i in range(enemies.size()):
			if enemies[i].alive and player_pos.distance_to(enemies[i].pos) <= 135.0:
				_apply_skill_damage(i, 42 + (12 if specialization == 2 else 0))
				enemies[i].speed = maxf(12.0, float(enemies[i].speed) * 0.55)
				hits += 1
		notice = "BONE STORM! %d musuh dihantam dan diperlambat." % hits
	elif skill == "shadow_step":
		skill_cooldowns[skill] = 6.0
		var start := player_pos
		player_pos += facing * 155.0
		var bound := float(WORLD_RADIUS) * TILE_W * 0.5
		player_pos.x = clampf(player_pos.x, -bound, bound)
		player_pos.y = clampf(player_pos.y, -bound * 0.5, bound * 0.5)
		_spawn_vfx("slash", start, Color(0.35, 0.72, 1.0), 0.45, 1.5, _iso(facing).normalized())
		_spawn_vfx("impact", player_pos, Color(0.42, 0.22, 1.0), 0.55, 1.5)
		for i in range(enemies.size()):
			if enemies[i].alive and player_pos.distance_to(enemies[i].pos) <= 105.0:
				_apply_skill_damage(i, 48 + (10 if specialization == 6 else 0))
				hits += 1
		notice = "SHADOW STEP! Berpindah dan menebas %d musuh." % hits
	_save_player_data()

func _apply_skill_damage(index: int, damage: int) -> void:
	if index < 0 or index >= enemies.size() or not enemies[index].alive:
		return
	_register_combat_hit(enemies[index].pos)
	var final_damage := int(round((damage + _gear_stat_total("attack")) * (1.0 + _combo_damage_bonus())))
	enemies[index].hp = int(enemies[index].hp) - final_damage
	_spawn_combat_text("-%d" % final_damage, enemies[index].pos, Color(0.82, 0.68, 1.0))
	_spawn_vfx("impact", enemies[index].pos, Color(0.76, 0.48, 1.0), 0.42, 1.25)
	if int(enemies[index].hp) > 0:
		return
	var defeated_kind := str(enemies[index].get("kind", "slime"))
	if defeated_kind == "dungeon_boss":
		dungeon_boss_defeated = true
		enemies[index].alive = false
		loot_drops.append({"pos": enemies[index].pos, "kind": "abyss_seal", "life": 9999.0, "bob": 0.0})
		var abyss_gear := _create_gear_drop(true)
		abyss_gear["name"] = "Abyss Sovereign " + str(abyss_gear["slot"]).capitalize()
		loot_drops.append({"pos": enemies[index].pos + Vector2(22, -12), "kind": "gear", "gear": abyss_gear, "life": 9999.0, "bob": 0.0})
		coins += 250
		player_xp += 300
		notice = "RAJA ABYSS TUMBANG! +300 XP, +250 koin."
		_check_level_up()
		_save_player_data()
		return
	else:
		enemies[index].alive = false
		enemies[index].respawn = 8.0
		var coin_reward := 5 if defeated_kind == "slime" else (8 if defeated_kind == "skeleton" else (10 if defeated_kind == "wraith" else 16))
		var xp_reward := 20 if defeated_kind == "slime" else (28 if defeated_kind == "skeleton" else (32 if defeated_kind == "wraith" else 45))
		coins += coin_reward
		player_xp += xp_reward
		var drop := "slime_core" if defeated_kind == "slime" else ("herb" if defeated_kind == "skeleton" else "dark_essence")
		if inventory.has(drop):
			loot_drops.append({"pos": enemies[index].pos, "kind": drop, "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
		if defeated_kind == "brute" and rng.randf() < 0.45:
			loot_drops.append({"pos": enemies[index].pos + Vector2(18, 8), "kind": "dark_essence", "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
		if rng.randf() < 0.16:
			loot_drops.append({"pos": enemies[index].pos + Vector2(-16, 12), "kind": "health_potion", "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
		if rng.randf() < 0.14:
			loot_drops.append({"pos": enemies[index].pos + Vector2(16, -10), "kind": "gear", "gear": _create_gear_drop(), "life": 60.0, "bob": rng.randf_range(0.0, TAU)})
		notice = "%s tumbang oleh skill! +%d XP, +%d koin." % [_enemy_display_name(enemies[index]), xp_reward, coin_reward]
		_spawn_vfx("death", enemies[index].pos, Color(0.62, 0.22, 0.95), 0.85, 1.7)
	_check_level_up()
	_save_player_data()

func _enemy_display_name(enemy: Dictionary) -> String:
	var names := {"slime": "Forest Slime", "skeleton": "Skeleton", "wraith": "Wraith", "brute": "Brute", "demon_hound": "Demon Hound", "corrupted_knight": "Corrupted Knight", "crypt_spider": "Crypt Spider", "ancient_treant": "Ancient Treant", "ashen_wyvern": "Ashen Wyvern", "grave_marshal": "Grave Marshal", "void_stalker": "Void Stalker", "moss_titan": "Moss Titan", "dungeon_boss": "Abyss King"}
	return str(names.get(str(enemy.get("kind", "slime")), "Monster"))

func _specialization_name(id: int) -> String:
	var names := ["Belum dipilih", "Soul Reaper", "Bone Sovereign", "Wraith Caller", "Grave Oracle", "Abyss Weaver", "Death Knight"]
	return names[clampi(id, 0, 6)]

func _specialization_damage_bonus() -> int:
	match specialization:
		1: return 12
		2: return 4
		5: return 6
		6: return 9
	return 0

func _gear_stat_total(stat: String) -> int:
	var total := 0
	for slot in equipped_gear.keys():
		var item: Dictionary = equipped_gear[slot]
		total += int(item.get(stat, 0))
	return total

func _max_player_hp() -> int:
	return PLAYER_MAX_HP + _gear_stat_total("hp") + (20 if specialization == 2 else (15 if specialization == 4 else 0))

func _inventory_gear_slot_at(point: Vector2, viewport_size: Vector2) -> String:
	var origin := (viewport_size - Vector2(380.0, 420.0)) * 0.5
	var slots := ["weapon", "helmet", "armor", "boots", "ring"]
	for i in range(slots.size()):
		if Rect2(origin + Vector2(16.0, 82.0 + float(i) * 43.0), Vector2(348.0, 37.0)).has_point(point):
			return slots[i]
	return ""

func _create_gear_drop(force_legendary: bool = false) -> Dictionary:
	var slots := ["weapon", "helmet", "armor", "boots", "ring"]
	var slot: String = slots[rng.randi_range(0, slots.size() - 1)]
	var roll := rng.randf()
	var rarity := "Legendary" if force_legendary else "Common"
	var tier := 4 if force_legendary else 1
	if not force_legendary and roll >= 0.985:
		rarity = "Legendary"
		tier = 4
	elif not force_legendary and roll >= 0.91:
		rarity = "Epic"
		tier = 3
	elif not force_legendary and roll >= 0.72:
		rarity = "Rare"
		tier = 2
	var scale := 1 + int(player_level / 10)
	var item: Dictionary = {"slot": slot, "rarity": rarity, "name": rarity + " " + slot.capitalize(), "attack": 0, "hp": 0, "defense": 0}
	match slot:
		"weapon":
			item["attack"] = 2 * tier * scale
		"helmet":
			item["hp"] = 4 * tier * scale
			item["defense"] = tier
		"armor":
			item["hp"] = 9 * tier * scale
			item["defense"] = 2 * tier
		"boots":
			item["hp"] = 3 * tier * scale
			item["defense"] = tier
		"ring":
			item["attack"] = tier * scale
			item["hp"] = 3 * tier * scale
	return item

func _equip_best_gear(slot: String) -> void:
	var best_index := -1
	var best_score := -1
	for i in range(gear_bag.size()):
		var candidate: Dictionary = gear_bag[i]
		if str(candidate.get("slot", "")) != slot:
			continue
		var score := int(candidate.get("attack", 0)) * 4 + int(candidate.get("hp", 0)) + int(candidate.get("defense", 0)) * 8
		if score > best_score:
			best_score = score
			best_index = i
	if best_index < 0:
		notice = "Belum ada gear " + slot + " di tas."
		return
	var previous: Dictionary = equipped_gear.get(slot, {})
	if not previous.is_empty():
		gear_bag.append(previous)
	equipped_gear[slot] = gear_bag[best_index]
	gear_bag.remove_at(best_index)
	player_hp = mini(player_hp, _max_player_hp())
	notice = str(equipped_gear[slot].get("name", slot)) + " berhasil dipasang."
	_save_player_data()

func _use_health_potion() -> void:
	var count := int(inventory.get("health_potion", 0))
	if count <= 0:
		notice = "Tidak ada Health Potion. Cari dari monster yang dikalahkan."
		return
	if player_hp >= _max_player_hp():
		notice = "HP masih penuh; simpan potion untuk nanti."
		return
	inventory["health_potion"] = count - 1
	var restored := mini(55, _max_player_hp() - player_hp)
	player_hp += restored
	_spawn_vfx("impact", player_pos, Color(0.25, 1.0, 0.58), 0.65, 1.2)
	notice = "Health Potion digunakan: +%d HP." % restored
	_save_player_data()

func _upgrade_equipment() -> void:
	var cost_coins := 40 + equipment_level * 35
	var cost_essence := 2 + equipment_level
	if coins < cost_coins or int(inventory.get("dark_essence", 0)) < cost_essence:
		notice = "Butuh %d koin dan %d Dark Essence untuk upgrade." % [cost_coins, cost_essence]
		return
	coins -= cost_coins
	inventory["dark_essence"] = int(inventory.get("dark_essence", 0)) - cost_essence
	equipment_level += 1
	equipment_attack += 5
	notice = "Equipment +%d, serangan bertambah 5." % equipment_level
	_save_player_data()

func _update_summon(delta: float) -> void:
	if player_level < 10:
		return
	summon_phase = fposmod(summon_phase + delta * 2.0, TAU)
	summon_cooldown = maxf(0.0, summon_cooldown - delta)
	if summon_cooldown > 0.0:
		return
	var target := -1
	var nearest := 280.0
	for i in range(enemies.size()):
		if not enemies[i].alive:
			continue
		var distance: float = player_pos.distance_to(enemies[i].pos)
		if distance < nearest:
			nearest = distance
			target = i
	if target < 0:
		return
	summon_cooldown = 1.8
	var victim: Vector2 = enemies[target].pos
	var damage := 18 + (8 if specialization == 3 else 0) + (4 if specialization == 5 else 0)
	enemies[target].hp = int(enemies[target].hp) - damage
	_spawn_vfx("impact", victim, Color(0.36, 0.72, 1.0), 0.45, 0.85)
	if int(enemies[target].hp) <= 0:
		enemies[target].alive = false
		enemies[target].respawn = 8.0
		coins += rng.randi_range(4, 12)
		player_xp += 25
		var kind := ["slime_core", "herb", "dark_essence"][rng.randi_range(0, 2)]
		loot_drops.append({"pos": victim, "kind": kind, "life": 45.0, "bob": rng.randf_range(0.0, TAU)})
		_check_level_up()
		_save_player_data()
	else:
		notice = "Wraith menyerang: %d damage." % damage

func _draw_summon(center: Vector2) -> void:
	var p := center + Vector2(cos(summon_phase) * 38.0, sin(summon_phase * 0.8) * 12.0 - 38.0)
	draw_circle(p + Vector2(0, 8), 24.0, Color(0.22, 0.55, 0.95, 0.16))
	draw_arc(p + Vector2(0, 5), 24.0, 0.0, TAU, 32, Color(0.52, 0.78, 1.0, 0.65), 2.0)
	if summon_texture != null:
		draw_texture_rect(summon_texture, Rect2(p - Vector2(34, 66), Vector2(68, 82)), false)
	else:
		draw_circle(p, 13.0, Color(0.25, 0.65, 0.95))

func _facing_vector() -> Vector2:
	match hero_facing:
		1:
			return Vector2(-1.0, 1.0).normalized()
		2:
			return Vector2(1.0, -1.0).normalized()
		3:
			return Vector2(-1.0, -1.0).normalized()
		_:
			return Vector2(1.0, 1.0).normalized()

func _check_level_up() -> void:
	while player_xp >= xp_to_next:
		player_xp -= xp_to_next
		player_level += 1
		xp_to_next = int(float(xp_to_next) * 1.35)
		player_hp = _max_player_hp()
		notice = "LEVEL UP! Sekarang level %d." % player_level

func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	var center := viewport_size * 0.5
	_draw_world(center, viewport_size)
	for drop in loot_drops:
			var p: Vector2 = center + _iso(drop.pos - player_pos) + Vector2(0, -10 + sin(Time.get_ticks_msec() * 0.004 + float(drop.bob)) * 3.0)
			var item_texture: Texture2D = essence_texture if drop.kind == "dark_essence" or drop.kind == "abyss_seal" else coin_texture
			var loot_color := Color(0.72, 0.48, 1.0)
			var loot_label := str(drop.kind).replace("_", " ").to_upper()
			if drop.kind == "herb" or drop.kind == "health_potion":
				item_texture = health_potion_texture
				loot_color = Color(0.35, 1.0, 0.58) if drop.kind == "herb" else Color(1.0, 0.32, 0.42)
			elif drop.kind == "gear":
				item_texture = sword_texture
				var gear: Dictionary = drop.get("gear", {})
				var rarity := str(gear.get("rarity", "Common"))
				loot_label = str(gear.get("name", "GEAR")).to_upper()
				match rarity:
					"Rare": loot_color = Color(0.28, 0.66, 1.0)
					"Epic": loot_color = Color(0.78, 0.38, 1.0)
					"Legendary": loot_color = Color(1.0, 0.72, 0.22)
			elif drop.kind == "abyss_seal":
				loot_color = Color(1.0, 0.28, 0.48)
			var pulse := 0.78 + 0.22 * sin(Time.get_ticks_msec() * 0.006 + float(drop.bob))
			draw_line(p + Vector2(0, 20), p + Vector2(0, -34 - pulse * 12.0), Color(loot_color.r, loot_color.g, loot_color.b, 0.22 + pulse * 0.18), 2.0, true)
			draw_circle(p, 17.0 * pulse, Color(loot_color.r, loot_color.g, loot_color.b, 0.16))
			draw_arc(p, 12.0 + pulse * 3.0, 0.0, TAU, 24, loot_color, 1.5, true)
			if item_texture != null:
				draw_texture_rect(item_texture, Rect2(p - Vector2(13, 17), Vector2(26, 30)), false, loot_color.lightened(0.25))
			else:
				draw_circle(p, 7.0, loot_color)
			if drop.kind == "gear" or drop.kind == "abyss_seal":
				draw_string(ThemeDB.fallback_font, p + Vector2(-62, -30), loot_label, HORIZONTAL_ALIGNMENT_CENTER, 124, 9, loot_color)
	for projectile in enemy_projectiles:
		var projectile_pos: Vector2 = center + _iso(projectile.pos - player_pos)
		var projectile_tint: Color = projectile.tint
		var projectile_direction: Vector2 = _iso(projectile.get("vel", Vector2.RIGHT)).normalized()
		var projectile_length := 18.0 if dungeon_active else 13.0
		var tail := projectile_pos - projectile_direction * projectile_length
		var tip := projectile_pos + projectile_direction * 5.0
		var pulse := 0.78 + 0.22 * sin(Time.get_ticks_msec() * 0.018 + projectile.pos.x * 0.03)
		draw_line(tail, tip, Color(projectile_tint.r, projectile_tint.g, projectile_tint.b, 0.68), 5.0, true)
		draw_circle(projectile_pos, 10.0 * pulse, Color(projectile_tint.r, projectile_tint.g, projectile_tint.b, 0.20))
		draw_arc(projectile_pos, 7.0 + pulse * 2.0, 0.0, TAU, 20, Color(1.0, 0.82, 1.0, 0.72), 1.4, true)
		draw_circle(projectile_pos, 4.5, projectile_tint)
	for enemy in enemies:
		if enemy.alive:
			_draw_slime(center + _iso(enemy.pos - player_pos), enemy)
	_draw_player(center)
	if player_level >= 10:
		_draw_summon(center)
	_draw_vfx(center)
	_draw_hud(viewport_size)

func _iso(point: Vector2) -> Vector2:
	return Vector2((point.x - point.y) * 0.5, (point.x + point.y) * 0.25)

func _draw_world(center: Vector2, viewport_size: Vector2) -> void:
	var offset := Vector2(fposmod(player_pos.x, TILE_W), fposmod(player_pos.y, TILE_H))
	for x in range(-22, 23):
		for y in range(-22, 23):
			var p := center + Vector2((x - y) * TILE_W * 0.5, (x + y) * TILE_H * 0.5) - _iso(offset)
			if p.x < -TILE_W or p.x > viewport_size.x + TILE_W or p.y < -TILE_H or p.y > viewport_size.y + TILE_H:
				continue
			var points := PackedVector2Array([p + Vector2(0, -24), p + Vector2(48, 0), p + Vector2(0, 24), p + Vector2(-48, 0)])
			if dungeon_active and dungeon_floor_texture != null:
				var tile_texture: Texture2D = dungeon_floor_texture
				var tile_seed := abs((x * 17 + y * 31) % 13)
				if tile_seed == 0:
					tile_texture = dungeon_rune_texture
				elif tile_seed == 3:
					tile_texture = dungeon_cracked_texture
				draw_texture_rect(tile_texture, Rect2(p - Vector2(48, 24), Vector2(96, 48)), false)
				continue
			var variation := float((x + y) & 1) * 0.025
			var floor_color := Color(0.075, 0.045 + variation, 0.105) if dungeon_active else Color(0.055, 0.16 + variation, 0.105)
			draw_colored_polygon(points, floor_color)
			var edge_color := Color(0.30, 0.12, 0.38, 0.55) if dungeon_active else Color(0.16, 0.28, 0.19, 0.55)
			draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), edge_color, 1.0)
	# Regional landmarks: each biome now renders its own imported props in-world.
	if not dungeon_active:
		var regional_props: Array[Dictionary] = []
		if player_pos.x < -520.0:
			regional_props = [
				{"pos": Vector2(-720, -180), "texture": broken_fence_texture, "size": Vector2(150, 86)},
				{"pos": Vector2(-850, 120), "texture": dead_tree_texture, "size": Vector2(112, 148)},
				{"pos": Vector2(-650, 210), "texture": altar_texture, "size": Vector2(92, 108)},
				{"pos": Vector2(-920, -120), "texture": lantern_texture, "size": Vector2(52, 74)}
			]
		elif player_pos.x < -180.0:
			regional_props = [
				{"pos": Vector2(-360, -160), "texture": kingdom_banner_texture, "size": Vector2(76, 126)},
				{"pos": Vector2(-460, 130), "texture": dead_tree_texture, "size": Vector2(100, 132)},
				{"pos": Vector2(-300, 210), "texture": fountain_texture, "size": Vector2(108, 112)},
				{"pos": Vector2(-520, -230), "texture": altar_texture, "size": Vector2(82, 96)}
			]
		elif player_pos.x > 520.0:
			regional_props = [
				{"pos": Vector2(700, -150), "texture": bone_pillar_texture, "size": Vector2(82, 142)},
				{"pos": Vector2(850, 120), "texture": lava_vent_texture, "size": Vector2(112, 86)},
				{"pos": Vector2(640, 230), "texture": crystal_texture, "size": Vector2(92, 120)},
				{"pos": Vector2(920, -210), "texture": brazier_texture, "size": Vector2(76, 112)}
			]
		elif player_pos.x > 180.0:
			regional_props = [
				{"pos": Vector2(300, -180), "texture": blackroot_texture, "size": Vector2(112, 148)},
				{"pos": Vector2(470, 180), "texture": lantern_texture, "size": Vector2(58, 82)},
				{"pos": Vector2(220, 210), "texture": altar_texture, "size": Vector2(90, 108)}
			]
		else:
			regional_props = [
				{"pos": Vector2(300, -180), "texture": blackroot_texture, "size": Vector2(92, 126)},
				{"pos": Vector2(-120, 180), "texture": fountain_texture, "size": Vector2(100, 106)},
				{"pos": Vector2(120, -220), "texture": lantern_texture, "size": Vector2(54, 78)}
			]
		for prop in regional_props:
			var prop_texture: Texture2D = prop.texture
			if prop_texture != null:
				var prop_pos: Vector2 = center + _iso(prop.pos - player_pos)
				if prop_pos.distance_to(center) < 760.0:
					var prop_size: Vector2 = prop.size
					draw_texture_rect(prop_texture, Rect2(prop_pos - Vector2(prop_size.x * 0.5, prop_size.y - 8.0), prop_size), false)
	# Imported environment art: pillars, braziers, ruins and the sealed gate.
	if dungeon_active:
		var pillars := [Vector2(-300, -220), Vector2(300, -220), Vector2(-300, 220), Vector2(300, 220), Vector2(-460, 0), Vector2(460, 0)]
		for world_pos in pillars:
			var screen_pos := center + _iso(world_pos - player_pos)
			if screen_pos.distance_to(center) < 760.0:
				draw_texture_rect(dungeon_pillar_texture, Rect2(screen_pos - Vector2(42, 110), Vector2(84, 126)), false)
		var braziers := [Vector2(-190, -310), Vector2(190, -310), Vector2(-190, 310), Vector2(190, 310)]
		for world_pos in braziers:
			var screen_pos := center + _iso(world_pos - player_pos)
			if screen_pos.distance_to(center) < 760.0:
				draw_texture_rect(dungeon_brazier_texture, Rect2(screen_pos - Vector2(32, 82), Vector2(64, 82)), false)
		var ruins := [Vector2(-390, -100), Vector2(390, 100), Vector2(-360, 170), Vector2(350, -170)]
		for world_pos in ruins:
			var screen_pos := center + _iso(world_pos - player_pos)
			if screen_pos.distance_to(center) < 760.0:
				draw_texture_rect(dungeon_ruins_texture, Rect2(screen_pos - Vector2(52, 64), Vector2(104, 75)), false)
		var chest_positions := [Vector2(-250, 70), Vector2(250, -70)]
		for world_pos in chest_positions:
			var chest_screen := center + _iso(world_pos - player_pos)
			if chest_screen.distance_to(center) < 760.0:
				draw_texture_rect(dungeon_chest_texture, Rect2(chest_screen - Vector2(38, 42), Vector2(76, 58)), false)
		var obelisk_positions := [Vector2(-420, -250), Vector2(420, -250), Vector2(-420, 250), Vector2(420, 250)]
		for world_pos in obelisk_positions:
			var obelisk_screen := center + _iso(world_pos - player_pos)
			if obelisk_screen.distance_to(center) < 760.0:
				draw_texture_rect(obelisk_texture, Rect2(obelisk_screen - Vector2(30, 70), Vector2(60, 98)), false)
		var bone_positions := [Vector2(-340, 60), Vector2(340, -60), Vector2(0, 330)]
		for world_pos in bone_positions:
			var bone_screen := center + _iso(world_pos - player_pos)
			if bone_screen.distance_to(center) < 760.0:
				draw_texture_rect(bone_pile_texture, Rect2(bone_screen - Vector2(38, 26), Vector2(76, 52)), false)
		var arch_screen := center + _iso(Vector2(0, -420) - player_pos)
		if arch_screen.distance_to(center) < 760.0:
			draw_texture_rect(ruined_arch_texture, Rect2(arch_screen - Vector2(90, 82), Vector2(180, 164)), false)
		var gate_pos := center + _iso(Vector2(0, -420) - player_pos)
		if gate_pos.distance_to(center) < 760.0:
			draw_texture_rect(dungeon_gate_texture, Rect2(gate_pos - Vector2(88, 190), Vector2(176, 198)), false)
		return
	for i in range(18):
		var world := Vector2(float((i * 173) % 1100 - 550), float((i * 97) % 600 - 300))
		var p := center + _iso(world - player_pos)
		if p.distance_to(center) > 760.0:
			continue
		draw_circle(p + Vector2(0, 7), 19.0, Color(0.015, 0.035, 0.025, 0.62))
		if tree_texture != null:
			var tree_scale := 0.78 + float(i % 4) * 0.12
			var tree_size := Vector2(82.0, 112.0) * tree_scale
			draw_texture_rect(tree_texture, Rect2(p - Vector2(tree_size.x * 0.5, tree_size.y - 8.0), tree_size), i % 2 == 0)
		else:
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -42), p + Vector2(20, -8), p, p + Vector2(-20, -8)]), Color(0.08, 0.22, 0.12))
	# Region-specific set dressing: forest boulders and cemetery markers.
	if player_pos.x < -420.0 and gravestone_texture != null:
		for i in range(10):
			var grave_world := Vector2(-690.0 + float((i * 139) % 420), float((i * 83) % 360 - 180))
			var grave_screen := center + _iso(grave_world - player_pos)
			if grave_screen.distance_to(center) < 760.0:
				draw_texture_rect(gravestone_texture, Rect2(grave_screen - Vector2(25, 66), Vector2(50, 72)), false)
	elif forest_rock_texture != null:
		for i in range(9):
			var rock_world := Vector2(float((i * 197) % 980 - 490), float((i * 127) % 520 - 260))
			var rock_screen := center + _iso(rock_world - player_pos)
			if rock_screen.distance_to(center) < 760.0:
				draw_texture_rect(forest_rock_texture, Rect2(rock_screen - Vector2(32, 28), Vector2(64, 46)), false)

func _draw_player(center: Vector2) -> void:
	_draw_ellipse(center + Vector2(0, 12), Vector2(24, 9), Color(0.015, 0.01, 0.025, 0.68))
	# Draw the selected illustrated hero atlas when it is installed in the project.
	if hero_atlas != null:
		var source := Rect2(Vector2((hero_facing % 2) * 80, int(hero_facing / 2) * 92), Vector2(80, 92))
		var destination := Rect2(center + Vector2(-66, -142), Vector2(132, 154))
		if hit_flash > 0.0:
			draw_texture_rect_region(hero_atlas, destination, source, Color(1.0, 0.58, 0.62, 1.0))
		else:
			draw_texture_rect_region(hero_atlas, destination, source)
	else:
		# Safe fallback until the atlas file is added to res://assets/characters/.
		var body_color := Color(0.48, 0.27, 0.78) if hit_flash <= 0.0 else Color(1.0, 0.25, 0.25)
		draw_colored_polygon(PackedVector2Array([center + Vector2(0, -31), center + Vector2(17, -5), center + Vector2(0, 19), center + Vector2(-17, -5)]), body_color)
		draw_circle(center + Vector2(0, -27), 9.0, Color(0.86, 0.72, 0.59))
	# Necromantic foot aura and a readable hit/attack cue.
	draw_arc(center + Vector2(0, 3), 26.0, 0.0, TAU, 40, Color(0.55, 0.2, 0.85, 0.32), 2.0)
	if attack_flash > 0.0:
		draw_arc(center + Vector2(0, -5), 61.0, -1.0, 1.0, 24, Color(0.78, 0.65, 1.0, 0.9), 5.0)

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)

func _draw_slime(screen_pos: Vector2, enemy: Dictionary) -> void:
	var bob_offset := sin(float(enemy.bob)) * 3.5
	var p := screen_pos + Vector2(0, bob_offset)
	var kind := str(enemy.get("kind", "slime"))
	# Telegraph a close-range strike before it lands, so mobile players can react.
	var attack_warning := float(enemy.get("attack_cd", 1.0))
	var warning_distance := player_pos.distance_to(enemy.pos)
	var enemy_is_ranged := kind == "wraith" or kind == "ashen_wyvern" or kind == "void_stalker" or kind == "grave_marshal" or kind == "dungeon_boss"
	var warning_pulse := 0.72 + 0.28 * sin(Time.get_ticks_msec() * 0.025)
	if warning_distance <= 58.0 and bool(enemy.get("windup_active", false)):
		var melee_warning := Color(1.0, 0.12, 0.22, 0.38 + warning_pulse * 0.48)
		var windup_progress := clampf(1.0 - float(enemy.get("windup", 0.0)) / 0.28, 0.0, 1.0)
		var warning_center := p + Vector2(0, 12)
		draw_arc(warning_center, 33.0, 0.0, TAU, 40, Color(0.32, 0.025, 0.045, 0.72), 4.0, true)
		draw_arc(warning_center, 33.0, -PI * 0.5, -PI * 0.5 + TAU * windup_progress, 40, melee_warning, 4.5, true)
		draw_line(p + Vector2(-18, 15), p + Vector2(18, 15), melee_warning, 2.0, true)
	elif warning_distance <= 58.0 and attack_warning <= 0.32:
		draw_arc(p + Vector2(0, 12), 29.0 + warning_pulse * 4.0, 0.0, TAU, 36, Color(1.0, 0.16, 0.24, 0.35 + warning_pulse * 0.5), 3.0, true)
		draw_line(p + Vector2(-18, 15), p + Vector2(18, 15), Color(1.0, 0.22, 0.28, 0.45 + warning_pulse * 0.4), 2.0, true)
	elif kind == "dungeon_boss" and int(enemy.get("phase", 1)) >= 2 and int(enemy.get("attack_pattern", 0)) % 2 == 1 and warning_distance <= 320.0 and warning_distance > 70.0 and attack_warning <= 0.42:
		var radial_color := Color(1.0, 0.18, 0.34, 0.22 + warning_pulse * 0.36)
		draw_arc(p + Vector2(0, 8), 48.0 + warning_pulse * 15.0, 0.0, TAU, 48, radial_color, 4.0, true)
		draw_arc(p + Vector2(0, 8), 76.0 + warning_pulse * 22.0, 0.0, TAU, 48, radial_color * Color(1.0, 1.0, 1.0, 0.65), 2.0, true)
	elif enemy_is_ranged and warning_distance <= (320.0 if kind == "dungeon_boss" else 360.0) and warning_distance > 70.0 and attack_warning <= 0.38:
		var player_screen := get_viewport_rect().size * 0.5
		var aim_color := Color(1.0, 0.2, 0.38, 0.24 + warning_pulse * 0.38) if kind == "dungeon_boss" else (Color(0.68, 0.34, 1.0, 0.2 + warning_pulse * 0.35))
		draw_line(p + Vector2(0, -12), player_screen, aim_color, 2.0, true)
		draw_arc(player_screen, 17.0 + warning_pulse * 5.0, 0.0, TAU, 24, aim_color, 2.0, true)
	_draw_ellipse(p + Vector2(0, 12), Vector2(25, 8), Color(0.01, 0.025, 0.02, 0.58))
	var character_texture: Texture2D = null
	var sprite_size := Vector2(76, 92)
	if kind == "dungeon_boss":
		character_texture = boss_texture
		sprite_size = Vector2(156, 168)
	elif kind == "skeleton":
		character_texture = skeleton_texture
		sprite_size = Vector2(76, 92)
	elif kind == "wraith":
		character_texture = wraith_texture
		sprite_size = Vector2(84, 102)
	elif kind == "brute":
		character_texture = brute_texture
		sprite_size = Vector2(104, 108)
	elif kind == "demon_hound":
		character_texture = hound_texture
		sprite_size = Vector2(104, 86)
	elif kind == "corrupted_knight":
		character_texture = knight_texture
		sprite_size = Vector2(86, 104)
	elif kind == "crypt_spider":
		character_texture = spider_texture
		sprite_size = Vector2(108, 82)
	elif kind == "ancient_treant":
		character_texture = treant_texture
		sprite_size = Vector2(104, 116)
	elif kind == "ashen_wyvern":
		character_texture = wyvern_texture
		sprite_size = Vector2(112, 118)
	elif kind == "grave_marshal":
		character_texture = grave_marshal_texture
		sprite_size = Vector2(88, 108)
	elif kind == "void_stalker":
		character_texture = void_stalker_texture
		sprite_size = Vector2(84, 112)
	elif kind == "moss_titan":
		character_texture = moss_titan_texture
		sprite_size = Vector2(116, 124)
	elif kind == "slime":
		character_texture = slime_texture
		sprite_size = Vector2(96, 86)
	if character_texture != null:
		if kind == "dungeon_boss":
			draw_circle(p + Vector2(0, -35), 76.0, Color(0.48, 0.08, 0.72, 0.16))
		var sprite_rect := Rect2(p - Vector2(sprite_size.x * 0.5, sprite_size.y - 12.0), sprite_size)
		var enemy_modulate := Color(1.8, 1.45, 1.8, 1.0) if float(enemy.get("hit_flash", 0.0)) > 0.0 else Color.WHITE
		if kind == "ashen_wyvern" and character_texture == wyvern_texture:
			var frame := int(Time.get_ticks_msec() / 240) % 4
			draw_texture_rect_region(character_texture, sprite_rect, Rect2(frame * 128, 0, 128, 128), enemy_modulate, false, false)
		else:
			draw_texture_rect(character_texture, sprite_rect, false, enemy_modulate)
	else:
		draw_circle(p + Vector2(0, -26), 26.0, Color(0.35, 0.035, 0.48, 0.25))
	var hp_ratio := clampf(float(enemy.hp) / float(enemy.max_hp), 0.0, 1.0)
	var boss := kind == "dungeon_boss"
	var bar_width := 104.0 if boss else 44.0
	var bar_pos := p + Vector2(-bar_width * 0.5, -88 if boss else -50)
	draw_rect(Rect2(bar_pos, Vector2(bar_width, 7 if boss else 5)), Color(0.035, 0.018, 0.035, 0.9))
	draw_rect(Rect2(bar_pos, Vector2(bar_width * hp_ratio, 7 if boss else 5)), Color(0.92, 0.12, 0.35) if boss else Color(0.92, 0.25, 0.29))
	draw_rect(Rect2(bar_pos, Vector2(bar_width, 7 if boss else 5)), Color(0.95, 0.78, 0.9, 0.5), false, 1.0)
	if boss:
		var boss_ratio := float(enemy.hp) / float(enemy.max_hp)
		var phase_label := "PHASE III" if boss_ratio <= 0.30 else ("PHASE II" if boss_ratio <= 0.65 else "PHASE I")
		draw_string(ThemeDB.fallback_font, bar_pos + Vector2(4, -8), "ABYSS KING  |  " + phase_label, HORIZONTAL_ALIGNMENT_LEFT, 150, 11, Color(0.95, 0.72, 1.0))


func _update_loot(delta: float) -> void:
	for i in range(loot_drops.size() - 1, -1, -1):
		loot_drops[i].life = float(loot_drops[i].life) - delta
		if float(loot_drops[i].life) <= 0.0:
			loot_drops.remove_at(i)

func _collect_nearby_loot() -> void:
	var collected := 0
	for i in range(loot_drops.size() - 1, -1, -1):
		if player_pos.distance_to(loot_drops[i].pos) <= 96.0:
			var kind: String = str(loot_drops[i].kind)
			if kind == "gear":
				var dropped_gear: Dictionary = loot_drops[i].get("gear", {})
				if not dropped_gear.is_empty():
					gear_bag.append(dropped_gear)
					collected += 1
			elif inventory.has(kind):
				inventory[kind] = int(inventory.get(kind, 0)) + 1
				collected += 1
			else:
				continue
			loot_drops.remove_at(i)
	if collected > 0:
		notice = "%d material diambil. Material tersimpan di tas." % collected
		_save_player_data()
	else:
		notice = "Dekati cahaya loot lalu tekan E untuk mengambil."

func _save_player_data() -> void:
	var config := ConfigFile.new()
	# Save a safe overworld checkpoint; never persist a temporary dungeon position.
	var checkpoint := player_pos
	if dungeon_active:
		checkpoint = Vector2(650.0, 0.0)
	config.set_value("player", "world_x", checkpoint.x)
	config.set_value("player", "world_y", checkpoint.y)
	config.set_value("player", "hp", player_hp)
	config.set_value("player", "level", player_level)
	config.set_value("player", "xp", player_xp)
	config.set_value("player", "xp_to_next", xp_to_next)
	config.set_value("player", "coins", coins)
	config.set_value("player", "specialization", specialization)
	config.set_value("player", "equipment_level", equipment_level)
	config.set_value("player", "equipment_attack", equipment_attack)
	config.set_value("player", "equipped_gear", equipped_gear)
	config.set_value("player", "gear_bag", gear_bag)
	config.set_value("player", "inventory", inventory)
	config.set_value("progress", "dungeon_boss_defeated", dungeon_boss_defeated)
	config.save("user://shadow_lord_player.cfg")

func _load_player_data() -> void:
	var config := ConfigFile.new()
	if config.load("user://shadow_lord_player.cfg") != OK:
		return
	dungeon_boss_defeated = bool(config.get_value("progress", "dungeon_boss_defeated", false))
	var saved_x := float(config.get_value("player", "world_x", 0.0))
	var saved_y := float(config.get_value("player", "world_y", 0.0))
	var world_bound := float(WORLD_RADIUS) * TILE_W * 0.5
	player_pos = Vector2(clampf(saved_x, -world_bound, world_bound), clampf(saved_y, -world_bound * 0.5, world_bound * 0.5))
	player_level = maxi(1, int(config.get_value("player", "level", 1)))
	player_xp = maxi(0, int(config.get_value("player", "xp", 0)))
	xp_to_next = maxi(100, int(config.get_value("player", "xp_to_next", 100)))
	coins = maxi(0, int(config.get_value("player", "coins", 0)))
	specialization = clampi(int(config.get_value("player", "specialization", 0)), 0, 6)
	equipment_level = maxi(0, int(config.get_value("player", "equipment_level", 0)))
	equipment_attack = maxi(0, int(config.get_value("player", "equipment_attack", equipment_level * 5)))
	var saved_equipment: Variant = config.get_value("player", "equipped_gear", equipped_gear)
	if saved_equipment is Dictionary:
		for slot in equipped_gear.keys():
			var saved_item: Variant = saved_equipment.get(slot, {})
			if saved_item is Dictionary:
				equipped_gear[slot] = saved_item
	var saved_gear_bag: Variant = config.get_value("player", "gear_bag", [])
	if saved_gear_bag is Array:
		gear_bag.clear()
		for saved_item in saved_gear_bag:
			if saved_item is Dictionary:
				gear_bag.append(saved_item)
	var saved_inventory: Variant = config.get_value("player", "inventory", inventory)
	if saved_inventory is Dictionary:
		for key in inventory:
			inventory[key] = maxi(0, int(saved_inventory.get(key, 0)))
	player_hp = clampi(int(config.get_value("player", "hp", PLAYER_MAX_HP)), 1, _max_player_hp())

func _handle_player_defeat() -> void:
	# Defeat always returns the player to the safe overworld checkpoint.
	player_hp = _max_player_hp()
	dungeon_active = false
	player_pos = Vector2(650.0, 0.0)
	enemy_projectiles.clear()
	enemies.clear()
	_spawn_initial_enemies()
	player_invulnerable = 1.0
	coins = maxi(0, coins - 10)
	_save_player_data()
	notice = "Kamu tumbang! Kembali ke Hutan Berbisik. 10 koin hilang."

func _break_combo() -> void:
	if combo_count >= 5:
		_spawn_combat_text("COMBO BROKEN", player_pos + Vector2(0, -34), Color(1.0, 0.3, 0.34))
	combo_count = 0
	combo_timer = 0.0

func _combo_damage_bonus() -> float:
	return float(mini(20, int(combo_count / 5) * 2)) / 100.0 + (0.5 if combo_count > 0 and combo_count % 25 == 0 else 0.0)

func _register_combat_hit(pos: Vector2) -> void:
	combo_count = mini(combo_count + 1, 999)
	combo_timer = 4.5
	if combo_count >= 2 and combo_count % 5 == 0:
		_spawn_combat_text("COMBO x%d" % combo_count, pos + Vector2(0, -28), Color(1.0, 0.76, 0.28))
		_spawn_vfx("impact", pos, Color(1.0, 0.66, 0.22), 0.38, 0.9)
	if combo_count > 0 and combo_count % 25 == 0:
		_spawn_combat_text("SOUL CRITICAL!", pos + Vector2(0, -54), Color(1.0, 0.24, 0.38))
		_spawn_vfx("impact", pos, Color(1.0, 0.18, 0.38), 0.55, 1.55)

func _spawn_combat_text(label: String, pos: Vector2, tint: Color) -> void:
	vfx.append({"kind": "number", "text": label, "pos": pos, "vel": Vector2(0.0, -34.0),
		"life": 0.82, "max_life": 0.82, "size": 1.0, "tint": tint, "angle": 0.0})

func _spawn_vfx(kind: String, pos: Vector2, tint: Color, duration: float, power: float, direction: Vector2 = Vector2.RIGHT) -> void:
	var count := 18 if kind == "death" else (10 if kind == "impact" else 6)
	for i in range(count):
		var angle := TAU * float(i) / float(count) + rng.randf_range(-0.22, 0.22)
		var speed := rng.randf_range(55.0, 180.0) * power
		vfx.append({"kind": kind, "pos": pos, "vel": Vector2(cos(angle), sin(angle)) * speed,
			"life": duration * rng.randf_range(0.65, 1.0), "max_life": duration,
			"size": rng.randf_range(2.0, 5.5) * power, "tint": tint, "angle": direction.angle()})

func _update_vfx(delta: float) -> void:
	for i in range(vfx.size() - 1, -1, -1):
		var fx: Dictionary = vfx[i]
		fx.life = float(fx.life) - delta
		fx.pos = fx.pos + fx.vel * delta
		fx.vel = fx.vel * (1.0 - delta * 2.4)
		vfx[i] = fx
		if float(fx.life) <= 0.0:
			vfx.remove_at(i)

func _draw_vfx(center: Vector2) -> void:
	for fx in vfx:
		var p := center + _iso(fx.pos - player_pos)
		var ratio := clampf(float(fx.life) / float(fx.max_life), 0.0, 1.0)
		var tint: Color = fx.tint
		tint.a = ratio
		var kind: String = fx.kind
		if kind == "number":
			var label := str(fx.get("text", ""))
			var number_color := Color(tint.r, tint.g, tint.b, ratio)
			draw_string(ThemeDB.fallback_font, p + Vector2(0, -8), label, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 18, Color(0.04, 0.025, 0.06, ratio * 0.85))
			draw_string(ThemeDB.fallback_font, p + Vector2(0, -10), label, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 18, number_color)
		elif kind == "slash":
			var slash_angle := float(fx.get("angle", 0.0))
			if slash_texture != null:
				draw_set_transform(p, slash_angle, Vector2.ONE)
				draw_texture_rect(slash_texture, Rect2(Vector2(-54, -36), Vector2(108, 72)), false, Color(1.0, 1.0, 1.0, ratio))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_arc(p, 48.0 * (1.2 - ratio * 0.2), slash_angle - 1.15, slash_angle + 1.15, 28, tint, 7.0 * ratio, true)
			draw_arc(p, 38.0, slash_angle - 0.92, slash_angle + 0.92, 22, Color(1.0, 0.88, 1.0, ratio * 0.9), 2.0, true)
		elif kind == "impact":
			var impact_radius := 12.0 + (1.0 - ratio) * 46.0
			draw_arc(p, impact_radius, 0.0, TAU, 32, Color(tint.r, tint.g, tint.b, ratio * 0.9), 3.2 * ratio + 0.5, true)
			draw_circle(p, impact_radius * 0.34, Color(tint.r, tint.g, tint.b, ratio * 0.14))
			for ray in range(8):
				var ray_angle := TAU * float(ray) / 8.0
				var ray_start := p + Vector2(cos(ray_angle), sin(ray_angle)) * impact_radius * 0.55
				var ray_end := p + Vector2(cos(ray_angle), sin(ray_angle)) * (impact_radius + 9.0)
				draw_line(ray_start, ray_end, Color(1.0, 0.88, 1.0, ratio * 0.8), 2.0 * ratio, true)
		elif kind == "death":
			if burst_texture != null:
				var burst_size := 52.0 + (1.0 - ratio) * 48.0
				draw_texture_rect(burst_texture, Rect2(p - Vector2(burst_size * 0.5, burst_size * 0.5), Vector2(burst_size, burst_size)), false, Color(1.0, 1.0, 1.0, ratio * 0.72))
			draw_circle(p, 13.0 * (1.0 - ratio) + 2.0, Color(tint.r, tint.g, tint.b, ratio * 0.18))
			draw_arc(p, 24.0 + (1.0 - ratio) * 34.0, 0.0, TAU, 36, tint, 2.2 * ratio, true)
			draw_circle(p, 3.0 * ratio + 1.0, Color(0.9, 0.72, 1.0, ratio))
		else:
			draw_circle(p, float(fx.size) * ratio + 1.0, Color(0.88, 0.72, 1.0, ratio))
			draw_line(p, p - fx.vel.normalized() * 10.0, tint, 2.0 * ratio, true)

func _current_region() -> String:
	if player_pos.x < -520.0:
		return "CURSED CEMETERY"
	if player_pos.x < -180.0:
		return "FORGOTTEN RUINS"
	if player_pos.x > 520.0:
		return "ABYSS FRONTIER"
	if player_pos.x > 180.0:
		return "WHISPERING FOREST: DEEP"
	return "WHISPERING FOREST"

func _draw_hud(viewport_size: Vector2) -> void:
	var player_hp_ratio := float(player_hp) / maxf(1.0, float(_max_player_hp()))
	if player_hp_ratio <= 0.25:
		var danger_pulse := 0.22 + 0.18 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012))
		var danger_color := Color(0.95, 0.08, 0.16, danger_pulse)
		draw_rect(Rect2(0, 0, viewport_size.x, 7), danger_color)
		draw_rect(Rect2(0, viewport_size.y - 7, viewport_size.x, 7), danger_color)
		draw_rect(Rect2(0, 0, 7, viewport_size.y), danger_color)
		draw_rect(Rect2(viewport_size.x - 7, 0, 7, viewport_size.y), danger_color)
		draw_string(ThemeDB.fallback_font, Vector2(viewport_size.x * 0.5 - 74, viewport_size.y - 58), "BAHAYA! HP KRITIS", HORIZONTAL_ALIGNMENT_CENTER, 148, 14, Color(1.0, 0.42, 0.48, 0.8 + danger_pulse * 0.5))
	if not dungeon_active:
		var center := viewport_size * 0.5
		var gate_pos := center + _iso(Vector2(650.0, 0.0) - player_pos)
		draw_circle(gate_pos + Vector2(0, -22), 24.0, Color(0.32, 0.05, 0.48, 0.22))
		draw_arc(gate_pos + Vector2(0, -22), 22.0, 0.0, TAU, 36, Color(0.72, 0.28, 1.0, 0.9), 3.0)
		draw_string(ThemeDB.fallback_font, gate_pos + Vector2(-48, -54), "ABYSS GATE", HORIZONTAL_ALIGNMENT_LEFT, 100, 11, Color(0.85, 0.62, 1.0))
	draw_rect(Rect2(16, 16, 360, 116), Color(0.025, 0.02, 0.055, 0.92))
	draw_string(ThemeDB.fallback_font, Vector2(30, 42), "SHADOW LORD: ETERNAL KINGDOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.95, 0.82, 0.61))
	draw_string(ThemeDB.fallback_font, Vector2(30, 68), "LEVEL %d     HP %d/%d     %s" % [player_level, player_hp, _max_player_hp(), _specialization_name(specialization)], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.92, 0.83, 0.92))
	if combo_count >= 2:
		draw_string(ThemeDB.fallback_font, Vector2(266, 42), "COMBO x%d" % combo_count, HORIZONTAL_ALIGNMENT_LEFT, 92, 14, Color(1.0, 0.76, 0.32))
		draw_rect(Rect2(266, 49, 82.0 * combo_timer / 4.5, 4), Color(1.0, 0.62, 0.22, 0.9))
	draw_rect(Rect2(30, 78, 210, 8), Color(0.12, 0.08, 0.12))
	draw_rect(Rect2(30, 78, 210.0 * float(player_xp) / float(xp_to_next), 8), Color(0.56, 0.32, 0.86))
	draw_string(ThemeDB.fallback_font, Vector2(30, 106), "XP %d/%d     COINS %d     POTION %d" % [player_xp, xp_to_next, coins, int(inventory.get("health_potion", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.83, 0.79, 0.91))
	draw_rect(Rect2(16, viewport_size.y - 48, viewport_size.x - 32, 32), Color(0.025, 0.02, 0.055, 0.82))
	draw_string(ThemeDB.fallback_font, Vector2(28, viewport_size.y - 27), notice, HORIZONTAL_ALIGNMENT_LEFT, viewport_size.x - 56, 13, Color(0.88, 0.84, 0.93))
	if logo_texture != null:
		draw_texture_rect(logo_texture, Rect2(Vector2(viewport_size.x - 224, 14), Vector2(204, 102)), false)
	draw_string(ThemeDB.fallback_font, Vector2(viewport_size.x - 220, 132), "RUANG RAJA ABYSS" if dungeon_active else _current_region(), HORIZONTAL_ALIGNMENT_LEFT, 210, 13, Color(0.85, 0.75, 1.0))
	if dungeon_active:
		for enemy in enemies:
			if enemy.alive and str(enemy.get("kind", "")) == "dungeon_boss":
				var boss_ratio := clampf(float(enemy.hp) / maxf(1.0, float(enemy.max_hp)), 0.0, 1.0)
				var boss_phase := "PHASE III" if boss_ratio <= 0.30 else ("PHASE II" if boss_ratio <= 0.65 else "PHASE I")
				var boss_panel_width := minf(420.0, viewport_size.x - 36.0)
				var boss_panel := Rect2((viewport_size.x - boss_panel_width) * 0.5, 148.0, boss_panel_width, 48.0)
				draw_rect(boss_panel, Color(0.025, 0.008, 0.035, 0.9))
				draw_rect(boss_panel, Color(0.68, 0.16, 0.52, 0.85), false, 1.5)
				draw_string(ThemeDB.fallback_font, boss_panel.position + Vector2(12, 18), "ABYSS KING  •  " + boss_phase, HORIZONTAL_ALIGNMENT_LEFT, boss_panel_width - 24, 13, Color(1.0, 0.76, 0.9))
				draw_rect(Rect2(boss_panel.position + Vector2(12, 27), Vector2(boss_panel_width - 24, 9)), Color(0.13, 0.035, 0.09))
				draw_rect(Rect2(boss_panel.position + Vector2(12, 27), Vector2((boss_panel_width - 24) * boss_ratio, 9)), Color(0.88, 0.12, 0.36))
				draw_string(ThemeDB.fallback_font, boss_panel.position + Vector2(12, 44), "%d / %d HP" % [int(enemy.hp), int(enemy.max_hp)], HORIZONTAL_ALIGNMENT_LEFT, boss_panel_width - 24, 10, Color(0.9, 0.8, 0.88))
				break
	draw_string(ThemeDB.fallback_font, Vector2(30, 128), "BAG  CORE:%d  HERB:%d  ESSENCE:%d  SEAL:%d" % [inventory.slime_core, inventory.herb, inventory.dark_essence, inventory.abyss_seal], HORIZONTAL_ALIGNMENT_LEFT, 420, 12, Color(0.72, 0.68, 0.82))
	_draw_touch_controls(viewport_size)
	if pause_open:
		_draw_pause_panel(viewport_size)
	if bag_open:
		_draw_inventory_panel(viewport_size)
	if specialization_open:
		_draw_specialization_panel(viewport_size)

func _draw_pause_panel(viewport_size: Vector2) -> void:
	var panel_pos := viewport_size * 0.5 - Vector2(180.0, 130.0)
	var panel := Rect2(panel_pos, Vector2(360.0, 260.0))
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.004, 0.003, 0.012, 0.76))
	draw_rect(panel, Color(0.035, 0.025, 0.065, 0.99))
	draw_rect(panel, Color(0.68, 0.48, 0.88, 0.98), false, 2.0)
	draw_string(ThemeDB.fallback_font, panel_pos + Vector2(24.0, 42.0), "PERMAINAN DIJEDA", HORIZONTAL_ALIGNMENT_LEFT, 310, 22, Color(0.97, 0.84, 0.66))
	draw_string(ThemeDB.fallback_font, panel_pos + Vector2(24.0, 68.0), "Progres otomatis disimpan saat jeda", HORIZONTAL_ALIGNMENT_LEFT, 310, 13, Color(0.77, 0.72, 0.86))
	var actions := [["resume", "LANJUT"], ["save", "SIMPAN"], ["close", "TUTUP"]]
	for item in actions:
		var rect := _pause_action_rect(str(item[0]), viewport_size)
		draw_rect(rect, Color(0.18, 0.11, 0.27, 0.98))
		draw_rect(rect, Color(0.79, 0.62, 0.94, 0.9), false, 1.5)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(16.0, 29.0), str(item[1]), HORIZONTAL_ALIGNMENT_LEFT, 110, 15, Color(0.96, 0.9, 1.0))

func _draw_inventory_panel(viewport_size: Vector2) -> void:
	var panel_size := Vector2(380.0, 420.0)
	var panel := Rect2((viewport_size - panel_size) * 0.5, panel_size)
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.005, 0.004, 0.012, 0.62))
	draw_rect(panel, Color(0.035, 0.025, 0.065, 0.99))
	draw_rect(panel, Color(0.58, 0.39, 0.78, 0.95), false, 2.0)
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 34), "EQUIPMENT & INVENTORY", HORIZONTAL_ALIGNMENT_LEFT, 330, 20, Color(0.96, 0.83, 0.62))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 64), "Ketuk slot untuk memasang gear terbaik dari tas", HORIZONTAL_ALIGNMENT_LEFT, 340, 12, Color(0.75, 0.7, 0.84))
	var slots := ["weapon", "helmet", "armor", "boots", "ring"]
	for i in range(slots.size()):
		var slot: String = slots[i]
		var item: Dictionary = equipped_gear.get(slot, {})
		var row := Rect2(panel.position + Vector2(16, 82 + i * 43), Vector2(348, 37))
		draw_rect(row, Color(0.11, 0.075, 0.15, 0.98))
		draw_string(ThemeDB.fallback_font, row.position + Vector2(9, 15), slot.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 76, 11, Color(0.85, 0.72, 1.0))
		draw_string(ThemeDB.fallback_font, row.position + Vector2(88, 15), str(item.get("name", "Kosong")), HORIZONTAL_ALIGNMENT_LEFT, 145, 11, Color(0.94, 0.9, 1.0))
		var stats := "A%d H%d D%d" % [int(item.get("attack", 0)), int(item.get("hp", 0)), int(item.get("defense", 0))]
		draw_string(ThemeDB.fallback_font, row.position + Vector2(252, 15), stats, HORIZONTAL_ALIGNMENT_LEFT, 88, 11, Color(0.77, 0.9, 0.8))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 314), "GEAR TAS: %d | ATK +%d HP +%d DEF +%d" % [gear_bag.size(), _gear_stat_total("attack"), _gear_stat_total("hp"), _gear_stat_total("defense")], HORIZONTAL_ALIGNMENT_LEFT, 350, 11, Color(0.83, 0.77, 0.92))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 334), "Core %d | Herb %d | Essence %d | Potion %d" % [inventory.slime_core, inventory.herb, inventory.dark_essence, inventory.health_potion], HORIZONTAL_ALIGNMENT_LEFT, 350, 11, Color(0.72, 0.68, 0.82))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 356), "GEAR DI TAS (ketuk slot di atas untuk auto-equip)", HORIZONTAL_ALIGNMENT_LEFT, 340, 10, Color(0.75, 0.68, 0.88))
	for i in range(mini(2, gear_bag.size())):
		var bag_item: Dictionary = gear_bag[i]
		var rarity_color := Color(0.82, 0.82, 0.86)
		match str(bag_item.get("rarity", "Common")):
			"Rare": rarity_color = Color(0.35, 0.72, 1.0)
			"Epic": rarity_color = Color(0.78, 0.45, 1.0)
			"Legendary": rarity_color = Color(1.0, 0.72, 0.24)
		draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 375 + i * 15), "%s  %s  A%d H%d D%d" % [str(bag_item.get("rarity", "Common")), str(bag_item.get("name", "Gear")), int(bag_item.get("attack", 0)), int(bag_item.get("hp", 0)), int(bag_item.get("defense", 0))], HORIZONTAL_ALIGNMENT_LEFT, 174, 9, rarity_color)
	var upgrade_cost := 40 + equipment_level * 35
	var essence_cost := 2 + equipment_level
	var upgrade_button := _inventory_upgrade_rect(viewport_size)
	draw_rect(upgrade_button, Color(0.24, 0.12, 0.34, 0.98))
	draw_rect(upgrade_button, Color(0.85, 0.65, 1.0, 0.95), false, 1.5)
	draw_string(ThemeDB.fallback_font, upgrade_button.position + Vector2(12, 26), "UPGRADE LEGACY", HORIZONTAL_ALIGNMENT_LEFT, 136, 14, Color(1.0, 0.91, 0.72))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(22, 402), "Biaya: %d koin + %d essence" % [upgrade_cost, essence_cost], HORIZONTAL_ALIGNMENT_LEFT, 350, 12, Color(0.7, 0.64, 0.78))

func _draw_specialization_panel(viewport_size: Vector2) -> void:
	var panel := Rect2(viewport_size * 0.5 - Vector2(160, 150), Vector2(320, 300))
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.005, 0.004, 0.012, 0.68))
	draw_rect(panel, Color(0.035, 0.025, 0.065, 0.99))
	draw_rect(panel, Color(0.62, 0.43, 0.86), false, 2.0)
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(18, 34), "PILIH SPESIALISASI", HORIZONTAL_ALIGNMENT_LEFT, 285, 19, Color(0.96, 0.83, 0.62))
	for i in range(6):
		var row := Rect2(panel.position + Vector2(12, 78 + i * 30), Vector2(296, 26))
		draw_rect(row, Color(0.19, 0.12, 0.25) if specialization == i + 1 else Color(0.09, 0.065, 0.13))
		draw_string(ThemeDB.fallback_font, row.position + Vector2(10, 18), "%d. %s" % [i + 1, _specialization_name(i + 1)], HORIZONTAL_ALIGNMENT_LEFT, 270, 14, Color(0.94, 0.88, 1.0))
	draw_string(ThemeDB.fallback_font, panel.position + Vector2(18, 286), "Pilihan permanen untuk karakter ini", HORIZONTAL_ALIGNMENT_LEFT, 285, 12, Color(0.75, 0.68, 0.82))

func _draw_touch_controls(viewport_size: Vector2) -> void:
	var left := Vector2(88, viewport_size.y - 126)
	var right := Vector2(viewport_size.x - 88, viewport_size.y - 126)
	draw_circle(left, 54.0, Color(0.08, 0.07, 0.12, 0.48))
	draw_arc(left, 54.0, 0.0, TAU, 48, Color(0.72, 0.65, 0.85, 0.55), 2.0)
	var knob := left + touch_vector * 34.0 if touch_move_id >= 0 else left
	draw_circle(knob, 23.0, Color(0.62, 0.52, 0.78, 0.65))
	draw_circle(right, 48.0, Color(0.42, 0.12, 0.17, 0.58))
	draw_arc(right, 48.0, 0.0, TAU, 48, Color(1.0, 0.65, 0.62, 0.75), 3.0)
	draw_string(ThemeDB.fallback_font, right + Vector2(-19, 6), "ATK", HORIZONTAL_ALIGNMENT_LEFT, 42, 17, Color(1.0, 0.91, 0.86))
	var pause_button := _touch_button_rect("pause", viewport_size)
	draw_rect(pause_button, Color(0.12, 0.08, 0.2, 0.88))
	draw_rect(pause_button, Color(0.82, 0.63, 1.0, 0.9), false, 1.5)
	draw_string(ThemeDB.fallback_font, pause_button.position + Vector2(12.0, 22.0), "PAUSE", HORIZONTAL_ALIGNMENT_LEFT, 70, 13, Color(0.94, 0.87, 1.0))
	var bag_button := _touch_button_rect("bag", viewport_size)
	draw_rect(bag_button, Color(0.18, 0.1, 0.28, 0.9) if bag_open else Color(0.12, 0.08, 0.2, 0.78))
	draw_rect(bag_button, Color(0.82, 0.63, 1.0, 0.9), false, 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(bag_button.position.x + 15, bag_button.position.y + 22), "BAG", HORIZONTAL_ALIGNMENT_LEFT, 60, 14, Color(0.94, 0.87, 1.0))
	if player_level >= 20:
		var spec_button := _touch_button_rect("class", viewport_size)
		draw_rect(spec_button, Color(0.2, 0.1, 0.29, 0.9))
		draw_rect(spec_button, Color(0.76, 0.58, 0.95), false, 1.5)
		draw_string(ThemeDB.fallback_font, spec_button.position + Vector2(9, 22), "CLASS", HORIZONTAL_ALIGNMENT_LEFT, 80, 13, Color(0.96, 0.9, 1.0))
	var skill_labels := ["SOUL", "BONE", "STEP"]
	var skill_keys := ["soul_nova", "bone_storm", "shadow_step"]
	var skill_names := ["skill_1", "skill_2", "skill_3"]
	for i in range(3):
		var skill_rect := _touch_button_rect(skill_names[i], viewport_size)
		var cd := float(skill_cooldowns[skill_keys[i]])
		draw_rect(skill_rect, Color(0.20, 0.12, 0.34, 0.96) if cd <= 0.0 else Color(0.07, 0.06, 0.10, 0.94))
		draw_rect(skill_rect, Color(0.72, 0.48, 0.95, 0.95), false, 1.5)
		draw_string(ThemeDB.fallback_font, skill_rect.position + Vector2(5, 18), skill_labels[i], HORIZONTAL_ALIGNMENT_LEFT, 48, 11, Color(0.98, 0.9, 1.0))
		if cd > 0.0:
			draw_string(ThemeDB.fallback_font, skill_rect.position + Vector2(6, 38), "%.1f" % cd, HORIZONTAL_ALIGNMENT_LEFT, 48, 11, Color(0.85, 0.76, 0.92))
	var loot_button := _touch_button_rect("loot", viewport_size)
	draw_rect(loot_button, Color(0.12, 0.25, 0.16, 0.94))
	draw_rect(loot_button, Color(0.55, 0.88, 0.62, 0.9), false, 1.5)
	draw_string(ThemeDB.fallback_font, loot_button.position + Vector2(20 if dungeon_active else 28, 24), "EXIT" if dungeon_active else "LOOT", HORIZONTAL_ALIGNMENT_LEFT, 80, 15, Color(0.9, 1.0, 0.9))
	var dodge_button := _touch_button_rect("dodge", viewport_size)
	draw_rect(dodge_button, Color(0.08, 0.22, 0.34, 0.96) if dodge_cooldown <= 0.0 else Color(0.06, 0.08, 0.12, 0.94))
	draw_rect(dodge_button, Color(0.36, 0.82, 1.0, 0.95), false, 1.5)
	draw_string(ThemeDB.fallback_font, dodge_button.position + Vector2(5, 18), "DODGE", HORIZONTAL_ALIGNMENT_LEFT, 56, 10, Color(0.88, 0.96, 1.0))
	if dodge_cooldown > 0.0:
		draw_string(ThemeDB.fallback_font, dodge_button.position + Vector2(20, 38), "%.1f" % dodge_cooldown, HORIZONTAL_ALIGNMENT_LEFT, 35, 10, Color(0.68, 0.86, 1.0))
	var potion_button := _touch_button_rect("potion", viewport_size)
	draw_rect(potion_button, Color(0.28, 0.08, 0.14, 0.94))
	draw_rect(potion_button, Color(1.0, 0.45, 0.55, 0.9), false, 1.5)
	draw_string(ThemeDB.fallback_font, potion_button.position + Vector2(12, 24), "POTION x%d" % int(inventory.get("health_potion", 0)), HORIZONTAL_ALIGNMENT_LEFT, 110, 13, Color(1.0, 0.9, 0.92))
