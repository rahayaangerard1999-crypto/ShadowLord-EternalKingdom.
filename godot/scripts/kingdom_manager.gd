extends CanvasLayer

const MAX_HUNTERS := 100
const MAX_LEVEL := 100
const HUNT_INTERVAL := 4.0

var lord_level := 1
var lord_xp := 0
var gold := 500
var hunt_active := true
var defeats := 0
var event_kills := 0
var boss_phase := 0
var dungeon_floor := 1
var dungeon_clears := 0
var gear_level := 0
var quest_progress := 0
var quest_claimed := false
var quest_day := 0
var guild_name := "Eternal Vanguard"
var guild_level := 1
var guild_xp := 0
var guild_funds := 0
var guild_raid_wins := 0
var guild_members: Array[String] = ["You", "Captain Rowan", "Mystic Elara"]
var hunters: Array[Dictionary] = []
var inventory := {"Slime Gel": 0, "Iron Ore": 0, "Wolf Fang": 0, "Healing Herb": 0, "Iron Sword": 0, "Guard Armor": 0, "Moon Charm": 0}

var lord_status: Label
var roster_status: Label
var hunt_status: Label
var item_status: Label
var event_status: Label
var log_status: Label
var battle_status: Label
var quest_status: Label
var dungeon_status: Label
var guild_status: Label
var market_status: Label
var hunter_picker: OptionButton
var equipment_status: Label
var skill_status: Label
var selected_hunter_index := 0
var timer: Timer
var current_monster_name := ""
var current_monster_hp := 0
var current_monster_max_hp := 0
var current_monster_attack := 0
var current_monster_is_boss := false
var battle_visual: Node3D
var battle_visual_body: MeshInstance3D
var battle_visual_hp_fill: MeshInstance3D
var battle_visual_hp_label: Label3D
var companion_nodes: Array[Node3D] = []
var companion_root: Node3D

func _process(delta: float) -> void:
	_update_hunter_companions(delta)

func _ready() -> void:
	randomize()
	_load_game()
	_refresh_daily_contract()
	if hunters.is_empty():
		_add_hunter("Arden", "Warrior", "F")
		_add_hunter("Lyra", "Archer", "E")
	_build_hud()
	_sync_hunter_companions()
	_ensure_battle_visual()
	timer = Timer.new()
	timer.wait_time = HUNT_INTERVAL
	timer.timeout.connect(_on_hunt_tick)
	add_child(timer)
	timer.start()
	_refresh()
	_log("The kingdom awakens. Your Hunters begin their first patrol.")

func _sync_hunter_companions() -> void:
	var world := get_parent() as Node3D
	if world == null:
		return
	if not is_instance_valid(companion_root):
		companion_root = Node3D.new()
		companion_root.name = "HunterCompanions"
		world.add_child(companion_root)
	var active_count := mini(hunters.size(), 4)
	while companion_nodes.size() > active_count:
		var old_companion: Node3D = companion_nodes.pop_back()
		if is_instance_valid(old_companion):
			old_companion.queue_free()
	while companion_nodes.size() < active_count:
		var index := companion_nodes.size()
		var hunter: Dictionary = hunters[index]
		var companion := Node3D.new()
		companion.name = "Hunter_" + str(hunter.get("name", index))
		var body := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.28
		body_mesh.height = 1.25
		body.mesh = body_mesh
		var material := StandardMaterial3D.new()
		var hunter_class := str(hunter.get("class", "Warrior"))
		match hunter_class:
			"Mage": material.albedo_color = Color(0.35, 0.32, 0.78)
			"Archer": material.albedo_color = Color(0.25, 0.58, 0.34)
			"Assassin": material.albedo_color = Color(0.30, 0.30, 0.38)
			_: material.albedo_color = Color(0.68, 0.36, 0.22)
		material.metallic = 0.12
		material.roughness = 0.55
		body.material_override = material
		body.position.y = 0.68
		companion.add_child(body)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.22
		head_mesh.height = 0.44
		head.mesh = head_mesh
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color(0.82, 0.67, 0.52)
		head.material_override = skin
		head.position.y = 1.42
		companion.add_child(head)
		var name_tag := Label3D.new()
		name_tag.text = str(hunter.get("name", "Hunter")) + "  Lv." + str(hunter.get("level", 1))
		name_tag.font_size = 24
		name_tag.outline_size = 5
		name_tag.position.y = 1.85
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		companion.add_child(name_tag)
		companion_root.add_child(companion)
		companion_nodes.append(companion)

func _update_hunter_companions(delta: float) -> void:
	if companion_nodes.is_empty():
		return
	var player := get_parent().get_node_or_null("LocalPlayer") as Node3D
	if not is_instance_valid(player):
		return
	var offsets := [
		Vector3(-1.15, 0.0, 1.35),
		Vector3(1.15, 0.0, 1.35),
		Vector3(-1.9, 0.0, 2.45),
		Vector3(1.9, 0.0, 2.45)
	]
	for index in range(companion_nodes.size()):
		var companion := companion_nodes[index]
		if not is_instance_valid(companion):
			continue
		var target: Vector3 = player.global_position + player.global_transform.basis * offsets[index]
		target.y = 0.0
		companion.global_position = companion.global_position.lerp(target, clampf(delta * 4.0, 0.0, 1.0))

