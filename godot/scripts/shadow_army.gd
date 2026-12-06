extends Node3D
class_name ShadowArmy
signal army_changed
enum Formation { FOLLOW, GUARD, HUNT }
var formation := Formation.FOLLOW
var patrol_radius := 24.0
var auto_farm := true
var shadows: Array[Dictionary] = []
var _units: Array[Node3D] = []
var _player: Node3D
var _command_timer := 0.0

func _ready() -> void:
	add_to_group("shadow_army")
	_player = get_tree().get_first_node_in_group("players") as Node3D

func _process(delta: float) -> void:
	_command_timer = maxf(0.0, _command_timer - delta)
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("players") as Node3D
	for i in range(_units.size()):
		var unit := _units[i]
		if not is_instance_valid(unit):
			continue
		var offset := Vector3(sin(float(i) * 2.4), 0, cos(float(i) * 2.4)) * (2.0 + float(i % 3))
		var destination := _player.global_position + offset
		if formation == Formation.GUARD:
			destination = global_position + offset * 1.8
		elif formation == Formation.HUNT and auto_farm:
			var prey := _nearest_monster(unit.global_position)
			if prey != null and unit.global_position.distance_to(prey.global_position) < patrol_radius:
				destination = prey.global_position
		unit.global_position = unit.global_position.lerp(destination, clampf(delta * 2.8, 0.0, 1.0))

func raise_shadow(species: String, faction: String, monster_level: int, monster_hp: int) -> bool:
	if not PlayerProgression.awakened or shadows.size() >= _max_slots():
		return false
	var shadow := {"species": species, "faction": faction, "level": monster_level, "hp": monster_hp, "max_hp": monster_hp, "xp": 0, "dead": false, "rarity": "Common"}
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
	var unit := Node3D.new()
	unit.name = "Shadow_" + species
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
	tag.text = "%s • %s" % [species, shadow["rarity"]]
	tag.position.y = 2.0
	tag.font_size = 18
	unit.add_child(tag)
	add_child(unit)
	_units.append(unit)
	army_changed.emit()
	return true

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

func _max_slots() -> int:
	return 3 + int(PlayerProgression.level / 10)
