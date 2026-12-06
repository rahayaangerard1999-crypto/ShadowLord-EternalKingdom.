extends RefCounted
class_name ShadowLordPresentation

static func apply_world(root: Node3D) -> void:
	var world := root.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world != null and world.environment != null:
		var env := world.environment
		var sky := Sky.new()
		var sky_material := ProceduralSkyMaterial.new()
		sky_material.sky_top_color = Color(0.025, 0.045, 0.105)
		sky_material.sky_horizon_color = Color(0.48, 0.29, 0.22)
		sky_material.ground_bottom_color = Color(0.035, 0.055, 0.045)
		sky_material.ground_horizon_color = Color(0.22, 0.25, 0.20)
		sky_material.energy_multiplier = 0.8
		sky.sky_material = sky_material
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = 0.72
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.fog_enabled = true
		env.fog_light_color = Color(0.32, 0.36, 0.40)
		env.fog_density = 0.006
		env.glow_enabled = true
		env.glow_intensity = 0.45
		env.glow_bloom = 0.08

	var sun := root.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if sun != null:
		sun.light_color = Color(1.0, 0.82, 0.66)
		sun.light_energy = 1.15
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 65.0

	_apply_ground_surface(root)
	_add_distant_ridge(root)
	_add_forest_depth(root)
	_add_village_lights(root)

static func apply_ui(layer: CanvasLayer, game_root: Node3D) -> void:
	var theme := Theme.new()
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.025, 0.035, 0.055, 0.94)
	panel.border_color = Color(0.58, 0.39, 0.18, 0.95)
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(12)
	panel.content_margin_left = 14
	panel.content_margin_right = 14
	panel.content_margin_top = 12
	panel.content_margin_bottom = 12
	panel.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	panel.shadow_size = 8
	theme.set_stylebox("panel", "PanelContainer", panel)

	var button_normal := StyleBoxFlat.new()
	button_normal.bg_color = Color(0.075, 0.095, 0.14, 0.96)
	button_normal.border_color = Color(0.42, 0.32, 0.20)
	button_normal.set_border_width_all(1)
	button_normal.set_corner_radius_all(8)
	button_normal.content_margin_left = 10
	button_normal.content_margin_right = 10
	button_normal.content_margin_top = 7
	button_normal.content_margin_bottom = 7
	var button_hover := button_normal.duplicate() as StyleBoxFlat
	button_hover.bg_color = Color(0.16, 0.19, 0.25, 1.0)
	button_hover.border_color = Color(0.86, 0.65, 0.30)
	var button_pressed := button_normal.duplicate() as StyleBoxFlat
	button_pressed.bg_color = Color(0.28, 0.19, 0.12, 1.0)
	theme.set_stylebox("normal", "Button", button_normal)
	theme.set_stylebox("hover", "Button", button_hover)
	theme.set_stylebox("pressed", "Button", button_pressed)
	theme.set_stylebox("disabled", "Button", button_normal)
	theme.set_color("font_color", "Button", Color(0.94, 0.88, 0.74))
	theme.set_color("font_hover_color", "Button", Color(1.0, 0.88, 0.56))
	theme.set_color("font_pressed_color", "Button", Color(1.0, 0.94, 0.78))
	theme.set_font_size("font_size", "Button", 13)
	theme.set_color("font_color", "Label", Color(0.88, 0.89, 0.92))
	theme.set_color("font_color", "LineEdit", Color(0.94, 0.94, 0.96))
	theme.set_color("font_placeholder_color", "LineEdit", Color(0.48, 0.52, 0.60))
	theme.set_color("font_color", "RichTextLabel", Color(0.82, 0.85, 0.89))

	var input_style := StyleBoxFlat.new()
	input_style.bg_color = Color(0.045, 0.055, 0.08, 1.0)
	input_style.border_color = Color(0.25, 0.30, 0.38)
	input_style.set_border_width_all(1)
	input_style.set_corner_radius_all(7)
	input_style.content_margin_left = 9
	input_style.content_margin_right = 9
	input_style.content_margin_top = 7
	input_style.content_margin_bottom = 7
	theme.set_stylebox("normal", "LineEdit", input_style)
	var input_focus := input_style.duplicate() as StyleBoxFlat
	input_focus.border_color = Color(0.78, 0.57, 0.27)
	theme.set_stylebox("focus", "LineEdit", input_focus)
	_apply_theme_recursive(layer, theme)

	var menu_toggle := _find_button(layer, "MENU")
	if menu_toggle != null:
		menu_toggle.text = "☰"
		menu_toggle.custom_minimum_size = Vector2(54, 48)
		menu_toggle.position = Vector2(14, 12)

	var menu_panel := game_root.get("menu_panel") as Control
	if menu_panel != null:
		menu_panel.hide()

	var progression := game_root.get("progression_label") as Label
	if progression != null:
		var old_parent := progression.get_parent()
		if old_parent != null:
			old_parent.remove_child(progression)
		var hud_panel := PanelContainer.new()
		hud_panel.name = "CharacterStatusPanel"
		hud_panel.position = Vector2(78, 12)
		hud_panel.custom_minimum_size = Vector2(275, 48)
		layer.add_child(hud_panel)
		hud_panel.add_child(progression)
		progression.position = Vector2.ZERO
		progression.add_theme_font_size_override("font_size", 12)
		progression.add_theme_color_override("font_color", Color(0.98, 0.84, 0.56))
		progression.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	for node in layer.get_children():
		if node is Button:
			var b := node as Button
			b.focus_mode = Control.FOCUS_NONE
			if b.custom_minimum_size.y > 0:
				b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 46.0)