func _ensure_battle_visual() -> void:
	var world := get_tree().current_scene
	if world == null:
		return
	battle_visual = Node3D.new()
	battle_visual.name = "BattleMonsterVisual"
	battle_visual.position = Vector3(0, 0, -4.5)
	world.add_child(battle_visual)

func _spawn_battle_visual(monster_name: String) -> void:
	if not is_instance_valid(battle_visual):
		_ensure_battle_visual()
	if not is_instance_valid(battle_visual):
		return
	for child in battle_visual.get_children():
		child.queue_free()
	battle_visual_body = MeshInstance3D.new()
	var body_material := StandardMaterial3D.new()
	var body_mesh: Mesh
	match monster_name:
		"Slime King":
			var king_mesh := SphereMesh.new()
			king_mesh.radius = 1.35
			king_mesh.height = 2.7
			body_mesh = king_mesh
			body_material.albedo_color = Color(0.12, 0.82, 0.58)
		"Forest Wolf":
			var wolf_mesh := CapsuleMesh.new()
			wolf_mesh.radius = 0.55
			wolf_mesh.height = 1.8
			body_mesh = wolf_mesh
			body_material.albedo_color = Color(0.30, 0.36, 0.43)
		"Ash Goblin":
			var goblin_mesh := BoxMesh.new()
			goblin_mesh.size = Vector3(1.15, 1.45, 0.85)
			body_mesh = goblin_mesh
			body_material.albedo_color = Color(0.35, 0.48, 0.22)
		"Crypt Bat":
			var bat_mesh := SphereMesh.new()
			bat_mesh.radius = 0.8
			bat_mesh.height = 1.0
			body_mesh = bat_mesh
			body_material.albedo_color = Color(0.26, 0.18, 0.36)
		"Ironfang Boar":
			var boar_mesh := SphereMesh.new()
			boar_mesh.radius = 0.85
			boar_mesh.height = 1.4
			body_mesh = boar_mesh
			body_material.albedo_color = Color(0.42, 0.27, 0.20)
		_:
			var slime_mesh := SphereMesh.new()
			slime_mesh.radius = 0.9
			slime_mesh.height = 1.5
			body_mesh = slime_mesh
			body_material.albedo_color = Color(0.12, 0.72, 0.50)
	body_material.roughness = 0.42
	body_material.metallic = 0.12
	body_material.emission_enabled = true
	body_material.emission = body_material.albedo_color * 0.16
	battle_visual_body.mesh = body_mesh
	battle_visual_body.material_override = body_material
	battle_visual_body.position.y = 0.95
	battle_visual.add_child(battle_visual_body)

	var eye_material := StandardMaterial3D.new()
	eye_material.albedo_color = Color(1.0, 0.78, 0.28)
	eye_material.emission_enabled = true
	eye_material.emission = Color(1.0, 0.28, 0.05)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.10
		eye_mesh.height = 0.18
		eye.mesh = eye_mesh
		eye.material_override = eye_material
		eye.position = Vector3(side * 0.28, 1.12, -0.68)
		battle_visual.add_child(eye)

	battle_visual_hp_label = Label3D.new()
	battle_visual_hp_label.text = monster_name
	battle_visual_hp_label.position = Vector3(0, 2.25, 0)
	battle_visual_hp_label.font_size = 42
	battle_visual_hp_label.outline_size = 8
	battle_visual_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	battle_visual.add_child(battle_visual_hp_label)

	var hp_back := MeshInstance3D.new()
	var hp_back_mesh := BoxMesh.new()
	hp_back_mesh.size = Vector3(1.8, 0.13, 0.06)
	hp_back.mesh = hp_back_mesh
	var hp_back_material := StandardMaterial3D.new()
	hp_back_material.albedo_color = Color(0.10, 0.035, 0.045)
	hp_back.material_override = hp_back_material
	hp_back.position = Vector3(0, 2.02, 0)
	battle_visual.add_child(hp_back)

	battle_visual_hp_fill = MeshInstance3D.new()
	var hp_fill_mesh := BoxMesh.new()
	hp_fill_mesh.size = Vector3(1.8, 0.13, 0.07)
	battle_visual_hp_fill.mesh = hp_fill_mesh
	var hp_fill_material := StandardMaterial3D.new()
	hp_fill_material.albedo_color = Color(0.82, 0.12, 0.12)
	hp_fill_material.emission_enabled = true
	hp_fill_material.emission = Color(0.38, 0.025, 0.015)
	battle_visual_hp_fill.material_override = hp_fill_material
	battle_visual_hp_fill.position = Vector3(0, 2.02, 0.04)
	battle_visual.add_child(battle_visual_hp_fill)
	_update_battle_visual()
	var hover := create_tween().set_loops()
	hover.tween_property(battle_visual_body, "position:y", 1.12, 0.65).set_trans(Tween.TRANS_SINE)
	hover.tween_property(battle_visual_body, "position:y", 0.95, 0.65).set_trans(Tween.TRANS_SINE)

func _update_battle_visual() -> void:
	if not is_instance_valid(battle_visual_hp_fill):
		return
	var ratio := clampf(float(current_monster_hp) / maxf(1.0, float(current_monster_max_hp)), 0.0, 1.0)
	battle_visual_hp_fill.scale.x = maxf(0.001, ratio)
	battle_visual_hp_fill.position.x = -0.9 + 0.9 * ratio
	if is_instance_valid(battle_visual_hp_label):
		battle_visual_hp_label.text = "%s  %d / %d" % [current_monster_name, current_monster_hp, current_monster_max_hp]

