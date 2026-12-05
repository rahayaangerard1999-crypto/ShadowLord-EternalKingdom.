extends Control

const MAX_HUNTERS := 100
const XP_BASE := 100

var lord_level: int = 1
var lord_xp: int = 0
var gold: int = 500
var hunt_active: bool = true
var hunt_count: int = 0
var hunters: Array[Dictionary] = []
var inventory: Dictionary = {"Slime Gel": 0, "Iron Ore": 0, "Wolf Fang": 0, "Healing Herb": 0}
var current_event: String = "Hunt the Slime King"
var event_progress: int = 0

var lord_label: Label
var gold_label: Label
var roster_label: Label
var hunt_label: Label
var inventory_label: Label
var event_label: Label
var feed_label: Label
var hunt_button: Button
var timer: Timer

func _ready() -> void:
	randomize()
	_add_hunter("Arden", "Warrior", "F")
	_add_hunter("Lyra", "Archer", "E")
	_build_ui()
	timer = Timer.new()
	timer.wait_time = 3.0
	timer.timeout.connect(_on_hunt_tick)
	add_child(timer)
	timer.start()
	_refresh_ui()
	_log("Welcome, Lord. Your first Hunters are ready.")

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.047, 0.075, 1)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 18
	scroll.offset_top = 18
	scroll.offset_right = -18
	scroll.offset_bottom = -18
	add_child(scroll)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	scroll.add_child(page)

	var title := Label.new()
	title.text = "SHADOWLORD  •  ETERNAL KINGDOM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.91, 0.78, 0.48))
	page.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "THE LAST CROWN — KINGDOM PROTOTYPE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color(0.62, 0.69, 0.79))
	page.add_child(subtitle)

	var status_panel := _panel()
	page.add_child(status_panel)
	var status := VBoxContainer.new()
	status_panel.add_child(status)
	lord_label = _label("Lord Level 1  •  EXP 0/150", 17, Color(0.96, 0.87, 0.64))
	gold_label = _label("Gold: 500", 15, Color(0.98, 0.82, 0.35))
	status.add_child(lord_label)
	status.add_child(gold_label)

	var world_panel := _panel()
	page.add_child(world_panel)
	var world := VBoxContainer.new()
	world_panel.add_child(world)
	world.add_child(_label("THE CURSED WILDS", 18, Color(0.76, 0.86, 0.78)))
	world.add_child(_label("A misty frontier where young Hunters test their strength.", 13))
	var world_art := ColorRect.new()
	world_art.custom_minimum_size = Vector2(0, 112)
	world_art.color = Color(0.09, 0.17, 0.15)
	world.add_child(world_art)
	var scenery := Label.new()
	scenery.text = "  ▲   ♠      ▲       ☾       ♠    ▲\n\n       SLIME GROVE  •  REGION LEVEL 1–10"
	scenery.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scenery.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scenery.add_theme_font_size_override("font_size", 16)
	scenery.add_theme_color_override("font_color", Color(0.78, 0.88, 0.72))
	world_art.add_child(scenery)
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var squad_panel := _panel()
	page.add_child(squad_panel)
	var squad := VBoxContainer.new()
	squad_panel.add_child(squad)
	squad.add_child(_label("HUNTER SQUAD", 18, Color(0.91, 0.78, 0.48)))
	roster_label = _label("", 14)
	squad.add_child(roster_label)
	hunt_label = _label("Auto-hunting: Active", 13, Color(0.52, 0.85, 0.62))
	squad.add_child(hunt_label)
	var actions := HBoxContainer.new()
	squad.add_child(actions)
	var recruit_button := _button("Recruit Hunter  •  100 G")
	recruit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recruit_button.pressed.connect(_on_recruit_pressed)
	actions.add_child(recruit_button)
	hunt_button = _button("Pause Hunt")
	hunt_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hunt_button.pressed.connect(_on_hunt_toggle)
	actions.add_child(hunt_button)

	var event_panel := _panel()
	page.add_child(event_panel)
	var event_box := VBoxContainer.new()
	event_panel.add_child(event_box)
	event_box.add_child(_label("KINGDOM EVENT", 18, Color(0.91, 0.78, 0.48)))
	event_label = _label("", 14)
	event_box.add_child(event_label)
	var event_button := _button("Challenge Event Boss")
	event_button.pressed.connect(_on_event_boss_pressed)
	event_box.add_child(event_button)

	var inventory_panel := _panel()
	page.add_child(inventory_panel)
	var inv := VBoxContainer.new()
	inventory_panel.add_child(inv)
	inv.add_child(_label("MATERIAL STORAGE", 18, Color(0.91, 0.78, 0.48)))
	inventory_label = _label("", 14)
	inv.add_child(inventory_label)
	var sell_button := _button("Sell gathered materials")
	sell_button.pressed.connect(_on_sell_pressed)
	inv.add_child(sell_button)

	var feed_panel := _panel()
	page.add_child(feed_panel)
	var feed := VBoxContainer.new()
	feed_panel.add_child(feed)
	feed.add_child(_label("KINGDOM LOG", 18, Color(0.91, 0.78, 0.48)))
	feed_label = _label("Your story begins here.", 13)
	feed_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feed.add_child(feed_label)

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.095, 0.135, 0.96)
	style.border_color = Color(0.30, 0.27, 0.20)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _label(value: String, font_size: int = 14, color: Color = Color(0.83, 0.87, 0.92)) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 44)
	button.add_theme_font_size_override("font_size", 13)
	return button

