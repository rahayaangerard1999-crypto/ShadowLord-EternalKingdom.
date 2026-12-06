extends RefCounted
class_name ShadowLordCharacterDetails

static func _mat(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.72
	return m

static func _add(root: Node3D, mesh: Mesh, pos: Vector3, material: Material, scale: Vector3 = Vector3.ONE, node_name: String = "") -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.scale = scale
	part.material_override = material
	if not node_name.is_empty():
		part.name = node_name
	root.add_child(part)
	return part

static func build(root: Node3D, role: String, size: float, skin: Material, cloth: Material, armor: Material, accent: Material, dark: Material) -> void:
	var gold := _mat(Color(0.91, 0.68, 0.25), 0.55)
	var leather := _mat(Color(0.20, 0.105, 0.065))
	var trim := _mat(Color(0.72, 0.56, 0.32), 0.22)
	var face_shadow := _mat(Color(0.30, 0.19, 0.14))
	# Layered tunic panels and a visible waist belt create a tailored silhouette.
	var panel := BoxMesh.new()
	panel.size = Vector3(0.22, 0.43, 0.12)
	for side in [-1.0, 1.0]:
		var skirt := _add(root, panel, Vector3(side * 0.14, 0.76, -0.015), cloth, Vector3(1.0, 1.0, 0.82) * size)
		skirt.rotation.z = side * -0.10
	var belt := BoxMesh.new()
	belt.size = Vector3(0.54, 0.105, 0.34)
	_add(root, belt, Vector3(0, 0.91, -0.005), leather, Vector3.ONE * size, "Belt")
	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.12, 0.12, 0.035)
	_add(root, buckle, Vector3(0, 0.91, -0.19), gold, Vector3.ONE * size)
	# Boots have distinct cuffs, soles and toe caps rather than plain blocks.
	var sole := BoxMesh.new()
	sole.size = Vector3(0.29, 0.065, 0.42)
	var cuff := CylinderMesh.new()
	cuff.top_radius = 0.145
	cuff.bottom_radius = 0.15
	cuff.height = 0.18
	for side in [-1.0, 1.0]:
		_add(root, sole, Vector3(side * 0.18, 0.035, -0.045), dark, Vector3.ONE * size)
		_add(root, cuff, Vector3(side * 0.18, 0.20, 0.01), leather, Vector3.ONE * size)
		var knee := SphereMesh.new()
		knee.radius = 0.145
		knee.height = 0.13
		_add(root, knee, Vector3(side * 0.18, 0.69, -0.105), armor, Vector3(1.0, 0.72, 0.52) * size)
	# Forearm guards, elbow plates and shoulder trim add readable armor layers.
	var bracer := BoxMesh.new()
	bracer.size = Vector3(0.16, 0.31, 0.20)
	var elbow := SphereMesh.new()
	elbow.radius = 0.13
	elbow.height = 0.16
	for side in [-1.0, 1.0]:
		var guard := _add(root, bracer, Vector3(side * 0.44, 1.02, -0.015), armor, Vector3.ONE * size)
		guard.rotation.z = side * -0.10
		_add(root, elbow, Vector3(side * 0.43, 1.34, -0.005), accent, Vector3(1.0, 0.72, 0.8) * size)
	# Raised chest trim and insignia give each class a focal point.
	var collar := BoxMesh.new()
	collar.size = Vector3(0.34, 0.09, 0.22)
	_add(root, collar, Vector3(0, 1.70, -0.12), trim, Vector3.ONE * size)
	var crest := SphereMesh.new()
	crest.radius = 0.085
	crest.height = 0.10
	_add(root, crest, Vector3(0, 1.38, -0.292), gold, Vector3(1.0, 1.2, 0.45) * size)
	# Nose, ears and brows make the head read as a face at phone distance.
	var nose := SphereMesh.new()
	nose.radius = 0.045
	nose.height = 0.09
	_add(root, nose, Vector3(0, 1.96, -0.218), skin, Vector3(0.8, 1.0, 0.8) * size)
	var brow := BoxMesh.new()
	brow.size = Vector3(0.075, 0.025, 0.025)
	var ear := SphereMesh.new()
	ear.radius = 0.055
	ear.height = 0.09
	for side in [-1.0, 1.0]:
		_add(root, brow, Vector3(side * 0.085, 2.055, -0.205), face_shadow, Vector3.ONE * size)
		_add(root, ear, Vector3(side * 0.205, 1.99, -0.005), skin, Vector3(0.65, 1.0, 0.65) * size)
	# Class-specific cloth and armor accents.
	match role:
		"Mage":
			var rune := TorusMesh.new()
			rune.inner_radius = 0.09
			rune.outer_radius = 0.12
			_add(root, rune, Vector3(0, 1.37, -0.30), trim, Vector3.ONE * size)
			var pouch := BoxMesh.new()
			pouch.size = Vector3(0.16, 0.18, 0.12)
			_add(root, pouch, Vector3(-0.28, 0.86, -0.02), leather, Vector3.ONE * size)
		"Archer":
			var quiver := CylinderMesh.new()
			quiver.top_radius = 0.09
			quiver.bottom_radius = 0.12
			quiver.height = 0.48
			var q := _add(root, quiver, Vector3(-0.28, 1.42, 0.20), leather, Vector3.ONE * size)
			q.rotation.z = -0.22
			for i in range(3):
				var arrow := CylinderMesh.new()
				arrow.top_radius = 0.008
				arrow.bottom_radius = 0.012
				arrow.height = 0.43
				_add(root, arrow, Vector3(-0.32 + float(i) * 0.045, 1.72, 0.18), trim, Vector3.ONE * size)
		"Assassin":
			var sash := BoxMesh.new()
			sash.size = Vector3(0.12, 0.66, 0.06)
			var s := _add(root, sash, Vector3(0.18, 1.30, 0.23), accent, Vector3.ONE * size)
			s.rotation.z = -0.20
		_:
			var crest_wing := BoxMesh.new()
			crest_wing.size = Vector3(0.16, 0.055, 0.035)
			_add(root, crest_wing, Vector3(0, 1.53, -0.275), gold, Vector3.ONE * size)