func _remove_battle_visual() -> void:
	if is_instance_valid(battle_visual):
		battle_visual.queue_free()
	battle_visual_body = null
	battle_visual_hp_fill = null
	battle_visual_hp_label = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(timer):
			timer.stop()
		_save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if hunt_active and is_instance_valid(timer):
			timer.start()

func _refresh_daily_contract() -> void:
	var today := int(Time.get_unix_time_from_system() / 86400.0)
	if quest_day != today:
		quest_day = today
		quest_progress = 0
		quest_claimed = false

func _build_hud() -> void:
	var panel := PanelContainer.new()
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x < 700.0:
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		panel.anchor_left = 0.03
		panel.anchor_right = 0.97
		panel.anchor_top = 0.10
		panel.anchor_bottom = 0.47
		panel.offset_left = 0
		panel.offset_right = 0
		panel.offset_top = 0
		panel.offset_bottom = 0
		panel.custom_minimum_size = Vector2(0, 0)
	else:
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		panel.offset_left = -340
		panel.offset_right = -18
		panel.offset_top = 18
		panel.offset_bottom = 590
		panel.custom_minimum_size = Vector2(322, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.05, 0.085, 0.94)
	panel_style.border_color = Color(0.56, 0.43, 0.22, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(10)
	panel_style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var scroll := ScrollContainer.new()
	if viewport_size.x < 700.0:
		scroll.custom_minimum_size = Vector2(maxf(180.0, viewport_size.x * 0.88), maxf(180.0, viewport_size.y * 0.32))
	else:
		scroll.custom_minimum_size = Vector2(296, 540)
	panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	scroll.add_child(content)

	var title := Label.new()
	title.text = "ETERNAL KINGDOM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.43))
	content.add_child(title)

	lord_status = _make_label("", 14, Color(0.95, 0.87, 0.68))
	content.add_child(lord_status)
	content.add_child(_make_label("HUNTER ROSTER", 15, Color(0.74, 0.85, 1.0)))
	roster_status = _make_label("", 12)
	roster_status.custom_minimum_size.y = 90
	content.add_child(roster_status)

	var recruit := _make_button("Recruit Hunter  •  100 Gold")
	recruit.pressed.connect(_on_recruit)
	content.add_child(recruit)

	content.add_child(_make_label("HUNTER EQUIPMENT", 15, Color(0.94, 0.78, 0.43)))
	hunter_picker = OptionButton.new()
	hunter_picker.item_selected.connect(_on_hunter_selected)
	content.add_child(hunter_picker)
	equipment_status = _make_label("", 12)
	content.add_child(equipment_status)
	var equip_weapon := _make_button("Equip Iron Sword")
	equip_weapon.pressed.connect(_on_equip_weapon)
	content.add_child(equip_weapon)
	var equip_armor := _make_button("Equip Guard Armor")
	equip_armor.pressed.connect(_on_equip_armor)
	content.add_child(equip_armor)
	var equip_charm := _make_button("Equip Moon Charm")
	equip_charm.pressed.connect(_on_equip_charm)
	content.add_child(equip_charm)

	hunt_status = _make_label("", 12, Color(0.55, 0.9, 0.67))
	content.add_child(hunt_status)
	battle_status = _make_label("", 12, Color(1.0, 0.68, 0.48))
	content.add_child(battle_status)
	skill_status = _make_label("", 12, Color(0.72, 0.82, 1.0))
	content.add_child(skill_status)
	var hunt_toggle := _make_button("Pause / Resume Auto Hunt")
	hunt_toggle.pressed.connect(_on_toggle_hunt)
	content.add_child(hunt_toggle)

	content.add_child(_make_label("DAILY KINGDOM CONTRACT", 15, Color(0.94, 0.78, 0.43)))
	quest_status = _make_label("", 12)
	quest_status.name = "QuestStatus"
	content.add_child(quest_status)
	var quest_button := _make_button("Claim Contract Reward  •  250 Gold")
	quest_button.pressed.connect(_on_claim_quest)
	content.add_child(quest_button)

	content.add_child(_make_label("MATERIALS & LOOT", 15, Color(0.74, 0.85, 1.0)))
	item_status = _make_label("", 12)
	content.add_child(item_status)
	var sell := _make_button("Sell All Materials")
	sell.pressed.connect(_on_sell)
	content.add_child(sell)
	var craft := _make_button("Forge Squad Gear  •  3 Ore + 2 Gel")
	craft.pressed.connect(_on_craft_gear)
	content.add_child(craft)
	content.add_child(_make_label("DUNGEON EXPEDITION", 15, Color(0.78, 0.68, 1.0)))
	dungeon_status = _make_label("", 12)
	dungeon_status.name = "DungeonStatus"
	content.add_child(dungeon_status)
	var dungeon_button := _make_button("Enter Dungeon")
	dungeon_button.pressed.connect(_on_enter_dungeon)
	content.add_child(dungeon_button)

	content.add_child(_make_label("GUILD HALL", 15, Color(0.72, 0.88, 0.78)))
	guild_status = _make_label("", 12)
	content.add_child(guild_status)
	var guild_recruit := _make_button("Recruit Guild Member  •  150 Gold")
	guild_recruit.pressed.connect(_on_guild_recruit)
	content.add_child(guild_recruit)
	var guild_contribute := _make_button("Contribute 50 Gold")
	guild_contribute.pressed.connect(_on_guild_contribute)
	content.add_child(guild_contribute)
	var guild_raid := _make_button("Start Guild Raid")
	guild_raid.pressed.connect(_on_guild_raid)
	content.add_child(guild_raid)

	content.add_child(_make_label("KINGDOM TRADE BOARD", 15, Color(0.94, 0.78, 0.43)))
	market_status = _make_label("", 12)
	content.add_child(market_status)
	var buy_ore := _make_button("Buy 1 Iron Ore  •  30 Gold")
	buy_ore.pressed.connect(func(): _market_buy("Iron Ore", 30))
	content.add_child(buy_ore)
	var buy_gel := _make_button("Buy 1 Slime Gel  •  20 Gold")
	buy_gel.pressed.connect(func(): _market_buy("Slime Gel", 20))
	content.add_child(buy_gel)
	var buy_herb := _make_button("Buy 1 Healing Herb  •  25 Gold")
	buy_herb.pressed.connect(func(): _market_buy("Healing Herb", 25))
	content.add_child(buy_herb)
	var buy_fang := _make_button("Buy 1 Wolf Fang  •  60 Gold")
	buy_fang.pressed.connect(func(): _market_buy("Wolf Fang", 60))
	content.add_child(buy_fang)
	var sell_market := _make_button("Sell All Materials at Market Rates")
	sell_market.pressed.connect(_on_market_sell)
	content.add_child(sell_market)

	content.add_child(_make_label("LIVE KINGDOM EVENT", 15, Color(0.94, 0.67, 0.48)))
	event_status = _make_label("", 12)
	content.add_child(event_status)
	var boss := _make_button("Challenge Slime King")
	boss.pressed.connect(_on_boss)
	content.add_child(boss)

	content.add_child(_make_label("ADVENTURE LOG", 15, Color(0.74, 0.85, 1.0)))
	log_status = _make_label("Your journey begins.", 11)
	log_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_status.custom_minimum_size.y = 54
	content.add_child(log_status)

func _make_label(value: String, size: int, tint: Color = Color(0.84, 0.88, 0.94)) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _make_button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 38)
	button.add_theme_font_size_override("font_size", 12)
	return button

