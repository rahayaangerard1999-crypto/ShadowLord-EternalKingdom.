extends Node3D
signal invasion_started(wave: int)
signal invasion_ended(wave: int)
const MonsterScript = preload("res://scripts/monster_ecology.gd")
var wave := 0
var active := false
var _timer := 95.0
var _wave_duration := 0.0

func _process(delta: float) -> void:
	if active:
		_wave_duration -= delta
		if _wave_duration <= 0.0 or _count_invaders() == 0:
			active = false
			invasion_ended.emit(wave)
			_timer = 150.0
		return
	_timer -= delta
	if _timer <= 0.0:
		_start_invasion()

func _start_invasion() -> void:
	wave += 1
	active = true
	_wave_duration = 100.0
	invasion_started.emit(wave)
	var count := mini(3 + wave, 12)
	for i in range(count):
		var monster := MonsterScript.new()
		monster.species = "Kingdom Invader"
		monster.faction = "demon"
		monster.level = 2 + wave
		monster.max_hp = 95 + wave * 18
		monster.attack_damage = 10 + wave * 2
		monster.xp_reward = 45 + wave * 8
		monster.coin_reward = 12 + wave * 2
		add_child(monster)
		monster.global_position = Vector3(randf_range(-24.0, 24.0), 0, randf_range(56.0, 76.0))
	if wave % 3 == 0:
		var boss := MonsterScript.new()
		boss.species = "Eternal Warbringer"
		boss.faction = "demon"
		boss.level = 8 + wave
		boss.max_hp = 900 + wave * 100
		boss.attack_damage = 32 + wave * 3
		boss.xp_reward = 500
		boss.coin_reward = 250
		boss.is_boss = true
		add_child(boss)
		boss.global_position = Vector3(0, 0, 68)

func _count_invaders() -> int:
	var count := 0
	for monster in get_tree().get_nodes_in_group("monsters"):
		if is_instance_valid(monster) and str(monster.get("species")).contains("Invader") or (is_instance_valid(monster) and str(monster.get("species")) == "Eternal Warbringer"):
			count += 1
	return count
