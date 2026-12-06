extends RefCounted
class_name ShadowLordCharacterVisual

const CharacterDetails = preload("res://scripts/character_details.gd")

static func _mat(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.62
	return material

static func _part(root: Node3D, mesh: Mesh, at: Vector3, material: Material, part_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.scale = part_scale
	node.material_override = material
	root.add_child(node)
	return node

static func build(root: Node3D, role: String, size: float = 1.0, remote: bool = false) -> void:
	var skin := _mat(Color(0.78, 0.57, 0.42))
	var cloth_color := Color(0.48, 0.18, 0.12)
	var armor_color := Color(0.48, 0.53, 0.62, 1.0)
	var accent_color := Color(0.88, 0.66, 0.22)
	match role:
		"Necromancer":
			cloth_color = Color(0.075, 0.055, 0.13)
			armor_color = Color(0.22, 0.19, 0.32)
			accent_color = Color(0.52, 0.28, 0.88)
		"Mage":
			cloth_color = Color(0.20, 0.16, 0.48)
			armor_color = Color(0.38, 0.34, 0.72)
			accent_color = Color(0.42, 0.82, 1.0)
		"Archer":
			cloth_color = Color(0.16, 0.36, 0.22)
			armor_color = Color(0.36, 0.48, 0.30)
			accent_color = Color(0.82, 0.70, 0.40)
		"Assassin":
			cloth_color = Color(0.10, 0.11, 0.17)
			armor_color = Color(0.25, 0.27, 0.36)
			accent_color = Color(0.62, 0.25, 0.30)
		_:
			cloth_color = Color(0.48, 0.18, 0.12)
			armor_color = Color(0.48, 0.53, 0.62)
			accent_color = Color(0.88, 0.66, 0.22)
	if remote:
		accent_color = Color(0.35, 0.72, 1.0)
	var cloth := _mat(cloth_color)
	var armor := _mat(armor_color, 0.38)
	var accent := _mat(accent_color, 0.28)
	var dark := _mat(Color(0.12, 0.10, 0.12))
	var hair := _mat(Color(0.12, 0.075, 0.055))
	# Boots and articulated legs
	var boot_mesh := BoxMesh.new()
	boot_mesh.size = Vector3(0.25, 0.20, 0.38)
	for side in [-1.0, 1.0]:
		_part(root, boot_mesh, Vector3(side * 0.18, 0.12, -0.055), dark, Vector3.ONE * size)
		var leg := CapsuleMesh.new()
		leg.radius = 0.13
		leg.height = 0.72
		var leg_node := _part(root, leg, Vector3(side * 0.18, 0.48, 0.0), cloth, Vector3.ONE * size)
		leg_node.name = "LegLeft" if side < 0.0 else "LegRight"
	# Waist, torso, chest plate and shoulder guards
	var waist := CylinderMesh.new()
	waist.top_radius = 0.23
	waist.bottom_radius = 0.25
	waist.height = 0.22
	_part(root, waist, Vector3(0, 0.88, 0), dark, Vector3.ONE * size)
	var torso := CapsuleMesh.new()
	torso.radius = 0.29
	torso.height = 0.92
	var torso_node := _part(root, torso, Vector3(0, 1.25, 0), cloth, Vector3(1.0, 1.05, 0.82) * size)
	torso_node.name = "Torso"
	var chest := BoxMesh.new()
	chest.size = Vector3(0.48, 0.43, 0.16)
	_part(root, chest, Vector3(0, 1.34, -0.20), armor, Vector3.ONE * size)
	var shoulder := SphereMesh.new()
	shoulder.radius = 0.17
	shoulder.height = 0.30
	for side in [-1.0, 1.0]:
		_part(root, shoulder, Vector3(side * 0.37, 1.52, 0), accent, Vector3.ONE * size)
		var arm := CapsuleMesh.new()
		arm.radius = 0.105
		arm.height = 0.62
		var arm_node := _part(root, arm, Vector3(side * 0.43, 1.18, 0), cloth, Vector3.ONE * size)
		arm_node.name = "ArmLeft" if side < 0.0 else "ArmRight"
		arm_node.rotation.z = side * -0.12
		var hand := SphereMesh.new()
		hand.radius = 0.105
		hand.height = 0.21
		_part(root, hand, Vector3(side * 0.46, 0.84, -0.015), skin, Vector3.ONE * size)
	# Neck, face, hair and simple facial details
	var neck := CylinderMesh.new()
	neck.top_radius = 0.09
	neck.bottom_radius = 0.10
	neck.height = 0.16
	_part(root, neck, Vector3(0, 1.77, 0), skin, Vector3.ONE * size)
	var face := SphereMesh.new()
	face.radius = 0.22
	face.height = 0.46
	_part(root, face, Vector3(0, 1.99, -0.015), skin, Vector3(0.92, 1.0, 0.90) * size)
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.235
	hair_cap.height = 0.25
	_part(root, hair_cap, Vector3(0, 2.13, 0.025), hair, Vector3(1.0, 0.72, 1.0) * size)
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.025
	eye_mesh.height = 0.05
	var eyes := _mat(Color(0.08, 0.055, 0.045))
	for side in [-1.0, 1.0]:
		_part(root, eye_mesh, Vector3(side * 0.085, 2.00, -0.205), eyes, Vector3.ONE * size)
	# Class silhouette: mage mantle, archer hood, assassin mask, or warrior cape
	var mantle := BoxMesh.new()
	mantle.size = Vector3(0.52, 0.72, 0.12)
	match role:
		"Necromancer":
			_part(root, mantle, Vector3(0, 1.25, 0.20), dark, Vector3(1.22, 1.55, 0.92) * size)
			var hood := SphereMesh.new()
			hood.radius = 0.28
			hood.height = 0.48
			_part(root, hood, Vector3(0, 2.08, 0.075), cloth, Vector3(1.0, 1.0, 0.92) * size)
			var hood_shadow := SphereMesh.new()
			hood_shadow.radius = 0.19
			hood_shadow.height = 0.29
			_part(root, hood_shadow, Vector3(0, 2.00, -0.105), dark, Vector3(1.0, 0.9, 0.55) * size)
			var pendant := TorusMesh.new()
			pendant.inner_radius = 0.055
			pendant.outer_radius = 0.085
			_part(root, pendant, Vector3(0, 1.48, -0.285), accent, Vector3.ONE * size)
		"Mage":
			_part(root, mantle, Vector3(0, 1.28, 0.18), dark, Vector3(1.0, 1.25, 0.8) * size)
			var hat := CylinderMesh.new()
			hat.height = 0.42
			hat.top_radius = 0.0
			hat.bottom_radius = 0.28
			_part(root, hat, Vector3(0, 2.34, 0.01), cloth, Vector3.ONE * size)
		"Archer":
			_part(root, mantle, Vector3(0, 1.35, 0.17), dark, Vector3(0.8, 1.0, 0.7) * size)
			var hood := SphereMesh.new()
			hood.radius = 0.25
			hood.height = 0.38
			_part(root, hood, Vector3(0, 2.08, 0.04), cloth, Vector3(1.0, 0.95, 1.0) * size)
		"Assassin":
			var mask := BoxMesh.new()
			mask.size = Vector3(0.34, 0.12, 0.10)
			_part(root, mask, Vector3(0, 1.91, -0.19), dark, Vector3.ONE * size)
			_part(root, mantle, Vector3(0, 1.32, 0.18), dark, Vector3(0.9, 1.15, 0.8) * size)
		_:
			_part(root, mantle, Vector3(0, 1.30, 0.19), cloth, Vector3(1.0, 1.0, 0.65) * size)
	# Layered armor, cloth, face details and class identity
	CharacterDetails.build(root, role, size, skin, cloth, armor, accent, dark)
	# Class-specific weapon silhouettes
	match role:
		"Necromancer":
			var staff := CylinderMesh.new()
			staff.top_radius = 0.035
			staff.bottom_radius = 0.065
			staff.height = 1.55
			_part(root, staff, Vector3(0.64, 1.22, -0.02), dark, Vector3.ONE * size)
			var orb := SphereMesh.new()
			orb.radius = 0.16
			orb.height = 0.32
			var soul := _mat(Color(0.48, 0.20, 0.90), 0.25)
			soul.emission_enabled = true
			soul.emission = Color(0.34, 0.08, 0.95)
			soul.emission_energy_multiplier = 1.8
			_part(root, orb, Vector3(0.64, 2.02, -0.02), soul, Vector3.ONE * size)
			var rune_ring := TorusMesh.new()
			rune_ring.inner_radius = 0.18
			rune_ring.outer_radius = 0.22
			var ring_node := _part(root, rune_ring, Vector3(0.64, 2.02, -0.02), accent, Vector3.ONE * size)
			ring_node.rotation.x = 0.7
		"Mage":
			var staff := CylinderMesh.new()
			staff.top_radius = 0.035
			staff.bottom_radius = 0.045
			staff.height = 1.35
			_part(root, staff, Vector3(0.62, 1.28, -0.02), dark, Vector3.ONE * size)
			var orb := SphereMesh.new()
			orb.radius = 0.14
			orb.height = 0.28
			_part(root, orb, Vector3(0.62, 1.98, -0.02), accent, Vector3.ONE * size)
		"Archer":
			var bow := TorusMesh.new()
			bow.inner_radius = 0.28
			bow.outer_radius = 0.32
			var bow_node := _part(root, bow, Vector3(0.62, 1.28, 0.0), accent, Vector3(0.72, 1.35, 0.55) * size)
			bow_node.rotation.z = 0.12
		"Assassin":
			var blade := BoxMesh.new()
			blade.size = Vector3(0.07, 0.62, 0.045)
			for side in [-1.0, 1.0]:
				var blade_node := _part(root, blade, Vector3(side * 0.57, 1.14, -0.03), accent, Vector3.ONE * size)
				blade_node.rotation.z = side * -0.22
		_:
			var sword := BoxMesh.new()
			sword.size = Vector3(0.09, 0.78, 0.055)
			var sword_node := _part(root, sword, Vector3(0.60, 1.25, -0.03), accent, Vector3.ONE * size)
			sword_node.rotation.z = -0.16
			var shield := BoxMesh.new()
			shield.size = Vector3(0.34, 0.43, 0.10)
			_part(root, shield, Vector3(-0.55, 1.15, -0.04), armor, Vector3.ONE * size)


static func animate(root: Node3D, delta: float, moving: bool, attacking: bool = false) -> void:
	var clock: float = float(root.get_meta("visual_clock", 0.0)) + delta
	root.set_meta("visual_clock", clock)
	var speed := 9.0 if moving else 2.2
	var stride := sin(clock * speed) if moving else 0.0
	var attack_swing := 0.0
	if attacking:
		attack_swing = sin(clock * 22.0) * 0.9
	for node_name in ["LegLeft", "LegRight", "ArmLeft", "ArmRight"]:
		var limb := root.get_node_or_null(NodePath(node_name)) as Node3D
		if limb == null:
			continue
		var side := -1.0 if node_name.ends_with("Left") else 1.0
		if node_name.begins_with("Leg"):
			limb.rotation.x = stride * 0.48 * side
		else:
			limb.rotation.x = -stride * 0.38 * side
			limb.rotation.z = side * -0.12 + (attack_swing if side > 0.0 else -attack_swing * 0.25)
	var torso := root.get_node_or_null("Torso") as Node3D
	if torso != null:
		torso.position.y = 1.25 + (absf(stride) * 0.035 if moving else sin(clock * 2.2) * 0.012)