func _grade_power_multiplier(grade: String) -> float:
	match grade:
		"SS": return 2.10
		"S": return 1.80
		"A": return 1.55
		"B": return 1.38
		"C": return 1.26
		"D": return 1.16
		"E": return 1.08
		_: return 1.0

func _add_hunter(hunter_name: String, hunter_class: String, grade: String) -> void:
	hunters.append({
		"name": hunter_name,
		"class": hunter_class,
		"grade": grade,
		"level": 1,
		"xp": 0,
		"power": int(round(10.0 * _grade_power_multiplier(grade))),
		"weapon": "",
		"armor": "",
		"accessory": "",
		"skill_cooldown": 0
	})

func _on_hunt_tick() -> void:
	if not hunt_active or hunters.is_empty():
		return

	var monster_names := ["Cursed Slime", "Forest Wolf", "Ash Goblin", "Crypt Bat", "Ironfang Boar"]
	if current_monster_hp <= 0:
		current_monster_name = str(monster_names[randi_range(0, monster_names.size() - 1)])
		current_monster_max_hp = maxi(22, 20 + dungeon_floor * 5 + lord_level * 3 + int(defeats / 8))
		current_monster_hp = current_monster_max_hp
		current_monster_attack = 2 + int(dungeon_floor / 2) + int(lord_level / 10)
		_spawn_battle_visual(current_monster_name)
	var monster_name := current_monster_name
	var monster_attack := current_monster_attack
	var squad_damage := 0
	var squad_guard := 0
	var skill_messages: Array[String] = []

	for hunter in hunters:
		var power := int(hunter.get("power", 10))
		if str(hunter.get("weapon", "")) == "Iron Sword":
			power += 5
		if str(hunter.get("accessory", "")) == "Moon Charm":
			power += 2
		if str(hunter.get("armor", "")) == "Guard Armor":
			squad_guard += 4
		var hunter_class := str(hunter.get("class", "Warrior"))
		var class_multiplier := 1.0
		match hunter_class:
			"Warrior":
				class_multiplier = 1.25
				squad_guard += 3
			"Mage":
				class_multiplier = 1.45
			"Archer":
				class_multiplier = 1.30
			"Assassin":
				class_multiplier = 1.55
		var skill_cooldown := int(hunter.get("skill_cooldown", 0))
		if skill_cooldown <= 0:
			match hunter_class:
				"Warrior":
					class_multiplier = 1.85
					squad_guard += 8
					skill_messages.append("%s: Shield Bash!" % hunter.get("name", "Warrior"))
				"Mage":
					class_multiplier = 2.25
					skill_messages.append("%s: Arcane Burst!" % hunter.get("name", "Mage"))
				"Archer":
					class_multiplier = 1.95
					skill_messages.append("%s: Piercing Shot!" % hunter.get("name", "Archer"))
				"Assassin":
					class_multiplier = 2.55
					skill_messages.append("%s: Shadow Strike!" % hunter.get("name", "Assassin"))
			hunter["skill_cooldown"] = 3
		else:
			hunter["skill_cooldown"] = skill_cooldown - 1
		squad_damage += int(round(power * class_multiplier))

	var monster_hp := current_monster_max_hp
	var damage_taken := maxi(0, monster_attack * hunters.size() - squad_guard)
	var remaining_hp := maxi(0, current_monster_hp - squad_damage)
	current_monster_hp = remaining_hp
	_update_battle_visual()
	if is_instance_valid(battle_visual_body):
		var hit_tween := create_tween()
		hit_tween.tween_property(battle_visual_body, "rotation:y", battle_visual_body.rotation.y + 0.22, 0.08)
		hit_tween.tween_property(battle_visual_body, "rotation:y", 0.0, 0.10)
	AudioManager.play_combat()
	battle_status.text = "%s  •  HP %d/%d  •  DMG %d  •  Incoming %d" % [monster_name, remaining_hp, monster_hp, squad_damage, damage_taken]
	skill_status.text = "SKILLS: %s" % ("  |  ".join(skill_messages) if not skill_messages.is_empty() else "All class skills recharging")

	if remaining_hp > 0:
		_log("%s masih bertahan dengan %d HP. Skuad menyerang lagi pada patroli berikutnya." % [monster_name, remaining_hp])
		_refresh()
		return

	var defeated_boss := current_monster_is_boss
	current_monster_name = ""
	current_monster_hp = 0
	current_monster_max_hp = 0
	current_monster_attack = 0
	current_monster_is_boss = false
	_remove_battle_visual()
	if defeated_boss:
		boss_phase += 1
		if boss_phase < 3:
			_log("SLIME KING Phase %d cleared! The king mutates. Challenge the next phase when ready." % (boss_phase))
		else:
			gold += 180
			inventory["Wolf Fang"] += 2
			event_kills = 0
			boss_phase = 0
			_log("SLIME KING DEFEATED! +180 Gold and 2 Wolf Fangs.")
		_refresh()
		return
	defeats += 1
	event_kills += 1
	quest_progress = mini(25, quest_progress + 1)
	gold += 5 + lord_level
	for hunter in hunters:
		if int(hunter["level"]) >= MAX_LEVEL:
			continue
		hunter["xp"] = int(hunter["xp"]) + 18
		var required := _hunter_xp_required(int(hunter["level"]))
		while int(hunter["level"]) < MAX_LEVEL and int(hunter["xp"]) >= required:
			hunter["xp"] = int(hunter["xp"]) - required
			hunter["level"] = int(hunter["level"]) + 1
			hunter["power"] = int(hunter["power"]) + 3
			_log("%s reached Hunter Lv.%d!" % [hunter["name"], hunter["level"]])
			required = _hunter_xp_required(int(hunter["level"]))
	lord_xp += 8 * hunters.size()
	while lord_level < MAX_LEVEL and lord_xp >= _lord_xp_required():
		lord_xp -= _lord_xp_required()
		lord_level += 1
		_log("Your Lord reached Level %d!" % lord_level)
	_drop_loot()
	_log("%s defeated! +%d Gold." % [monster_name, 5 + lord_level])
	_refresh()

