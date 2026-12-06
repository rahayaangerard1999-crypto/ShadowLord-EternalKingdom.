extends Node3D
class_name ShadowArmy
signal army_changed
enum Formation { FOLLOW, GUARD, HUNT }
const SAVE_PATH := "user://shadow_army.cfg"
var formation := Formation.FOLLOW
var patrol_radius := 24.0
var auto_farm := true
var shadows: Array[Dictionary] = []
var _units: Array[Node3D] = []
var _player: Node3D
var _attack_timers: Dictionary = {}

func _ready() -> void:
	add_to_group("shadow_army")
	_player = get_tree().get_first_node_in_group("players") as Node3D
	_load_army()

func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("players") as Node3D
	for i in range(_units.size() - 1, -1, -1):
		var unit := _units[i]
		if not is_instance_valid(unit):
			continue
		var offset := Vector3(sin(float(i) * 2.4), 0, cos(float(i) * 2.4)) * (2.0 + float(i % 3))
		var destination := _player.global_position + offset if is_instance_valid(_player) else global_position
		if formation == Formation.GUARD:
			destination = global_position + offset * 1.8
		var prey: Node3D
		if formation == Formation.HUNT and auto_farm:
			prey = _nearest_monster(unit.global_position)
			if prey != null and is_instance_valid(prey):
				destination = prey.global_position
				if unit.global_position.distance_to(prey.global_position) < 2.4:
					var key := unit.get_instance_id()
					var timer := float(_attack_timers.get(key, 0.0)) - delta
					if timer <= 0.0:
						timer = 1.6
						prey.take_damage(int(shadows[i].get("attack_damage", 8)) + int(shadows[i].get("level", 1)) * 4, unit)
						shadows[i]["xp"] = int(shadows[i].get("xp", 0)) + 8
						_check_shadow_level(i)
					_attack_timers[key] = timer
		unit.global_position = unit.global_position.lerp(destination, clampf(delta * 2.8, 0.0, 1.0))

func raise_shadow(species: String, faction: String, monster_level: int, monster_hp: int, monster_attack: int = 8, monster_evolution: int = 0) -> bool:
	if not PlayerProgression.awakened or shadows.size() >= _max_slots():
		return false
	var shadow := {"species": species, "faction": faction, "level": monster_level, "hp": monster_hp, "max_hp": monster_hp, "attack_damage": monster_attack, "evolution_stage": monster_evolution, "xp": 0, "dead": false, "rarity": "Common"}
	var roll := randi_range(0, 9999)
	if roll >= 9900:
		shadow["rarity"] = "Mythic"
	elif roll >= 9500:
		shadow["rarity"] = "Legendary"
	elif roll >= 8500:
		shadow["rarity"] = "Epic"
	elif roll >= 6000:
		shadow["rarity"] = "Rare"
	shadows.append(shadow)
	_spawn_shadow_unit(shadow)
	_save_army()
	army_changed.emit()
	return true

func _spawn_shadow_unit(shadow: Dictionary) -> void:
	var unit := Node3D.new()
	unit.name = "Shadow_" + str(shadow.get("species", "Unknown"))
	unit.add_to_group("shadows")
	var mesh := MeshInstance3D.new()
	var body := CapsuleMesh.new()
	body.radius = 0.42
	body.height = 1.7
	mesh.mesh = body
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.055, 0.22)
	mat.emission_enabled = true
	mat.emission = Color(0.18, 0.025, 0.42)
	mesh.material_override = mat
	mesh.position.y = 0.9
	unit.add_child(mesh)
	var tag := Label3D.new()
	tag.text = "%s • %s Lv.%d" % [shadow["species"], shadow["rarity"], shadow["level"]]
	tag.position.y = 2.0
	tag.font_size = 18
	unit.add_child(tag)
	add_child(unit)
	if is_instance_valid(_player):
		unit.global_position = _player.global_position + Vector3(randf_range(-2.0, 2.0), 0, randf_range(-2.0, 2.0))
	_units.append(unit)

func damage_shadow(unit: Node3D, amount: int) -> void:
	var index := _units.find(unit)
	if index < 0 or index >= shadows.size():
		return
	shadows[index]["hp"] = int(shadows[index].get("hp", 1)) - maxi(1, amount)
	if int(shadows[index]["hp"]) <= 0:
		# Shadow death is permanent: remove it from the roster and save immediately.
		shadows.remove_at(index)
		_units.remove_at(index)
		_attack_timers.erase(unit.get_instance_id())
		unit.queue_free()
		_save_army()
		army_changed.emit()
	else:
		_save_army()

func set_formation(value: String) -> void:
	match value.to_lower():
		"guard": formation = Formation.GUARD
		"hunt": formation = Formation.HUNT
		_: formation = Formation.FOLLOW
	army_changed.emit()

func _nearest_monster(from: Vector3) -> Node3D:
	var nearest: Node3D
	var best := patrol_radius
	for node in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(node) or not node is Node3D:
			continue
		var d := from.distance_to(node.global_position)
		if d < best:
			best = d
			nearest = node
	return nearest

func _check_shadow_level(index: int) -> void:
	var xp_needed := int(60.0 * pow(float(shadows[index].get("level", 1)), 1.25))
	if int(shadows[index].get("xp", 0)) >= xp_needed:
		shadows[index]["xp"] = int(shadows[index]["xp"]) - xp_needed
		shadows[index]["level"] = int(shadows[index]["level"]) + 1
		shadows[index]["max_hp"] = int(shadows[index]["max_hp"]) + 12
		shadows[index]["attack_damage"] = int(shadows[index].get("attack_damage", 8)) + 2
		shadows[index]["hp"] = int(shadows[index]["max_hp"])
		_save_army()

func _max_slots() -> int:
	return 3 + int(PlayerProgression.level / 10)

func _save_army() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("army", "shadows", shadows)
	cfg.save(SAVE_PATH)

func _load_army() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	var loaded: Array = cfg.get_value("army", "shadows", [])
	for entry in loaded:
		if entry is Dictionary and not bool(entry.get("dead", false)):
			shadows.append(entry)
			_spawn_shadow_unit(entry)
