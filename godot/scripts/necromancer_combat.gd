extends Node
class_name NecromancerCombat

## Godot-side replacement for Unity's ShadowLordCombat.
## Monster scenes should join the "monsters" group and expose take_damage(amount, source).

signal mana_changed(current_mana: int)
signal attack_performed(skill_name: String, target_count: int)

@export var basic_damage: int = 35
@export var basic_range: float = 5.0
@export var soul_bolt_damage: int = 70
@export var soul_bolt_range: float = 12.0
@export var dark_nova_damage: int = 45
@export var dark_nova_radius: float = 6.0
@export var max_mana: int = 100
@export var mana: int = 100

var _cooldowns: Dictionary = {
	"basic": 0.0,
	"soul_bolt": 0.0,
	"dark_nova": 0.0,
	"specialization": 0.0
}

func _process(delta: float) -> void:
	for key in _cooldowns:
		_cooldowns[key] = maxf(0.0, float(_cooldowns[key]) - delta)

func basic_attack(origin: Node3D) -> bool:
	if not _ready_to_cast("basic", 1.1) or not is_instance_valid(origin):
		return false
	var target := _nearest_monster(origin.global_position, basic_range)
	if target == null:
		return false
	_cooldowns["basic"] = 1.1
	_damage(target, basic_damage + _player_level_bonus(origin))
	attack_performed.emit("Basic Attack", 1)
	return true

func cast_soul_bolt(origin: Node3D) -> bool:
	if not _ready_to_cast("soul_bolt", 3.0) or mana < 15 or not is_instance_valid(origin):
		return false
	var target := _nearest_monster(origin.global_position, soul_bolt_range)
	if target == null:
		return false
	mana -= 15
	_cooldowns["soul_bolt"] = 3.0
	_damage(target, soul_bolt_damage + _player_level_bonus(origin) * 2)
	mana_changed.emit(mana)
	attack_performed.emit("Soul Bolt", 1)
	return true

func cast_dark_nova(origin: Node3D) -> bool:
	if not _ready_to_cast("dark_nova", 9.0) or mana < 25 or not is_instance_valid(origin):
		return false
	var targets := _monsters_in_radius(origin.global_position, dark_nova_radius)
	if targets.is_empty():
		return false
	mana -= 25
	_cooldowns["dark_nova"] = 9.0
	for target in targets:
		_damage(target, dark_nova_damage + _player_level_bonus(origin))
	mana_changed.emit(mana)
	attack_performed.emit("Dark Nova", targets.size())
	return true

func restore_mana(amount: int) -> void:
	mana = mini(max_mana, mana + maxi(0, amount))
	mana_changed.emit(mana)

func _ready_to_cast(skill: String, cooldown: float) -> bool:
	return float(_cooldowns.get(skill, 0.0)) <= 0.0

func _nearest_monster(position: Vector3, max_range: float) -> Node3D:
	var nearest: Node3D
	var nearest_distance := max_range
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if not candidate is Node3D or not is_instance_valid(candidate):
			continue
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

func _damage(target: Node, amount: int) -> void:
	if target.has_method("take_damage"):
		target.take_damage(maxi(1, amount), get_parent())
	elif target.has_method("TakeDamage"):
		target.TakeDamage(maxi(1, amount))

func _player_level_bonus(_origin: Node3D) -> int:
	return 0