func _drop_loot() -> void:
	var roll := randi_range(0, 99)
	if roll < 45:
		inventory["Slime Gel"] += 1
	elif roll < 68:
		inventory["Iron Ore"] += 1
	elif roll < 86:
		inventory["Healing Herb"] += 1
	elif roll < 94:
		inventory["Wolf Fang"] += 1
	elif roll < 97:
		inventory["Iron Sword"] += 1
	elif roll < 99:
		inventory["Guard Armor"] += 1
	else:
		inventory["Moon Charm"] += 1

func _on_hunter_selected(index: int) -> void:
	selected_hunter_index = index
	_refresh_equipment()

func _selected_hunter() -> Dictionary:
	if selected_hunter_index < 0 or selected_hunter_index >= hunters.size():
		return {}
	return hunters[selected_hunter_index]

func _equip_item(slot: String, item_name: String) -> void:
	var hunter := _selected_hunter()
	if hunter.is_empty():
		_log("Choose a Hunter first.")
		return
	if int(inventory.get(item_name, 0)) <= 0:
		_log("You do not own %s yet. Hunt monsters to find equipment." % item_name)
		return
	var old_item := str(hunter.get(slot, ""))
	if old_item == item_name:
		_log("%s already has %s equipped." % [hunter.get("name", "Hunter"), item_name])
		return
	if old_item != "":
		inventory[old_item] = int(inventory.get(old_item, 0)) + 1
	inventory[item_name] = int(inventory[item_name]) - 1
	hunter[slot] = item_name
	_log("%s equipped %s." % [hunter.get("name", "Hunter"), item_name])
	_refresh()

func _on_equip_weapon() -> void:
	_equip_item("weapon", "Iron Sword")

func _on_equip_armor() -> void:
	_equip_item("armor", "Guard Armor")

func _on_equip_charm() -> void:
	_equip_item("accessory", "Moon Charm")

