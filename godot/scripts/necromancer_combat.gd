extends Node
class_name NecromancerCombat

signal mana_changed(current_mana: int)
signal attack_performed(skill_name: String, target_count: int)

var _cooldowns: Dictionary = {"basic": 0.0, "soul_bolt": 0.0, "dark_nova": 0.0, "specialization": 0.0}

func _process(delta: float) -> void:
	for key in _cooldowns:
		_cooldowns[key] = maxf(0.0, float(_cooldowns[key]) - delta)

func basic_attack(origin: Node3D) -> bool:
	if float(_cooldowns["basic"]) > 0.0 or not is_instance_valid(origin):
		return false
	var target := _nearest_monster(origin.global_position, 5.0)
	if target == null:
		return false
	_cooldowns["basic"] = 1.1
	var damage := 35 + PlayerProgression.level * 3 + PlayerProgression.weapon_damage_bonus
	damage = int(round(float(damage) * (1.0 + PlayerProgression.level * 0.0)))
	_damage(target, damage, origin)
	attack_performed.emit("Basic Attack", 1)
	return true

func cast_soul_bolt(origin: Node3D) -> bool:
	if not PlayerProgression.awakened or float(_cooldowns["soul_bolt"]) > 0.0 or not is_instance_valid(origin):
		return false
	var target := _nearest_monster(origin.global_position, 12.0)
	if target == null or not PlayerProgression.spend_mana(15):
		return false
	_cooldowns["soul_bolt"] = 3.0
	var damage := 70 + PlayerProgression.level * 7 + PlayerProgression.weapon_damage_bonus
	_damage(target, damage, origin)
	mana_changed.emit(PlayerProgression.mana)
	attack_performed.emit("Soul Bolt", 1)
	return true

func cast_dark_nova(origin: Node3D) -> bool:
	if not PlayerProgression.awakened or float(_cooldowns["dark_nova"]) > 0.0 or not is_instance_valid(origin):
		return false
	var targets := _monsters_in_radius(origin.global_position, 6.0)
	if targets.is_empty() or not PlayerProgression.spend_mana(25):
		return false
	_cooldowns["dark_nova"] = 9.0
	for target in targets:
		_damage(target, 45 + PlayerProgression.level * 5 + PlayerProgression.weapon_damage_bonus, origin)
	mana_changed.emit(PlayerProgression.mana)
	attack_performed.emit("Dark Nova", targets.size())
	return true

func cast_specialization(origin: Node3D) -> bool:
	if PlayerProgression.specialization.is_empty() or float(_cooldowns["specialization"]) > 0.0:
		return false
	match PlayerProgression.specialization:
		"Shadow Monarch":
			var army := get_tree().get_first_node_in_group("shadow_army")
			if army == null or army.shadows.is_empty() or not PlayerProgression.spend_mana(30):
				return false
			army.set_formation("hunt")
			army.auto_farm = true
			_cooldowns["specialization"] = 20.0
			attack_performed.emit("Monarch Command", army.shadows.size())
			return true
		"Plague Necromancer":
			var targets := _monsters_in_radius(origin.global_position, 7.0)
			if targets.is_empty() or not PlayerProgression.spend_mana(35):
				return false
			for target in targets:
				target.apply_poison(origin, maxi(8, PlayerProgression.level * 2), 5.0)
				_damage(target, 15 + PlayerProgression.level * 2, origin)
			_cooldowns["specialization"] = 18.0
			attack_performed.emit("Plague", targets.size())
			return true
	return false

func _nearest_monster(position: Vector3, max_range: float) -> Node3D:
	var nearest: Node3D
	var nearest_distance := max_range
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if candidate is Node3D and is_instance_valid(candidate):
			var distance := position.distance_to(candidate.global_position)
			if distance <= nearest_distance:
				nearest = candidate
				nearest_distance = distance
	return nearest

func _monsters_in_radius(position: Vector3, radius: float) -> Array[Node3D]:
	var result: Array[Node3D] = []
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if candidate is Node3D and is_instance_valid(candidate) and position.distance_to(candidate.global_position) <= radius:
			result.append(candidate)
	return result

func _damage(target: Node, amount: int, source: Node) -> void:
	if target.has_method("take_damage"):
		target.take_damage(maxi(1, amount), source)

