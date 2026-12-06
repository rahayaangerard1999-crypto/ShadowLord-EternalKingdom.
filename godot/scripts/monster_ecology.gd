extends Node3D
class_name ShadowMonster
signal defeated(monster: Node3D, killer: Node)
@export var species := "Forest Slime"
@export var faction := "slime"
@export var level := 1
@export var max_hp := 55
@export var attack_damage := 7
@export var xp_reward := 28
@export var coin_reward := 6
@export var is_boss := false
@export var can_be_shadow := true
var hp := 55
var hunger := 100.0
var home_position := Vector3.ZERO
var target: Node3D
var attack_clock := 0.0
var think_clock := 0.0
var breed_clock := 0.0
var poison_clock := 0.0
var poison_damage := 0
var poison_source: Node
var poison_remaining := 0.0
var hunt_xp := 0
var evolution_stage := 0
var starvation_clock := 0.0
var is_alpha := false
var alpha_check_clock := 0.0
@export var territory_radius := 18.0
@export var territory_origin := Vector3.ZERO
@export var has_territory_origin := false
var patrol_target := Vector3.ZERO
var patrol_clock := 0.0
var _body: MeshInstance3D

func _ready() -> void:
	add_to_group("monsters")
	hp = max_hp
	home_position = territory_origin if has_territory_origin else global_position
	breed_clock = randf_range(30.0, 65.0)
	_build_visual()

func _process(delta: float) -> void:
	attack_clock = maxf(0.0, attack_clock - delta)
	think_clock -= delta
	hunger = maxf(0.0, hunger - delta * 0.12)
	if poison_damage > 0:
		var active_poison_delta := minf(delta, poison_remaining)
		poison_clock -= active_poison_delta
		poison_remaining = maxf(0.0, poison_remaining - delta)
		while poison_clock <= 0.0 and active_poison_delta > 0.0:
			take_damage(poison_damage, poison_source)
			poison_clock += 1.0
			if hp <= 0:
				break
		if poison_remaining <= 0.0 or hp <= 0:
			poison_damage = 0
			poison_source = null
	if think_clock <= 0.0:
		think_clock = 0.7
		_update_alpha_status()
		_choose_target()
	if is_instance_valid(target) and home_position.distance_to(target.global_position) > territory_radius * 1.35:
		target = null
	_ecology(delta)
	if not is_instance_valid(target):
		_patrol_territory(delta)
	if is_instance_valid(target):
		var distance := global_position.distance_to(target.global_position)
		if distance > 1.7:
			var direction := (target.global_position - global_position).normalized()
			global_position += direction * (1.1 + minf(1.8, level * 0.025)) * delta
			look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z))
		elif attack_clock <= 0.0:
			attack_clock = 1.8
			if target.is_in_group("monsters") and target.has_method("take_damage"):
				target.take_damage(maxi(1, attack_damage), self)
				if is_instance_valid(target) and int(target.get("hp")) <= 0:
					hunger = minf(100.0, hunger + 48.0)
					hunt_xp += 1
					if hunt_xp >= 3:
						hunt_xp = 0
						level += 1
						max_hp += 8
						attack_damage += 2
						hp = min(max_hp, hp + 8)
						_evolve_if_ready()
			elif target.is_in_group("shadows"):
				var army := get_tree().get_first_node_in_group("shadow_army")
				if army != null:
					army.damage_shadow(target, attack_damage)
			elif target.is_in_group("players"):
				PlayerProgression.take_damage(attack_damage)

func _choose_target() -> void:
	target = null
	var best := 9.0 if not is_boss else 20.0
	# Hungry monsters prioritize prey rather than attacking the player.
	if hunger < 60.0:
		var food := _nearest_other_monster()
		if food != null:
			target = food
			best = global_position.distance_to(food.global_position)
	# Nearby allies share the enemy they are already engaging, creating pack fights.
	if hunger >= 60.0:
		var pack_target := _nearby_pack_target()
		if pack_target != null:
			target = pack_target
			best = global_position.distance_to(pack_target.global_position)
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if candidate == self or not is_instance_valid(candidate):
			continue
		var other := candidate as Node3D
		if other == null or str(other.get("faction")) == faction:
			continue
		if home_position.distance_to(other.global_position) > territory_radius:
			continue
		var distance := global_position.distance_to(other.global_position)
		if distance < best and (target == null or hunger >= 60.0):
			target = other
			best = distance
	if hunger >= 60.0:
		for shadow in get_tree().get_nodes_in_group("shadows"):
			if not is_instance_valid(shadow):
				continue
			var shadow_node := shadow as Node3D
			if home_position.distance_to(shadow_node.global_position) > territory_radius:
				continue
			var shadow_distance := global_position.distance_to(shadow_node.global_position)
			if shadow_distance < best:
				target = shadow_node
				best = shadow_distance
		var player := get_tree().get_first_node_in_group("players") as Node3D
		if is_instance_valid(player) and home_position.distance_to(player.global_position) <= territory_radius and global_position.distance_to(player.global_position) < best + 4.0:
			target = player