func _refresh_equipment() -> void:
	if not is_instance_valid(hunter_picker):
		return
	hunter_picker.clear()
	for hunter in hunters:
		hunter_picker.add_item("%s  •  Lv.%d" % [hunter.get("name", "Hunter"), int(hunter.get("level", 1))])
	if hunters.is_empty():
		selected_hunter_index = 0
		equipment_status.text = "No Hunter selected."
		return
	selected_hunter_index = clampi(selected_hunter_index, 0, hunters.size() - 1)
	hunter_picker.select(selected_hunter_index)
	var hunter := _selected_hunter()
	equipment_status.text = "Weapon: %s  |  Armor: %s  |  Accessory: %s\nBag: Sword %d  •  Armor %d  •  Charm %d" % [hunter.get("weapon", "—") if hunter.get("weapon", "") != "" else "None", hunter.get("armor", "—") if hunter.get("armor", "") != "" else "None", hunter.get("accessory", "—") if hunter.get("accessory", "") != "" else "None", inventory.get("Iron Sword", 0), inventory.get("Guard Armor", 0), inventory.get("Moon Charm", 0)]

func _on_recruit() -> void:
	if hunters.size() >= MAX_HUNTERS:
		_log("Roster full: 100 Hunter capacity reached.")
		return
	if gold < 100:
		_log("Not enough Gold. Keep hunting to collect more.")
		return
	gold -= 100
	var names := ["Borin", "Mira", "Kael", "Seren", "Darius", "Nyla", "Orin", "Vera", "Riven", "Elara"]
	var classes := ["Warrior", "Mage", "Archer", "Assassin"]
	var grades := ["F", "E", "D", "C", "B"]
	var chosen_name: String = names[randi_range(0, names.size() - 1)]
	var attempts := 0
	while attempts < 20:
		var name_taken := false
		for existing_hunter in hunters:
			if str(existing_hunter.get("name", "")) == chosen_name:
				name_taken = true
				break
		if not name_taken:
			break
		chosen_name = names[randi_range(0, names.size() - 1)]
		attempts += 1
	if attempts >= 20:
		chosen_name = "Hunter %03d" % (hunters.size() + 1)
	var chosen_class: String = classes[randi_range(0, classes.size() - 1)]
	var chosen_grade: String = grades[randi_range(0, grades.size() - 1)]
	var grade_roll := randi_range(0, 999)
	if grade_roll < 3:
		chosen_grade = "SS"
	elif grade_roll < 15:
		chosen_grade = "S"
	elif grade_roll < 55:
		chosen_grade = "A"
	_add_hunter(chosen_name, chosen_class, chosen_grade)
	_sync_hunter_companions()
	_log("%s the %s (%s Rank) joined your kingdom." % [chosen_name, chosen_class, chosen_grade])
	_refresh()

func _on_toggle_hunt() -> void:
	hunt_active = not hunt_active
	if hunt_active:
		timer.start()
		_log("Auto-hunting resumed.")
	else:
		timer.stop()
		_log("Auto-hunting paused.")
	_refresh()

func _on_boss() -> void:
	if current_monster_hp > 0:
		_log("Selesaikan pertarungan saat ini sebelum menantang Slime King.")
		return
	if event_kills < 10 and boss_phase == 0:
		_log("Slime King appears after 10 auto-hunt defeats. Progress: %d/10." % event_kills)
		return
	var total_power := 0
	for hunter in hunters:
		total_power += int(hunter.get("power", 10))
	var next_phase := boss_phase + 1
	var required_power := 35 + next_phase * 15
	if total_power < required_power:
		_log("Slime King Phase %d needs squad power %d. Current: %d." % [next_phase, required_power, total_power])
		return
	current_monster_is_boss = true
	current_monster_name = "Slime King"
	current_monster_max_hp = 120 + next_phase * 80 + total_power * 2
	current_monster_hp = current_monster_max_hp
	current_monster_attack = 8 + next_phase * 5
	_spawn_battle_visual(current_monster_name)
	battle_status.text = "SLIME KING PHASE %d  •  HP %d/%d" % [next_phase, current_monster_hp, current_monster_max_hp]
	_log("SLIME KING PHASE %d begins! Defeat the boss with your Hunters." % next_phase)
	_refresh()

func _on_guild_recruit() -> void:
	var capacity := 10 + guild_level * 2
	if guild_members.size() >= capacity:
		_log("Guild roster is full. Upgrade Guild level to expand capacity.")
		return
	if gold < 150:
		_log("Recruiting a Guild member costs 150 Gold.")
		return
	var candidates := ["Rook", "Sylvi", "Thorne", "Iris", "Bram", "Neris", "Kael", "Vesper", "Tarin", "Mira"]
	var member_name: String = candidates[randi_range(0, candidates.size() - 1)]
	var attempts := 0
	while guild_members.has(member_name) and attempts < 12:
		member_name = candidates[randi_range(0, candidates.size() - 1)]
		attempts += 1
	if guild_members.has(member_name):
		_log("No new Guild recruit is available right now.")
		return
	gold -= 150
	guild_members.append(member_name)
	_log("%s joined %s!" % [member_name, guild_name])
	_refresh()

func _on_guild_contribute() -> void:
	if gold < 50:
		_log("Guild contribution requires 50 Gold.")
		return
	gold -= 50
	guild_funds += 50
	guild_xp += 50
	var required := guild_level * 250
	while guild_xp >= required and guild_level < 20:
		guild_xp -= required
		guild_level += 1
		_log("%s reached Guild Level %d! Member capacity increased." % [guild_name, guild_level])
		required = guild_level * 250
	_log("You contributed 50 Gold to the Guild Treasury.")
	_refresh()

