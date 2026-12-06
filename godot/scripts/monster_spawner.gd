extends Node3D
## Spawns a small starter ecosystem outside Desa Elarion and maintains its population.
const MonsterScript = preload("res://scripts/monster_ecology.gd")
var spawn_points: Array[Vector3] = [
	Vector3(-12, 0, 28), Vector3(-7, 0, 34), Vector3(8, 0, 29),
	Vector3(14, 0, 36), Vector3(-17, 0, 42), Vector3(3, 0, 48),
	Vector3(18, 0, 51), Vector3(-23, 0, 33)
]
var _spawn_timer := 0.0

func _ready() -> void:
	for i in range(spawn_points.size()):
		_spawn_monster(i)
	_spawn_timer = 15.0

func _process(delta: float) -> void:
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	_spawn_timer = 18.0
	var count := get_tree().get_nodes_in_group("monsters").size()
	if count < 12:
		_spawn_monster(randi_range(0, spawn_points.size() - 1))

func _spawn_monster(index: int) -> void:
	var monster := MonsterScript.new()
	var kind := index % 4
	match kind:
		0:
			monster.species = "Forest Slime"
			monster.faction = "slime"
			monster.max_hp = 55
			monster.attack_damage = 6
			monster.xp_reward = 25
			monster.coin_reward = 5
		1:
			monster.species = "Whispering Wolf"
			monster.faction = "beast"
			monster.max_hp = 85
			monster.attack_damage = 10
			monster.xp_reward = 42
			monster.coin_reward = 9
		2:
			monster.species = "Fallen Skeleton"
			monster.faction = "undead"
			monster.max_hp = 95
			monster.attack_damage = 12
			monster.xp_reward = 50
			monster.coin_reward = 11
		3:
			monster.species = "Ash Demon"
			monster.faction = "demon"
			monster.max_hp = 130
			monster.attack_damage = 15
			monster.xp_reward = 75
			monster.coin_reward = 18
	monster.level = randi_range(1, 3)
	monster.max_hp += monster.level * 8
	monster.attack_damage += monster.level
	add_child(monster)
	monster.global_position = spawn_points[index] + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0))