static func _apply_theme_recursive(node: Node, theme: Theme) -> void:
	if node is Control:
		(node as Control).theme = theme
	for child in node.get_children():
		_apply_theme_recursive(child, theme)

static func _find_button(root: Node, caption: String) -> Button:
	for child in root.get_children():
		if child is Button and (child as Button).text == caption:
			return child as Button
		var found := _find_button(child, caption)
		if found != null:
			return found
	return null

static func _add_distant_ridge(root: Node3D) -> void:
	var ridge_material := StandardMaterial3D.new()
	ridge_material.albedo_color = Color(0.12, 0.16, 0.20)
	ridge_material.roughness = 1.0
	for i in range(13):
		var peak := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = 5.0 + float(i % 4) * 1.8
		mesh.height = 12.0 + float((i * 7) % 8)
		mesh.radial_segments = 6
		peak.mesh = mesh
		var angle := TAU * float(i) / 13.0
		peak.position = Vector3(cos(angle) * 88.0, mesh.height * 0.45 - 1.0, sin(angle) * 88.0)
		peak.rotation.y = angle
		peak.material_override = ridge_material
		root.add_child(peak)

static func _add_forest_depth(root: Node3D) -> void:
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.20, 0.105, 0.065)
	trunk_material.roughness = 1.0
	var leaf_materials: Array[Material] = []
	for tint in [Color(0.045, 0.16, 0.105), Color(0.065, 0.22, 0.13), Color(0.10, 0.27, 0.15)]:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = 0.94
		leaf_materials.append(material)
	for i in range(26):
		var x := float((i * 17) % 78) - 39.0
		var z := 52.0 + float((i * 23) % 44)
		if absf(x) < 15.0 and z < 70.0:
			continue
		var tree := Node3D.new()
		tree.position = Vector3(x, 0, z)
		tree.rotation.y = float(i) * 0.73
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.16
		trunk_mesh.bottom_radius = 0.30
		trunk_mesh.height = 3.2
		trunk.mesh = trunk_mesh
		trunk.position.y = 1.6
		trunk.material_override = trunk_material
		tree.add_child(trunk)
		for tier in range(3):
			var crown := MeshInstance3D.new()
			var crown_mesh := CylinderMesh.new()
			crown_mesh.top_radius = 0.0
			crown_mesh.bottom_radius = 1.65 - float(tier) * 0.28
			crown_mesh.height = 2.5
			crown_mesh.radial_segments = 7
			crown.mesh = crown_mesh
			crown.position.y = 3.0 + float(tier) * 1.05
			crown.material_override = leaf_materials[(i + tier) % leaf_materials.size()]
			tree.add_child(crown)
		root.add_child(tree)

static func _add_village_lights(root: Node3D) -> void:
	for point in [Vector3(-8, 2.4, -8), Vector3(8, 2.4, -8), Vector3(-8, 2.4, 8), Vector3(8, 2.4, 8)]:
		var light := OmniLight3D.new()
		light.position = point
		light.light_color = Color(1.0, 0.58, 0.25)
		light.light_energy = 0.48
		light.omni_range = 10.0
		light.shadow_enabled = false
		root.add_child(light)


static func _apply_ground_surface(root: Node3D) -> void:
	var ground := root.get_node_or_null("StarterVillage_Ground") as StaticBody3D
	if ground == null:
		return
	var ground_mesh := ground.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if ground_mesh == null:
		return
	var material := ground_mesh.material_override as StandardMaterial3D
	if material == null:
		material = StandardMaterial3D.new()
		ground_mesh.material_override = material
	# Procedural terrain color breakup avoids the single flat-green ground plane.
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.035
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.1
	noise.fractal_gain = 0.48
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.105, 0.135, 0.105))
	ramp.add_point(0.28, Color(0.17, 0.205, 0.145))
	ramp.add_point(0.56, Color(0.235, 0.245, 0.17))
	ramp.add_point(0.78, Color(0.30, 0.275, 0.19))
	ramp.set_color(1, Color(0.37, 0.33, 0.235))
	var texture := NoiseTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.seamless = true
	texture.noise = noise
	texture.color_ramp = ramp
	material.albedo_texture = texture
	material.albedo_color = Color.WHITE
	material.roughness = 0.96
	material.uv1_scale = Vector3(18.0, 18.0, 1.0)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