func _on_guild_raid() -> void:
	if guild_members.size() < 3:
		_log("Guild Raid requires at least 3 members.")
		return
	var guild_power := 0
	for hunter in hunters:
		guild_power += int(hunter.get("power", 10))
	var required_power := 45 + guild_raid_wins * 18
	if guild_power < required_power:
		_log("Raid boss requires squad power %d. Current power: %d." % [required_power, guild_power])
		return
	var reward := 180 + guild_level * 35
	guild_funds += 100
	gold += reward
	guild_raid_wins += 1
	guild_xp += 100
	var xp_required := guild_level * 250
	if guild_xp >= xp_required and guild_level < 20:
		guild_xp -= xp_required
		guild_level += 1
		_log("%s reached Guild Level %d!" % [guild_name, guild_level])
	_log("GUILD RAID CLEAR! +%d Gold, +100 Treasury, +100 Guild EXP." % reward)
	_refresh()

func _market_buy(item_name: String, price: int) -> void:
	if gold < price:
		_log("Not enough Gold to buy %s." % item_name)
		return
	gold -= price
	inventory[item_name] = int(inventory.get(item_name, 0)) + 1
	_log("Market purchase: 1 %s for %d Gold." % [item_name, price])
	_refresh()

func _on_market_sell() -> void:
	var prices := {"Slime Gel": 12, "Iron Ore": 18, "Wolf Fang": 40, "Healing Herb": 10}
	var earned := 0
	var sold := 0
	for item_name in prices:
		var quantity := int(inventory.get(item_name, 0))
		sold += quantity
		earned += quantity * int(prices[item_name])
		inventory[item_name] = 0
	if sold == 0:
		_log("No trade materials available. Hunt monsters or explore dungeons.")
		return
	gold += earned
	_log("Market trade completed: sold %d materials for %d Gold." % [sold, earned])
	_refresh()

func _on_claim_quest() -> void:
	if quest_claimed:
		_log("Daily contract already claimed. New contract arrives tomorrow.")
		return
	if quest_progress < 25:
		_log("Daily contract progress: %d/25 defeats." % quest_progress)
		return
	gold += 250
	inventory["Healing Herb"] += 3
	quest_claimed = true
	_log("Daily contract completed! +250 Gold and 3 Healing Herbs.")
	_refresh()

func _on_craft_gear() -> void:
	if int(inventory["Iron Ore"]) < 3 or int(inventory["Slime Gel"]) < 2:
		_log("Forge needs 3 Iron Ore and 2 Slime Gel.")
		return
	inventory["Iron Ore"] -= 3
	inventory["Slime Gel"] -= 2
	gear_level += 1
	for hunter in hunters:
		hunter["power"] = int(hunter["power"]) + 2
	_log("Squad gear upgraded to Tier %d. Every Hunter gained +2 power." % gear_level)
	_refresh()

func _on_enter_dungeon() -> void:
	var squad_power := 0
	for hunter in hunters:
		squad_power += int(hunter["power"])
	var required_power := 35 + dungeon_floor * 12
	if squad_power < required_power:
		_log("Dungeon Floor %d needs squad power %d. Current: %d." % [dungeon_floor, required_power, squad_power])
		return
	var reward := 90 + dungeon_floor * 25
	gold += reward
	inventory["Iron Ore"] += 2 + int(dungeon_floor / 3)
	inventory["Slime Gel"] += 1
	dungeon_clears += 1
	_log("Dungeon Floor %d cleared! +%d Gold and rare materials." % [dungeon_floor, reward])
	dungeon_floor += 1
	_refresh()