func _update_alpha_status() -> void:
	alpha_check_clock -= 0.7
	if alpha_check_clock > 0.0:
		return
	alpha_check_clock = 4.0
	var strongest := self
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if candidate == self or not is_instance_valid(candidate) or str(candidate.get("faction")) != faction:
			continue
		var ally := candidate as Node3D
		if ally == null or home_position.distance_to(ally.global_position) > territory_radius:
			continue
		var candidate_power := int(candidate.get("level")) * 100 + int(candidate.get("attack_damage"))
		var strongest_power := int(strongest.get("level")) * 100 + int(strongest.get("attack_damage"))
		if candidate_power > strongest_power:
			strongest = candidate
	is_alpha = strongest == self
	var labels := get_children().filter(func(child): return child is Label3D)
	if not labels.is_empty():
		(labels[0] as Label3D).text = "%s%s Lv.%d" % ["Alpha " if is_alpha else "", species, level]

func _nearby_pack_target() -> Node3D:
	var shared_target: Node3D
	var best := 14.0
	for ally in get_tree().get_nodes_in_group("monsters"):
		if ally == self or not is_instance_valid(ally) or str(ally.get("faction")) != faction:
			continue
		var ally_node := ally as Node3D
		if ally_node == null or global_position.distance_to(ally_node.global_position) > 12.0:
			continue
		if home_position.distance_to(ally_node.global_position) > territory_radius:
			continue
		var ally_target := ally_node.get("target") as Node3D
		if not is_instance_valid(ally_target) or str(ally_target.get("faction")) == faction:
			continue
		var distance := global_position.distance_to(ally_target.global_position)
		if distance < best:
			best = distance
			shared_target = ally_target
	return shared_target

func _patrol_territory(delta: float) -> void:
	patrol_clock -= delta
	if patrol_clock <= 0.0 or global_position.distance_to(patrol_target) < 1.0:
		patrol_clock = randf_range(3.0, 7.0)
		var angle := randf_range(0.0, TAU)
		var radius := randf_range(2.0, territory_radius * 0.8)
		patrol_target = home_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
	var direction := patrol_target - global_position
	direction.y = 0.0
	if direction.length() > 0.2:
		global_position += direction.normalized() * 0.65 * delta
		look_at(Vector3(patrol_target.x, global_position.y, patrol_target.z))

func _ecology(delta: float) -> void:
	if hunger <= 0.0:
		starvation_clock -= delta
		if starvation_clock <= 0.0:
			starvation_clock = 2.0
			take_damage(2, null)
	else:
		starvation_clock = 0.0
	breed_clock -= delta
	if breed_clock <= 0.0 and hunger > 65.0 and level >= 2 and get_tree().get_nodes_in_group("monsters").size() < 35:
		breed_clock = randf_range(60.0, 100.0)
		_reproduce()

func _nearest_other_monster() -> Node3D:
	var nearest: Node3D
	var best := 22.0
	for candidate in get_tree().get_nodes_in_group("monsters"):
		if candidate == self or not is_instance_valid(candidate):
			continue
		var node := candidate as Node3D
		if node == null or str(node.get("faction")) == faction:
			continue
		if home_position.distance_to(node.global_position) > territory_radius:
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance < best:
			best = distance
			nearest = node
	return nearest

func _reproduce() -> void:
	var child := ShadowMonster.new()
	child.species = species
	child.faction = faction
	child.level = maxi(1, level - 1)
	child.max_hp = maxi(20, int(max_hp * 0.65))
	child.attack_damage = maxi(2, int(attack_damage * 0.7))
	child.xp_reward = xp_reward
	child.coin_reward = coin_reward
	child.evolution_stage = evolution_stage
	child.territory_radius = territory_radius
	child.territory_origin = home_position
	child.has_territory_origin = true
	child.hunger = 75.0
	if not is_instance_valid(get_parent()):
		return
	child.global_position = global_position + Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
	get_parent().add_child(child)
	hunger -= 25.0

