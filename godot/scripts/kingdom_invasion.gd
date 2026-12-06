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
	var player := get_tree().get_first_node_in_group("players") as Node3D
	var assault_center := player.global_position if is_instance_valid(player) else Vector3.ZERO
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
		var angle := TAU * float(i) / float(count)
		var radius := randf_range(8.0, 11.0)
		monster.global_position = assault_center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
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
		boss.global_position = assault_center + Vector3(0, 0, 12)

func _count_invaders() -> int:
	var count := 0
	for monster in get_tree().get_nodes_in_group("monsters"):
		if not is_instance_valid(monster):
			continue
		var species_name := str(monster.get("species"))
		if species_name.contains("Invader") or species_name == "Eternal Warbringer":
			count += 1
	return count