func _save_game() -> void:
	var data := {
		"lord_level": lord_level,
		"lord_xp": lord_xp,
		"gold": gold,
		"defeats": defeats,
		"event_kills": event_kills,
		"boss_phase": boss_phase,
		"dungeon_floor": dungeon_floor,
		"dungeon_clears": dungeon_clears,
		"gear_level": gear_level,
		"quest_progress": quest_progress,
		"quest_claimed": quest_claimed,
		"quest_day": quest_day,
		"save_version": 2,
		"guild_name": guild_name,
		"guild_level": guild_level,
		"guild_xp": guild_xp,
		"guild_funds": guild_funds,
		"guild_raid_wins": guild_raid_wins,
		"guild_members": guild_members,
		"hunters": hunters,
		"inventory": inventory
	}
	var file := FileAccess.open("user://shadowlord_save.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))

func _load_game() -> void:
	if not FileAccess.file_exists("user://shadowlord_save.json"):
		return
	var file := FileAccess.open("user://shadowlord_save.json", FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	lord_level = int(data.get("lord_level", 1))
	lord_xp = int(data.get("lord_xp", 0))
	gold = int(data.get("gold", 500))
	defeats = int(data.get("defeats", 0))
	event_kills = int(data.get("event_kills", 0))
	boss_phase = int(data.get("boss_phase", 0))
	dungeon_floor = int(data.get("dungeon_floor", 1))
	dungeon_clears = int(data.get("dungeon_clears", 0))
	gear_level = int(data.get("gear_level", 0))
	quest_progress = clampi(int(data.get("quest_progress", 0)), 0, 25)
	quest_claimed = bool(data.get("quest_claimed", false))
	quest_day = int(data.get("quest_day", 0))
	guild_name = str(data.get("guild_name", "Eternal Vanguard"))
	guild_level = int(data.get("guild_level", 1))
	guild_xp = int(data.get("guild_xp", 0))
	guild_funds = int(data.get("guild_funds", 0))
	guild_raid_wins = int(data.get("guild_raid_wins", 0))
	if data.has("guild_members") and typeof(data["guild_members"]) == TYPE_ARRAY:
		guild_members.clear()
		for member in data["guild_members"]:
			guild_members.append(str(member))
	if data.has("hunters") and typeof(data["hunters"]) == TYPE_ARRAY:
		for hunter in data["hunters"]:
			if typeof(hunter) == TYPE_DICTIONARY:
				hunters.append(hunter)
	if data.has("inventory") and typeof(data["inventory"]) == TYPE_DICTIONARY:
		for item_name in inventory.keys():
			inventory[item_name] = int(data["inventory"].get(item_name, 0))

func _on_sell() -> void:
	var count := 0
	for item_name in ["Slime Gel", "Iron Ore", "Wolf Fang", "Healing Herb"]:
		count += int(inventory[item_name])
		inventory[item_name] = 0
	if count == 0:
		_log("No materials to sell yet.")
	else:
		var earned := count * 8
		gold += earned
		_log("Sold %d materials for %d Gold." % [count, earned])
	_refresh()

func _hunter_xp_required(level: int) -> int:
	return 100 + level * 35

func _lord_xp_required() -> int:
	return 150 + lord_level * 50

func _refresh() -> void:
	if not is_instance_valid(lord_status):
		return
	lord_status.text = "Lord Lv.%d  •  EXP %d/%d  •  Gold %d" % [lord_level, lord_xp, _lord_xp_required(), gold]
	var roster := ""
	var display_count := mini(hunters.size(), 6)
	for index in range(display_count):
		var hunter: Dictionary = hunters[index]
		roster += "%s  |  %s %s  |  Lv.%d  •  POW %d\n" % [hunter.get("name", "Hunter"), hunter.get("grade", "F"), hunter.get("class", "Warrior"), int(hunter.get("level", 1)), int(hunter.get("power", 10))]
	if hunters.size() > display_count:
		roster += "...and %d more Hunters\n" % (hunters.size() - display_count)
	roster_status.text = roster + "Roster: %d/%d" % [hunters.size(), MAX_HUNTERS]
	hunt_status.text = "AUTO HUNT: %s  •  Defeats: %d" % ["ON" if hunt_active else "OFF", defeats]
	item_status.text = "Slime Gel %d  •  Iron Ore %d\nWolf Fang %d  •  Herb %d\nEquipment: Sword %d / Armor %d / Charm %d" % [inventory["Slime Gel"], inventory["Iron Ore"], inventory["Wolf Fang"], inventory["Healing Herb"], inventory.get("Iron Sword", 0), inventory.get("Guard Armor", 0), inventory.get("Moon Charm", 0)]
	event_status.text = "SLIME KING INVASION\nDefeats: %d/10  •  Boss phase: %d/3\n%s" % [event_kills, boss_phase, "Boss fighting!" if current_monster_is_boss else "Reward: 180 Gold + 2 Wolf Fangs"]
	if is_instance_valid(quest_status):
		var quest_state := "Claimed" if quest_claimed else ("READY TO CLAIM" if quest_progress >= 25 else "Reward: 250 Gold + 3 Herbs")
		quest_status.text = "Defeats: %d/25  •  %s" % [quest_progress, quest_state]
	if is_instance_valid(dungeon_status):
		dungeon_status.text = "Next Floor: %d  •  Clears: %d\nGear Tier: %d" % [dungeon_floor, dungeon_clears, gear_level]
	if is_instance_valid(guild_status):
		guild_status.text = "%s  •  Lv.%d\nGuild EXP: %d/%d  •  Treasury: %d Gold\nMembers: %d/%d  •  Raid Wins: %d" % [guild_name, guild_level, guild_xp, guild_level * 250, guild_funds, guild_members.size(), 10 + guild_level * 2, guild_raid_wins]
		var visible_members := guild_members.slice(0, mini(guild_members.size(), 5))
		guild_status.text += "\n" + ", ".join(visible_members)
	if is_instance_valid(market_status):
		market_status.text = "NPC merchant offers: Ore 30G • Gel 20G • Herb 25G • Fang 60G\nSell rates: Ore 18G • Gel 12G • Herb 10G • Fang 40G\nTrading here is currently offline NPC commerce."
	_refresh_equipment()
	if is_instance_valid(skill_status):
		var cooldowns: Array[String] = []
		for hunter in hunters:
			var cd := int(hunter.get("skill_cooldown", 0))
			if cd > 0:
				cooldowns.append("%s %d" % [hunter.get("name", "Hunter"), cd])
		if skill_status.text.is_empty() or skill_status.text.begins_with("SKILLS:"):
			skill_status.text = "SKILL COOLDOWNS: %s" % (", ".join(cooldowns) if not cooldowns.is_empty() else "Ready")
	_save_game()

func _log(message: String) -> void:
	if is_instance_valid(log_status):
		log_status.text = message + "\n" + log_status.text