func _evolve_if_ready() -> void:
	var next_stage := 0
	if level >= 10:
		next_stage = 2
	elif level >= 5:
		next_stage = 1
	if next_stage <= evolution_stage:
		return
	evolution_stage = next_stage
	max_hp = int(round(float(max_hp) * 1.35))
	attack_damage = int(round(float(attack_damage) * 1.3))
	hp = max_hp
	match faction:
		"beast":
			species = "Dire " + species if evolution_stage == 1 else "Ancient " + species
		"undead":
			species = "Armored " + species if evolution_stage == 1 else "Death Knight"
		"demon":
			species = "Greater " + species if evolution_stage == 1 else "Abyssal " + species
		_:
			species = "Elder " + species if evolution_stage == 1 else "Primal " + species
	if is_instance_valid(_body):
		var material := _body.material_override as StandardMaterial3D
		if material != null:
			material.emission_enabled = true
			material.emission = material.albedo_color * 0.45
		var labels := get_children().filter(func(child): return child is Label3D)
		if not labels.is_empty():
			(labels[0] as Label3D).text = "%s Lv.%d" % [species, level]

func take_damage(amount: int, source: Node = null) -> void:
	if hp <= 0:
		return
	hp -= maxi(1, amount)
	if hp <= 0:
		hp = 0
		_die(source)

func apply_poison(source: Node, damage: int, duration: float) -> void:
	poison_source = source
	poison_damage = maxi(1, damage)
	poison_clock = 1.0
	poison_remaining = maxf(0.0, duration)

func _die(source: Node) -> void:
	if source != null and source.is_in_group("players"):
		PlayerProgression.add_xp(xp_reward)
		PlayerProgression.add_gold(coin_reward)
		PlayerProgression.add_item(_drop_id(), 1)
		if PlayerProgression.awakened and can_be_shadow:
			var army := get_tree().get_first_node_in_group("shadow_army")
			if army != null and army.has_method("raise_shadow"):
				army.raise_shadow(species, faction, level, max_hp, attack_damage, evolution_stage)
	defeated.emit(self, source)
	queue_free()

func _drop_id() -> String:
	match faction:
		"beast": return "beast_material"
		"undead": return "bone_fragment"
		"demon": return "demon_core"
		_: return "slime_gel"