func _add_hunter(hunter_name: String, hunter_class: String, grade: String) -> void:
	hunters.append({
		"name": hunter_name,
		"class": hunter_class,
		"grade": grade,
		"level": 1,
		"xp": 0,
		"power": 10
	})

func _on_hunt_tick() -> void:
	if not hunt_active or hunters.is_empty():
		return
	hunt_count += 1
	var lead: Dictionary = hunters[0]
	lead["xp"] = int(lead["xp"]) + 18
	var need := _hunter_xp_needed(int(lead["level"]))
	if int(lead["xp"]) >= need and int(lead["level"]) < 100:
		lead["xp"] = int(lead["xp"]) - need
		lead["level"] = int(lead["level"]) + 1
		lead["power"] = int(lead["power"]) + 3
		_log("%s reached Hunter Level %d!" % [lead["name"], lead["level"]])
	lord_xp += 8
	var lord_need := _lord_xp_needed()
	if lord_xp >= lord_need and lord_level < 100:
		lord_xp -= lord_need
		lord_level += 1
		_log("Lord Level increased to %d!" % lord_level)
	_drop_loot()
	_refresh_ui()

func _drop_loot() -> void:
	var roll := randi_range(0, 99)
	if roll < 48:
		inventory["Slime Gel"] = int(inventory["Slime Gel"]) + 1
	elif roll < 70:
		inventory["Iron Ore"] = int(inventory["Iron Ore"]) + 1
	elif roll < 84:
		inventory["Healing Herb"] = int(inventory["Healing Herb"]) + 1
	else:
		inventory["Wolf Fang"] = int(inventory["Wolf Fang"]) + 1
	event_progress += 1

func _on_recruit_pressed() -> void:
	if hunters.size() >= MAX_HUNTERS:
		_log("Hunter roster is full. Upgrade the Castle in a future update.")
		return
	if gold < 100:
		_log("Not enough Gold to recruit a Hunter.")
		return
	gold -= 100
	var names := ["Borin", "Mira", "Kael", "Seren", "Darius", "Nyla", "Orin", "Vera"]
	var classes := ["Warrior", "Mage", "Archer", "Assassin"]
	var grades := ["F", "E", "D", "C", "B"]
	var grade := grades[randi_range(0, grades.size() - 1)]
	var hunter_name := names[randi_range(0, names.size() - 1)]
	_add_hunter(hunter_name, classes[randi_range(0, classes.size() - 1)], grade)
	_log("%s the %s (%s Rank) joined your kingdom." % [hunter_name, hunters[-1]["class"], grade])
	_refresh_ui()

func _on_hunt_toggle() -> void:
	hunt_active = not hunt_active
	if hunt_active:
		timer.start()
		_log("Auto-hunting resumed.")
	else:
		timer.stop()
		_log("Auto-hunting paused.")
	_refresh_ui()

func _on_event_boss_pressed() -> void:
	if hunters.size() < 2:
		_log("Recruit at least 2 Hunters before challenging the event boss.")
		return
	var squad_power := 0
	for hunter in hunters:
		squad_power += int(hunter["power"])
	if squad_power >= 25:
		gold += 150
		inventory["Wolf Fang"] = int(inventory["Wolf Fang"]) + 3
		_log("Event Boss defeated! +150 Gold and 3 Wolf Fangs.")
	else:
		_log("Your squad needs more power. Keep hunting and leveling.")
	_refresh_ui()

func _on_sell_pressed() -> void:
	var sold := 0
	for item_name in inventory.keys():
		sold += int(inventory[item_name])
		inventory[item_name] = 0
	if sold == 0:
		_log("No materials to sell yet.")
	else:
		var earned := sold * 8
		gold += earned
		_log("Sold %d materials for %d Gold." % [sold, earned])
	_refresh_ui()

func _hunter_xp_needed(level: int) -> int:
	return XP_BASE + level * 35

func _lord_xp_needed() -> int:
	return XP_BASE + lord_level * 50

func _refresh_ui() -> void:
	if not is_instance_valid(lord_label):
		return
	lord_label.text = "Lord Level %d  •  EXP %d/%d" % [lord_level, lord_xp, _lord_xp_needed()]
	gold_label.text = "Gold: %d" % gold
	var roster := ""
	for i in range(hunters.size()):
		var hunter: Dictionary = hunters[i]
		roster += "%s  •  %s  •  Rank %s  •  Lv.%d\n" % [hunter["name"], hunter["class"], hunter["grade"], hunter["level"]]
	roster_label.text = roster + "Roster: %d/%d Hunters" % [hunters.size(), MAX_HUNTERS]
	hunt_label.text = "Auto-hunting: %s  •  Defeated: %d" % ["Active" if hunt_active else "Paused", hunt_count]
	hunt_button.text = "Pause Hunt" if hunt_active else "Resume Hunt"
	event_label.text = "%s\nProgress: %d monster defeats\nReward: Gold + rare materials" % [current_event, event_progress]
	inventory_label.text = "Slime Gel: %d   Iron Ore: %d\nWolf Fang: %d   Healing Herb: %d" % [inventory["Slime Gel"], inventory["Iron Ore"], inventory["Wolf Fang"], inventory["Healing Herb"]]

func _log(message: String) -> void:
	if is_instance_valid(feed_label):
		feed_label.text = message + "\n" + feed_label.text