func _build_visual() -> void:
	var body_material := StandardMaterial3D.new()
	var detail_material := StandardMaterial3D.new()
	var glow_material := StandardMaterial3D.new()
	body_material.roughness = 0.68
	detail_material.roughness = 0.48
	detail_material.metallic = 0.28
	glow_material.emission_enabled = true
	glow_material.emission_energy_multiplier = 1.7
	match faction:
		"beast":
			body_material.albedo_color = Color(0.34, 0.25, 0.16)
			detail_material.albedo_color = Color(0.15, 0.10, 0.075)
			glow_material.albedo_color = Color(0.95, 0.55, 0.18)
			glow_material.emission = Color(0.65, 0.20, 0.035)
		"undead":
			body_material.albedo_color = Color(0.47, 0.53, 0.55)
			detail_material.albedo_color = Color(0.12, 0.14, 0.19)
			glow_material.albedo_color = Color(0.25, 0.90, 0.75)
			glow_material.emission = Color(0.08, 0.75, 0.62)
		"demon":
			body_material.albedo_color = Color(0.34, 0.055, 0.09)
			detail_material.albedo_color = Color(0.10, 0.035, 0.055)
			glow_material.albedo_color = Color(1.0, 0.28, 0.08)
			glow_material.emission = Color(0.95, 0.10, 0.025)
		_:
			body_material.albedo_color = Color(0.08, 0.43, 0.34, 0.88)
			body_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			detail_material.albedo_color = Color(0.035, 0.18, 0.16)
			glow_material.albedo_color = Color(0.25, 1.0, 0.76)
			glow_material.emission = Color(0.06, 0.95, 0.58)
	var size_scale := 1.35 if is_boss else 1.0
	_body = MeshInstance3D.new()
	_body.name = "MonsterBody"
	_body.material_override = body_material
	_body.scale = Vector3.ONE * size_scale
	add_child(_body)

	if faction == "beast":
		var torso := CapsuleMesh.new()
		torso.radius = 0.43
		torso.height = 1.55
		_body.mesh = torso
		_body.rotation.z = PI * 0.5
		_body.position.y = 0.78 * size_scale
		_add_monster_part(SphereMesh.new(), Vector3(0, 0.92, -0.66), body_material, Vector3(0.72, 0.72, 0.78))
		var muzzle := _add_monster_part(_make_spike(0.75, 0.28), Vector3(0, 0.88, -1.02), detail_material, Vector3(0.38, 0.38, 0.38))
		muzzle.rotation.x = PI * 0.5
		var tail_tip := _add_monster_part(_make_spike(0.9, 0.24), Vector3(0, 0.58, 0.85), detail_material, Vector3(0.28, 0.28, 0.68))
		tail_tip.rotation.x = -PI * 0.5
		for side in [-1.0, 1.0]:
			for fore_aft in [-1.0, 1.0]:
				var leg := CapsuleMesh.new()
				leg.radius = 0.12
				leg.height = 0.62
				_add_monster_part(leg, Vector3(side * 0.29, 0.34, fore_aft * 0.42), detail_material, Vector3.ONE)
		for side in [-1.0, 1.0]:
			_add_monster_part(SphereMesh.new(), Vector3(side * 0.22, 1.05, -0.82), glow_material, Vector3(0.12, 0.09, 0.08))
	elif faction == "undead":
		var torso := CapsuleMesh.new()
		torso.radius = 0.36
		torso.height = 1.35
		_body.mesh = torso
		_body.position.y = 0.86 * size_scale
		_add_monster_part(SphereMesh.new(), Vector3(0, 1.75, 0), body_material, Vector3(0.72, 0.72, 0.68))
		var rib := TorusMesh.new()
		rib.inner_radius = 0.25
		rib.outer_radius = 0.34
		for rib_index in range(3):
			_add_monster_part(rib, Vector3(0, 1.12 - float(rib_index) * 0.19, -0.02), detail_material, Vector3(1.0, 0.82, 0.72))
		for side in [-1.0, 1.0]:
			_add_monster_part(_make_spike(0.22, 0.11), Vector3(side * 0.14, 1.84, -0.19), glow_material, Vector3(0.10, 0.10, 0.10))
			_add_monster_part(CapsuleMesh.new(), Vector3(side * 0.47, 1.02, 0), detail_material, Vector3(0.55, 0.95, 0.55))
	elif faction == "demon":
		var torso := CapsuleMesh.new()
		torso.radius = 0.43
		torso.height = 1.55
		_body.mesh = torso
		_body.position.y = 0.90 * size_scale
		_add_monster_part(SphereMesh.new(), Vector3(0, 1.82, 0), body_material, Vector3(0.72, 0.80, 0.72))
		for side in [-1.0, 1.0]:
			var horn := _make_spike(0.75, 0.19)
			var horn_node := _add_monster_part(horn, Vector3(side * 0.25, 2.35, 0.04), detail_material, Vector3.ONE)
			horn_node.rotation.z = side * -0.42
			var wing := PrismMesh.new()
			wing.size = Vector3(0.85, 1.25, 0.16)
			var wing_node := _add_monster_part(wing, Vector3(side * 0.63, 1.35, 0.18), detail_material, Vector3.ONE)
			wing_node.rotation.z = side * 0.32
			_add_monster_part(SphereMesh.new(), Vector3(side * 0.13, 1.88, -0.22), glow_material, Vector3(0.13, 0.10, 0.08))
	else:
		var slime := SphereMesh.new()
		slime.radius = 0.68
		slime.height = 1.20
		_body.mesh = slime
		_body.position.y = 0.64 * size_scale
		_body.scale = Vector3(1.0, 0.82, 1.0) * size_scale
		_add_monster_part(SphereMesh.new(), Vector3(-0.23, 0.76, -0.43), glow_material, Vector3(0.14, 0.14, 0.10))
		_add_monster_part(SphereMesh.new(), Vector3(0.23, 0.76, -0.43), glow_material, Vector3(0.14, 0.14, 0.10))
		_add_monster_part(SphereMesh.new(), Vector3(0, 0.30, -0.48), detail_material, Vector3(0.22, 0.08, 0.10))

	var label := Label3D.new()
	label.text = "%s Lv.%d" % [species, level]
	label.position.y = (2.35 if is_boss else 2.0)
	label.font_size = 22 if not is_boss else 28
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.88, 0.64)
	add_child(label)


func _make_spike(height: float, radius: float) -> CylinderMesh:
	var spike := CylinderMesh.new()
	spike.top_radius = 0.0
	spike.bottom_radius = radius
	spike.height = height
	spike.radial_segments = 6
	return spike

func _add_monster_part(mesh: Mesh, at: Vector3, material: Material, part_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.scale = part_scale
	part.material_override = material
	add_child(part)
	return part
