extends Node3D

const PORT: int = 7777
const MAX_CLIENTS: int = 24
const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const Presentation = preload("res://scripts/presentation_overhaul.gd")

var local_player: ShadowLordPlayer
var remote_players: Dictionary = {}
var status_label: Label
var address_input: LineEdit
var email_input: LineEdit
var password_input: LineEdit
var username_input: LineEdit
var menu_panel: PanelContainer
var kingdom_hud: CanvasLayer
var is_server_mode: bool = false
var global_chat_log: RichTextLabel
var global_chat_input: LineEdit
var online_players_list: RichTextLabel
var friends_log: RichTextLabel
var friend_username_input: LineEdit
var friend_id_input: LineEdit
var guild_name_input: LineEdit
var guild_search_input: LineEdit
var guild_id_input: LineEdit
var guild_member_id_input: LineEdit
var guild_log: RichTextLabel
var guild_raid_log: RichTextLabel
var market_item_input: LineEdit
var market_quantity_input: LineEdit
var market_price_input: LineEdit
var market_listing_id_input: LineEdit
var market_log: RichTextLabel
var shadow_army: ShadowArmy
var monster_spawner: Node3D
var invasion_controller: Node3D
var progression_label: Label
var training_xp_cooldown: float = 0.0
var archery_xp_cooldown: float = 0.0

func _ready() -> void:
    _show_loading_screen()
    await get_tree().process_frame
    _build_world()
    _spawn_local_player()
    _setup_gameplay()
    _build_ui()
    var args := OS.get_cmdline_user_args()
    if args.has("--server"):
        is_server_mode = true
        _start_server()
        menu_panel.hide()
    await get_tree().create_timer(0.6).timeout
    _hide_loading_screen()

func _show_loading_screen() -> void:
    var layer := CanvasLayer.new()
    layer.name = "StartupLoading"
    layer.layer = 100
    add_child(layer)
    var backdrop := ColorRect.new()
    backdrop.color = Color(0.025, 0.035, 0.065, 1.0)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(backdrop)
    var label := Label.new()
    label.text = "SHADOWLORD: ETERNAL KINGDOM\nMemuat kerajaan..."
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color(0.86, 0.78, 0.55))
    backdrop.add_child(label)

    var progress := ProgressBar.new()
    progress.min_value = 0.0
    progress.max_value = 100.0
    progress.value = 8.0
    progress.show_percentage = false
    progress.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    progress.offset_left = -130
    progress.offset_right = 130
    progress.offset_top = -82
    progress.offset_bottom = -66
    layer.add_child(progress)
    var loading_tween := create_tween()
    loading_tween.tween_property(progress, "value", 100.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _hide_loading_screen() -> void:
    var loading := get_node_or_null("StartupLoading")
    if loading != null:
        loading.queue_free()


func _setup_gameplay() -> void:
    if shadow_army == null:
        shadow_army = ShadowArmy.new()
        shadow_army.name = "ShadowArmy"
        add_child(shadow_army)
    if monster_spawner == null:
        monster_spawner = Node3D.new()
        monster_spawner.name = "MonsterEcologySpawner"
        monster_spawner.set_script(preload("res://scripts/monster_spawner.gd"))
        add_child(monster_spawner)
    if invasion_controller == null:
        invasion_controller = Node3D.new()
        invasion_controller.name = "KingdomInvasion"
        invasion_controller.set_script(preload("res://scripts/kingdom_invasion.gd"))
        add_child(invasion_controller)
    _spawn_gatherables()
    PlayerProgression.stats_changed.connect(_refresh_progression_hud)
    _refresh_progression_hud()

func _refresh_progression_hud() -> void:
    if not is_instance_valid(progression_label):
        return
    var class_title := "Necromancer" if PlayerProgression.awakened else "Adventurer"
    if not PlayerProgression.specialization.is_empty():
        class_title = PlayerProgression.specialization
    progression_label.text = "%s  Lv.%d  HP %d/%d  MP %d/%d  Gold %d" % [class_title, PlayerProgression.level, PlayerProgression.hp, PlayerProgression.max_hp, PlayerProgression.mana, PlayerProgression.max_mana, PlayerProgression.gold]

func _combat_action(action: String) -> void:
    if not is_instance_valid(local_player):
        return
    if action == "attack" and _try_training_dummy_hit():
        local_player.trigger_attack()
        return
    if action == "bolt" and _try_archery_practice():
        local_player.trigger_attack()
        return
    var combat_controller := local_player.get_node_or_null("NecromancerCombat")
    if combat_controller == null:
        return
    match action:
        "attack":
            combat_controller.basic_attack(local_player)
            local_player.trigger_attack()
        "bolt":
            combat_controller.cast_soul_bolt(local_player)
            local_player.trigger_attack()
        "nova":
            combat_controller.cast_dark_nova(local_player)
            local_player.trigger_attack()
        "follow": shadow_army.set_formation("follow")
        "guard": shadow_army.set_formation("guard")
        "hunt": shadow_army.set_formation("hunt")
        "awaken":
            if PlayerProgression.awaken_necromancer():
                _set_status("Kebangkitan berhasil: Necromancer!")
        "monarch":
            if PlayerProgression.choose_specialization("Shadow Monarch"):
                _set_status("Spesialisasi: Shadow Monarch")
        "plague":
            if PlayerProgression.choose_specialization("Plague Necromancer"):
                _set_status("Spesialisasi: Plague Necromancer")
        "special":
            var special_combat := local_player.get_node_or_null("NecromancerCombat")
            if special_combat != null:
                special_combat.cast_specialization(local_player)
        "gather":
            var nearest: Node3D
            var best := 4.5
            for node in get_tree().get_nodes_in_group("gatherables"):
                if not is_instance_valid(node):
                    continue
                var distance := local_player.global_position.distance_to(node.global_position)
                if distance < best:
                    best = distance
                    nearest = node
            if nearest != null and nearest.harvest():
                _set_status("Berhasil mengumpulkan bahan: %s" % nearest.display_name)
            else:
                _set_status("Dekati sumber daya untuk mengumpulkan bahan.")


func _try_training_dummy_hit() -> bool:
    var nearest: Node3D
    var best_distance := 3.6
    for dummy in get_tree().get_nodes_in_group("training_dummies"):
        if not is_instance_valid(dummy):
            continue
        var distance := local_player.global_position.distance_to(dummy.global_position)
        if distance < best_distance:
            best_distance = distance
            nearest = dummy
    if nearest == null:
        return false
    if training_xp_cooldown > 0.0:
        _set_status("Latihan terlalu cepat. Tunggu sebentar.")
        return true
    training_xp_cooldown = 1.5
    PlayerProgression.add_xp(5)
    _set_status("Pukulan latihan berhasil! +5 XP")
    _show_training_feedback(nearest.global_position + Vector3(0, 3.2, 0), "HIT  +5 XP", Color(1.0, 0.78, 0.30))
    return true

func _try_archery_practice() -> bool:
    var nearest: Node3D
    var best_distance := 18.0
    for target in get_tree().get_nodes_in_group("training_targets"):
        if not is_instance_valid(target):
            continue
        var distance := local_player.global_position.distance_to(target.global_position)
        if distance < best_distance:
            best_distance = distance
            nearest = target
    if nearest == null:
        return false
    if archery_xp_cooldown > 0.0:
        _set_status("Tarik napas dan bidik kembali.")
        return true
    archery_xp_cooldown = 2.5
    PlayerProgression.add_xp(8)
    _set_status("Latihan panahan mengenai sasaran! +8 XP")
    _show_training_feedback(nearest.global_position + Vector3(0, 2.8, 0), "BULLSEYE  +8 XP", Color(0.55, 0.88, 1.0))
    return true

func _show_training_feedback(world_position: Vector3, message: String, tint: Color) -> void:
    var label := Label3D.new()
    label.text = message
    label.font_size = 30
    label.pixel_size = 0.012
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = tint
    label.outline_size = 8
    label.position = world_position
    add_child(label)
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(label, "position:y", world_position.y + 1.25, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.25)
    tween.chain().tween_callback(label.queue_free)

func _process(delta: float) -> void:
    training_xp_cooldown = maxf(0.0, training_xp_cooldown - delta)
    archery_xp_cooldown = maxf(0.0, archery_xp_cooldown - delta)

func _spawn_gatherables() -> void:
    if not get_tree().get_nodes_in_group("gatherables").is_empty():
        return
    var resource_script = preload("res://scripts/gatherable_node.gd")
    var points = [
        Vector3(-15, 0, 25), Vector3(-19, 0, 31), Vector3(15, 0, 26),
        Vector3(20, 0, 34), Vector3(-12, 0, 44), Vector3(13, 0, 46),
        Vector3(-24, 0, 49), Vector3(24, 0, 48)
    ]
    for i in range(points.size()):
        var resource = resource_script.new()
        resource.resource_id = "moon_herb" if i % 2 == 0 else "mana_crystal"
        resource.display_name = "Moon Herb" if i % 2 == 0 else "Mana Crystal"
        add_child(resource)
        resource.global_position = points[i]

func _build_world() -> void:
    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.035, 0.055, 0.09, 1.0)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.67, 0.78)
    env.ambient_light_energy = 0.8
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.environment = env
    add_child(environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "StarterVillage_Ground"
    var ground_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(120, 120)
    ground_mesh.mesh = plane
    var ground_material := StandardMaterial3D.new()
    ground_material.albedo_color = Color(0.16, 0.25, 0.19)
    ground_material.roughness = 1.0
    ground_mesh.material_override = ground_material
    ground.add_child(ground_mesh)
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(120, 0.2, 120)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.1
    ground.add_child(ground_collision)
    add_child(ground)

    # Starter village square and stone roads.
    _add_starter_box(Vector3(0, 0.08, 0), Vector3(18, 0.16, 16), Color(0.34, 0.34, 0.32))
    _add_starter_box(Vector3(0, 0.06, 11), Vector3(5, 0.12, 24), Color(0.43, 0.39, 0.31))
    _add_starter_box(Vector3(0, 0.06, -10), Vector3(5, 0.12, 22), Color(0.43, 0.39, 0.31))
    _add_starter_box(Vector3(-13, 0.06, 0), Vector3(12, 0.12, 4), Color(0.43, 0.39, 0.31))
    _add_starter_box(Vector3(13, 0.06, 0), Vector3(12, 0.12, 4), Color(0.43, 0.39, 0.31))

    # Exactly one main building: the Elarion training hall.
    _add_starter_building(Vector3(0, 0, -18), Vector3(12, 7, 8), Color(0.34, 0.39, 0.48), Color(0.25, 0.12, 0.10), true)

    # Central fountain, notice board and lanterns; no extra buildings or stalls.
    _add_starter_fountain(Vector3(0, 0, 0))
    _add_starter_sign(Vector3(0, 0, 7), "NOTICE BOARD")
    for x in [-8.0, 8.0]:
        for z in [-8.0, 8.0]:
            _add_starter_lantern(Vector3(x, 0, z))

    # Forest edge, training meadow and the first monster hunting route.
    _build_starter_forest()
    _build_starter_training_ground()
    _build_training_enclosure()
    # The open world has no forced dungeon portal.
    _build_starter_crystals()
    Presentation.apply_world(self)

func _add_starter_box(pos: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
    var block := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    block.mesh = mesh
    block.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.92
    block.material_override = material
    add_child(block)
    return block

func _add_starter_building(pos: Vector3, dimensions: Vector3, wall_color: Color, roof_color: Color, is_hall: bool) -> void:
    _add_starter_box(pos + Vector3(0, dimensions.y * 0.5, 0), dimensions, wall_color)
    var roof := MeshInstance3D.new()
    var roof_mesh := PrismMesh.new()
    roof_mesh.size = Vector3(dimensions.x + 1.0, dimensions.y * 0.55, dimensions.z + 1.0)
    roof.mesh = roof_mesh
    roof.position = pos + Vector3(0, dimensions.y + dimensions.y * 0.22, 0)
    roof.material_override = _starter_material(roof_color)
    add_child(roof)
    var door_width := 1.5 if is_hall else 1.1
    _add_starter_box(pos + Vector3(0, 1.25, dimensions.z * 0.5 + 0.035), Vector3(door_width, 2.5, 0.12), Color(0.12, 0.075, 0.055))
    for side in [-1.0, 1.0]:
        _add_starter_box(pos + Vector3(side * dimensions.x * 0.29, dimensions.y * 0.58, dimensions.z * 0.5 + 0.08), Vector3(0.85, 1.0, 0.12), Color(0.17, 0.35, 0.43))
    if is_hall:
        for side in [-1.0, 1.0]:
            _add_starter_box(pos + Vector3(side * (dimensions.x * 0.5 - 0.7), dimensions.y + 1.5, 0), Vector3(1.0, 3.0, 1.0), Color(0.27, 0.30, 0.38))
        _add_starter_box(pos + Vector3(0, dimensions.y + 2.2, 0), Vector3(2.2, 0.55, 2.2), Color(0.76, 0.57, 0.23))

func _starter_material(tint: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.85
    return material

func _add_starter_fountain(pos: Vector3) -> void:
    var base := MeshInstance3D.new()
    var base_mesh := CylinderMesh.new()
    base_mesh.top_radius = 2.2
    base_mesh.bottom_radius = 2.5
    base_mesh.height = 0.55
    base.mesh = base_mesh
    base.position = pos + Vector3(0, 0.28, 0)
    base.material_override = _starter_material(Color(0.48, 0.52, 0.57))
    add_child(base)
    var water := MeshInstance3D.new()
    var water_mesh := CylinderMesh.new()
    water_mesh.top_radius = 1.95
    water_mesh.bottom_radius = 1.95
    water_mesh.height = 0.08
    water.mesh = water_mesh
    water.position = pos + Vector3(0, 0.57, 0)
    var water_mat := _starter_material(Color(0.10, 0.48, 0.64))
    water_mat.emission_enabled = true
    water_mat.emission = Color(0.04, 0.20, 0.32)
    water.material_override = water_mat
    add_child(water)
    _add_starter_box(pos + Vector3(0, 1.1, 0), Vector3(0.55, 1.2, 0.55), Color(0.58, 0.61, 0.65))

func _add_starter_sign(pos: Vector3, sign_text: String) -> void:
    _add_starter_box(pos + Vector3(0, 1.1, 0), Vector3(0.18, 2.2, 0.18), Color(0.24, 0.14, 0.08))
    _add_starter_box(pos + Vector3(0, 2.0, 0), Vector3(3.6, 1.0, 0.22), Color(0.30, 0.17, 0.09))
    var label := Label3D.new()
    label.text = sign_text
    label.font_size = 32
    label.position = pos + Vector3(0, 2.0, 0.14)
    label.modulate = Color(1.0, 0.83, 0.52)
    add_child(label)

func _add_starter_lantern(pos: Vector3) -> void:
    _add_starter_box(pos + Vector3(0, 1.4, 0), Vector3(0.16, 2.8, 0.16), Color(0.20, 0.14, 0.10))
    var lamp := MeshInstance3D.new()
    var lamp_mesh := SphereMesh.new()
    lamp_mesh.radius = 0.32
    lamp_mesh.height = 0.55
    lamp.mesh = lamp_mesh
    lamp.position = pos + Vector3(0, 2.75, 0)
    var glow := _starter_material(Color(1.0, 0.62, 0.22))
    glow.emission_enabled = true
    glow.emission = Color(1.0, 0.30, 0.06)
    glow.emission_energy_multiplier = 1.8
    lamp.material_override = glow
    add_child(lamp)

func _build_starter_forest() -> void:
    for x in range(-7, 8):
        for z in range(-7, 8):
            if abs(x) < 4 and abs(z) < 4:
                continue
            if (x * 13 + z * 7) % 4 == 0:
                continue
            var tree_pos := Vector3(float(x) * 5.0, 0, float(z) * 5.0 + 24.0)
            if abs(tree_pos.x) < 13.0 and tree_pos.z < 28.0:
                continue
            var trunk := MeshInstance3D.new()
            var trunk_mesh := CylinderMesh.new()
            trunk_mesh.top_radius = 0.22
            trunk_mesh.bottom_radius = 0.38
            trunk_mesh.height = 2.8
            trunk.mesh = trunk_mesh
            trunk.position = tree_pos + Vector3(0, 1.4, 0)
            trunk.material_override = _starter_material(Color(0.25, 0.14, 0.085))
            add_child(trunk)
            for crown_index in range(3):
                var crown := MeshInstance3D.new()
                var crown_mesh := SphereMesh.new()
                crown_mesh.radius = 1.45 - float(crown_index) * 0.12
                crown_mesh.height = 2.4
                crown.mesh = crown_mesh
                crown.position = tree_pos + Vector3((float(crown_index) - 1.0) * 0.55, 3.0 + float(crown_index % 2) * 0.45, 0)
                crown.material_override = _starter_material(Color(0.08, 0.24 + float(crown_index) * 0.025, 0.15))
                add_child(crown)

func _build_starter_training_ground() -> void:
    _add_starter_box(Vector3(0, 0.035, 31), Vector3(27, 0.07, 20), Color(0.20, 0.29, 0.17))
    for x in [-8.0, 0.0, 8.0]:
        _add_starter_box(Vector3(x, 1.1, 24), Vector3(0.22, 2.2, 0.22), Color(0.28, 0.17, 0.09))
        _add_starter_box(Vector3(x, 2.0, 24), Vector3(2.2, 0.22, 0.22), Color(0.42, 0.24, 0.12))
    for index in range(14):
        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = 0.45 + float(index % 3) * 0.12
        rock_mesh.height = 0.65
        rock.mesh = rock_mesh
        rock.position = Vector3(float((index * 7) % 23) - 11.0, 0.25, 18.0 + float((index * 11) % 25))
        rock.material_override = _starter_material(Color(0.34, 0.37, 0.34))
        add_child(rock)

    # Three straw-and-wood practice dummies with visible bindings and crossbars.
    var timber := _make_procedural_surface(Color(0.30, 0.17, 0.09), Color(0.10, 0.055, 0.03), Color(0.52, 0.32, 0.17), 0.34)
    var straw := _make_procedural_surface(Color(0.58, 0.43, 0.22), Color(0.30, 0.20, 0.09), Color(0.78, 0.63, 0.36), 0.48)
    var iron := _starter_material(Color(0.19, 0.22, 0.24))
    iron.metallic = 0.72
    for x in [-8.0, 0.0, 8.0]:
        var dummy_anchor := Node3D.new()
        dummy_anchor.name = "TrainingDummy_%d" % int(x)
        dummy_anchor.position = Vector3(x, 0.0, 28.82)
        dummy_anchor.add_to_group("training_dummies")
        add_child(dummy_anchor)
        var post := _add_starter_box(Vector3(x, 1.45, 29.0), Vector3(0.24, 2.9, 0.24), Color.WHITE)
        post.material_override = timber
        var torso := MeshInstance3D.new()
        var torso_mesh := CapsuleMesh.new()
        torso_mesh.radius = 0.48
        torso_mesh.height = 1.35
        torso.mesh = torso_mesh
        torso.position = Vector3(x, 1.85, 28.82)
        torso.material_override = straw
        add_child(torso)
        var head := MeshInstance3D.new()
        var head_mesh := SphereMesh.new()
        head_mesh.radius = 0.34
        head_mesh.height = 0.58
        head.mesh = head_mesh
        head.position = Vector3(x, 2.75, 28.82)
        head.material_override = straw
        add_child(head)
        var arms := _add_starter_box(Vector3(x, 2.05, 28.82), Vector3(1.65, 0.16, 0.18), Color.WHITE)
        arms.material_override = timber
        for binding_y in [1.45, 2.05, 2.55]:
            var binding := _add_starter_box(Vector3(x, binding_y, 28.55), Vector3(0.92, 0.055, 0.045), Color.WHITE)
            binding.material_override = timber
        var cap := _add_starter_box(Vector3(x, 3.15, 29.0), Vector3(0.42, 0.12, 0.42), Color.WHITE)
        cap.material_override = iron

    # Two layered archery targets facing the entrance, with dark outer rims and rings.
    for x in [-9.0, 9.0]:
        var target_anchor := Node3D.new()
        target_anchor.name = "ArcheryTarget_%d" % int(x)
        target_anchor.position = Vector3(x, 0.0, 37.82)
        target_anchor.add_to_group("training_targets")
        add_child(target_anchor)
        var target_post := _add_starter_box(Vector3(x, 1.35, 38.0), Vector3(0.18, 2.7, 0.18), Color.WHITE)
        target_post.material_override = timber
        var target := MeshInstance3D.new()
        var target_mesh := CylinderMesh.new()
        target_mesh.top_radius = 0.92
        target_mesh.bottom_radius = 0.92
        target_mesh.height = 0.16
        target.mesh = target_mesh
        target.rotation_degrees.x = 90.0
        target.position = Vector3(x, 2.05, 37.82)
        target.material_override = straw
        add_child(target)
        for ring_index in range(3):
            var ring := MeshInstance3D.new()
            var ring_mesh := TorusMesh.new()
            ring_mesh.inner_radius = 0.12 + float(ring_index) * 0.19
            ring_mesh.outer_radius = ring_mesh.inner_radius + 0.055
            ring.mesh = ring_mesh
            ring.rotation_degrees.x = 90.0
            ring.position = Vector3(x, 2.05, 37.70)
            ring.material_override = iron if ring_index == 0 else _starter_material(Color(0.48, 0.18, 0.12))
            add_child(ring)

    # Weapon rack with practice blades and spears beside the sparring space.
    var rack_left := _add_starter_box(Vector3(11.2, 1.05, 26.0), Vector3(0.16, 2.1, 0.16), Color.WHITE)
    rack_left.material_override = timber
    var rack_right := _add_starter_box(Vector3(13.0, 1.05, 26.0), Vector3(0.16, 2.1, 0.16), Color.WHITE)
    rack_right.material_override = timber
    var rack_shelf := _add_starter_box(Vector3(12.1, 1.45, 26.0), Vector3(2.0, 0.16, 0.42), Color.WHITE)
    rack_shelf.material_override = timber
    for weapon_index in range(4):
        var weapon := _add_starter_box(Vector3(11.45 + float(weapon_index) * 0.42, 1.95, 25.98), Vector3(0.075, 1.0, 0.10), Color.WHITE)
        weapon.material_override = iron
        var grip := _add_starter_box(Vector3(11.45 + float(weapon_index) * 0.42, 1.55, 25.98), Vector3(0.13, 0.24, 0.16), Color.WHITE)
        grip.material_override = timber

    # Low timber sparring boundary keeps the central practice patch readable.
    for side in [-1.0, 1.0]:
        var rail := _add_starter_box(Vector3(side * 5.0, 0.32, 34.0), Vector3(0.16, 0.64, 7.0), Color.WHITE)
        rail.material_override = timber
    for z in [30.5, 37.5]:
        var rail := _add_starter_box(Vector3(0, 0.32, z), Vector3(10.0, 0.64, 0.16), Color.WHITE)
        rail.material_override = timber


func _build_training_enclosure() -> void:
    var stone := _make_procedural_surface(Color(0.34, 0.36, 0.38), Color(0.16, 0.18, 0.20), Color(0.58, 0.55, 0.49), 0.17)
    var capstone := _make_procedural_surface(Color(0.48, 0.47, 0.42), Color(0.25, 0.25, 0.24), Color(0.70, 0.65, 0.56), 0.23)
    var timber := _make_procedural_surface(Color(0.27, 0.14, 0.075), Color(0.09, 0.05, 0.025), Color(0.52, 0.31, 0.16), 0.31)
    var wall_height := 3.8
    var front_z := 20.5
    var rear_z := 42.0
    _add_training_wall(Vector3(0, 0, rear_z), Vector3(30.0, wall_height, 0.9), stone, capstone)
    _add_training_wall(Vector3(-15.0, 0, 31.25), Vector3(0.9, wall_height, 22.5), stone, capstone)
    _add_training_wall(Vector3(15.0, 0, 31.25), Vector3(0.9, wall_height, 22.5), stone, capstone)
    _add_training_wall(Vector3(-9.0, 0, front_z), Vector3(12.0, wall_height, 0.9), stone, capstone)
    _add_training_wall(Vector3(9.0, 0, front_z), Vector3(12.0, wall_height, 0.9), stone, capstone)
    for side in [-1.0, 1.0]:
        var tower := _add_starter_box(Vector3(side * 3.0, 2.35, front_z), Vector3(1.6, 4.7, 1.8), Color.WHITE)
        tower.material_override = stone
        var crown := _add_starter_box(Vector3(side * 3.0, 4.85, front_z), Vector3(2.0, 0.38, 2.2), Color.WHITE)
        crown.material_override = capstone
        _add_starter_box(Vector3(side * 3.0, 2.6, front_z - 0.94), Vector3(0.18, 0.72, 0.08), Color(0.09, 0.10, 0.11))
        var torch := MeshInstance3D.new()
        var torch_mesh := SphereMesh.new()
        torch_mesh.radius = 0.23
        torch_mesh.height = 0.42
        torch.mesh = torch_mesh
        torch.position = Vector3(side * 3.0, 4.15, front_z - 1.1)
        var fire := _starter_material(Color(1.0, 0.38, 0.08))
        fire.emission_enabled = true
        fire.emission = Color(1.0, 0.16, 0.025)
        fire.emission_energy_multiplier = 2.0
        torch.material_override = fire
        add_child(torch)
    for side in [-1.0, 1.0]:
        var leaf := _add_starter_box(Vector3(side * 1.05, 1.55, front_z - 0.15), Vector3(1.95, 3.1, 0.28), Color.WHITE)
        leaf.material_override = timber
        for plank in range(5):
            var plank_mesh := _add_starter_box(Vector3(side * 1.05 + (float(plank) - 2.0) * 0.34, 1.55, front_z - 0.32), Vector3(0.045, 2.9, 0.06), Color(0.12, 0.07, 0.04))
            plank_mesh.material_override = timber
        for brace_y in [0.25, 2.85]:
            var brace := _add_starter_box(Vector3(side * 1.05, brace_y, front_z - 0.39), Vector3(1.82, 0.14, 0.07), Color.WHITE)
            brace.material_override = capstone
    var lintel := _add_starter_box(Vector3(0, 5.0, front_z), Vector3(7.3, 0.75, 1.55), Color.WHITE)
    lintel.material_override = capstone
    var sign := Label3D.new()
    sign.text = "ELARION  •  TRAINING GROUNDS"
    sign.font_size = 24
    sign.position = Vector3(0, 5.55, front_z - 0.85)
    sign.modulate = Color(0.91, 0.80, 0.59)
    add_child(sign)
    for x in range(-14, 15, 2):
        if abs(x) < 4:
            continue
        var front_merlon := _add_starter_box(Vector3(float(x), 4.05, front_z), Vector3(0.85, 0.55, 1.0), Color.WHITE)
        front_merlon.material_override = capstone
        var rear_merlon := _add_starter_box(Vector3(float(x), 4.05, rear_z), Vector3(0.85, 0.55, 1.0), Color.WHITE)
        rear_merlon.material_override = capstone
    for z in range(22, 42, 3):
        for side in [-1.0, 1.0]:
            var merlon := _add_starter_box(Vector3(side * 15.0, 4.05, float(z)), Vector3(1.0, 0.55, 0.85), Color.WHITE)
            merlon.material_override = capstone
    var path := _add_starter_box(Vector3(0, 0.09, 17.0), Vector3(5.5, 0.12, 7.0), Color.WHITE)
    path.material_override = stone

func _add_training_wall(pos: Vector3, dimensions: Vector3, stone: Material, capstone: Material) -> void:
    var body := _add_starter_box(pos + Vector3(0, dimensions.y * 0.5, 0), dimensions, Color.WHITE)
    body.material_override = stone
    var cap := _add_starter_box(pos + Vector3(0, dimensions.y + 0.12, 0), Vector3(dimensions.x + 0.18, 0.24, dimensions.z + 0.18), Color.WHITE)
    cap.material_override = capstone
    var along_x := dimensions.x > dimensions.z
    var span := dimensions.x if along_x else dimensions.z
    for i in range(1, int(span / 2.4)):
        var offset := -span * 0.5 + float(i) * 2.4
        var joint_pos := pos + (Vector3(offset, 1.0, 0) if along_x else Vector3(0, 1.0, offset))
        var joint_size := Vector3(0.045, 1.9, dimensions.z + 0.025) if along_x else Vector3(dimensions.x + 0.025, 1.9, 0.045)
        var joint := _add_starter_box(joint_pos, joint_size, Color.WHITE)
        joint.material_override = stone

func _make_procedural_surface(base_color: Color, dark_color: Color, light_color: Color, frequency: float) -> StandardMaterial3D:
    var noise := FastNoiseLite.new()
    noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
    noise.frequency = frequency
    noise.fractal_type = FastNoiseLite.FRACTAL_FBM
    noise.fractal_octaves = 3
    noise.fractal_gain = 0.5
    var ramp := Gradient.new()
    ramp.set_color(0, dark_color)
    ramp.add_point(0.5, base_color)
    ramp.set_color(1, light_color)
    var texture := NoiseTexture2D.new()
    texture.width = 256
    texture.height = 256
    texture.seamless = true
    texture.noise = noise
    texture.color_ramp = ramp
    var material := StandardMaterial3D.new()
    material.albedo_texture = texture
    material.roughness = 0.92
    material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    return material

func _build_starter_portal() -> void:
    var arch_mat := _starter_material(Color(0.20, 0.24, 0.34))
    var glow_mat := _starter_material(Color(0.20, 0.62, 0.82))
    glow_mat.emission_enabled = true
    glow_mat.emission = Color(0.08, 0.38, 0.75)
    glow_mat.emission_energy_multiplier = 2.0
    _add_starter_box(Vector3(-4.0, 2.3, 43), Vector3(0.8, 4.6, 0.9), Color(0.25, 0.28, 0.37))
    _add_starter_box(Vector3(4.0, 2.3, 43), Vector3(0.8, 4.6, 0.9), Color(0.25, 0.28, 0.37))
    _add_starter_box(Vector3(0, 4.5, 43), Vector3(8.0, 0.8, 0.9), Color(0.25, 0.28, 0.37))
    var portal := MeshInstance3D.new()
    var portal_mesh := CylinderMesh.new()
    portal_mesh.top_radius = 2.6
    portal_mesh.bottom_radius = 2.6
    portal_mesh.height = 0.18
    portal.mesh = portal_mesh
    portal.rotation_degrees.x = 90
    portal.position = Vector3(0, 2.4, 43)
    portal.material_override = glow_mat
    add_child(portal)
    var title := Label3D.new()
    title.text = "WHISPERING FOREST  •  LOCKED"
    title.font_size = 30
    title.position = Vector3(0, 5.6, 43)
    title.modulate = Color(0.62, 0.82, 0.95)
    add_child(title)

func _build_starter_crystals() -> void:
    for index in range(4):
        var crystal := MeshInstance3D.new()
        var crystal_mesh := PrismMesh.new()
        crystal_mesh.size = Vector3(0.65, 2.2, 0.65)
        crystal.mesh = crystal_mesh
        var angle := TAU * float(index) / 4.0
        crystal.position = Vector3(cos(angle) * 15.0, 1.1, sin(angle) * 15.0)
        crystal.rotation_degrees.y = float(index) * 35.0
        var glow := _starter_material(Color(0.12, 0.58, 0.72))
        glow.emission_enabled = true
        glow.emission = Color(0.04, 0.34, 0.55)
        glow.emission_energy_multiplier = 1.5
        crystal.material_override = glow
        add_child(crystal)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var viewport_size := get_viewport().get_visible_rect().size
    var menu_toggle := Button.new()
    menu_toggle.text = "MENU"
    menu_toggle.position = Vector2(12, 10)
    menu_toggle.custom_minimum_size = Vector2(64, 42)
    layer.add_child(menu_toggle)

    menu_panel = PanelContainer.new()
    menu_panel.position = Vector2(12, 60)
    menu_panel.custom_minimum_size = Vector2(minf(360.0, viewport_size.x * 0.92), minf(560.0, viewport_size.y * (0.46 if viewport_size.x < 700.0 else 0.78)))
    layer.add_child(menu_panel)
    menu_toggle.pressed.connect(func():
        menu_panel.visible = not menu_panel.visible
        if is_instance_valid(kingdom_hud):
            kingdom_hud.visible = not menu_panel.visible
    )

    var menu_scroll := ScrollContainer.new()
    menu_scroll.custom_minimum_size = Vector2(minf(340.0, viewport_size.x * 0.88), minf(540.0, viewport_size.y * (0.42 if viewport_size.x < 700.0 else 0.74)))
    menu_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    menu_panel.add_child(menu_scroll)

    var menu := VBoxContainer.new()
    menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    menu.add_theme_constant_override("separation", 8)
    menu_scroll.add_child(menu)

    var title := Label.new()
    title.text = "SHADOWLORD: ETERNAL KINGDOM"
    title.add_theme_font_size_override("font_size", 18)
    menu.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "3D ONLINE RPG • PROTOTYPE"
    subtitle.add_theme_font_size_override("font_size", 11)
    menu.add_child(subtitle)

    var class_title := Label.new()
    class_title.text = "PROGRESI NECROMANCER"
    class_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(class_title)
    var awaken_button := Button.new()
    awaken_button.text = "Awaken Necromancer (Lv.10)"
    awaken_button.pressed.connect(func(): _combat_action("awaken"))
    menu.add_child(awaken_button)
    var monarch_button := Button.new()
    monarch_button.text = "Pilih Shadow Monarch (Lv.20)"
    monarch_button.pressed.connect(func(): _combat_action("monarch"))
    menu.add_child(monarch_button)
    var plague_button := Button.new()
    plague_button.text = "Pilih Plague Necromancer (Lv.20)"
    plague_button.pressed.connect(func(): _combat_action("plague"))
    menu.add_child(plague_button)
    var special_button := Button.new()
    special_button.text = "Gunakan Skill Spesialisasi"
    special_button.pressed.connect(func(): _combat_action("special"))
    menu.add_child(special_button)

    var audio_title := Label.new()
    audio_title.text = "AUDIO KERAJAAN"
    audio_title.add_theme_font_size_override("font_size", 13)
    menu.add_child(audio_title)
    var audio_row := HBoxContainer.new()
    menu.add_child(audio_row)
    var music_button := Button.new()
    music_button.text = "Musik: ON"
    music_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    music_button.pressed.connect(func():
        AudioManager.set_music_enabled(not AudioManager.music_enabled)
        music_button.text = "Musik: " + ("ON" if AudioManager.music_enabled else "OFF")
    )
    audio_row.add_child(music_button)
    var sfx_button := Button.new()
    sfx_button.text = "Efek: ON"
    sfx_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sfx_button.pressed.connect(func():
        AudioManager.set_sfx_enabled(not AudioManager.sfx_enabled)
        sfx_button.text = "Efek: " + ("ON" if AudioManager.sfx_enabled else "OFF")
    )
    audio_row.add_child(sfx_button)

    var account_title := Label.new()
    account_title.text = "AKUN ONLINE NAKAMA"
    account_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(account_title)

    email_input = LineEdit.new()
    email_input.placeholder_text = "Email akun"
    email_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    menu.add_child(email_input)

    password_input = LineEdit.new()
    password_input.placeholder_text = "Kata sandi (min. 8 karakter)"
    password_input.secret = true
    menu.add_child(password_input)

    username_input = LineEdit.new()
    username_input.placeholder_text = "Nama pemain (untuk daftar akun)"
    menu.add_child(username_input)

    var account_buttons := HBoxContainer.new()
    menu.add_child(account_buttons)

    var register_button := Button.new()
    register_button.text = "Daftar"
    register_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    register_button.pressed.connect(_register_online_account)
    account_buttons.add_child(register_button)

    var login_button := Button.new()
    login_button.text = "Login"
    login_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    login_button.pressed.connect(_login_online_account)
    account_buttons.add_child(login_button)

    address_input = LineEdit.new()
    address_input.placeholder_text = "IP / domain server Nakama"
    address_input.text = "127.0.0.1"
    menu.add_child(address_input)

    NakamaAuth.authentication_succeeded.connect(_on_authentication_succeeded)
    NakamaAuth.authentication_failed.connect(_on_authentication_failed)

    var host_button := Button.new()
    host_button.text = "Host Game (LAN)"
    host_button.pressed.connect(_start_server)
    menu.add_child(host_button)

    var join_button := Button.new()
    join_button.text = "Join Server (LAN)"
    join_button.pressed.connect(_join_server)
    menu.add_child(join_button)

    var online_button := Button.new()
    online_button.text = "Masuk Dunia Online"
    online_button.pressed.connect(_join_nakama_world)
    menu.add_child(online_button)

    NakamaAuth.realtime_world_joined.connect(_on_nakama_world_joined)
    NakamaAuth.realtime_world_failed.connect(_on_nakama_world_failed)

    NakamaAuth.global_chat_message_received.connect(_on_global_chat_message)
    NakamaAuth.global_chat_presence_changed.connect(_on_global_chat_presence)
    var chat_title := Label.new()
    chat_title.text = "CHAT GLOBAL"
    chat_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(chat_title)
    global_chat_log = RichTextLabel.new()
    global_chat_log.custom_minimum_size = Vector2(270, 110)
    global_chat_log.scroll_following = true
    global_chat_log.bbcode_enabled = true
    global_chat_log.text = "Hubungkan ke dunia online untuk chat."
    menu.add_child(global_chat_log)
    var chat_row := HBoxContainer.new()
    menu.add_child(chat_row)
    global_chat_input = LineEdit.new()
    global_chat_input.placeholder_text = "Tulis pesan (maks. 240 karakter)"
    global_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    global_chat_input.max_length = 240
    global_chat_input.text_submitted.connect(_send_global_chat)
    chat_row.add_child(global_chat_input)
    var chat_send := Button.new()
    chat_send.text = "Kirim"
    chat_send.pressed.connect(func(): _send_global_chat(global_chat_input.text))
    chat_row.add_child(chat_send)

    var players_title := Label.new()
    players_title.text = "PEMAIN ONLINE DI DUNIA INI"
    players_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(players_title)
    online_players_list = RichTextLabel.new()
    online_players_list.custom_minimum_size = Vector2(270, 90)
    online_players_list.bbcode_enabled = true
    online_players_list.text = "Belum terhubung ke dunia online."
    menu.add_child(online_players_list)

    var friends_title := Label.new()
    friends_title.text = "FRIENDS & PERMINTAAN TEMAN"
    friends_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(friends_title)
    friend_username_input = LineEdit.new()
    friend_username_input.placeholder_text = "Username pemain untuk ditambahkan"
    menu.add_child(friend_username_input)
    var add_friend_button := Button.new()
    add_friend_button.text = "Kirim Permintaan Teman"
    add_friend_button.pressed.connect(_send_friend_request)
    menu.add_child(add_friend_button)
    friend_id_input = LineEdit.new()
    friend_id_input.placeholder_text = "ID pemain (terima / hapus teman)"
    menu.add_child(friend_id_input)
    var friend_actions := HBoxContainer.new()
    menu.add_child(friend_actions)
    var accept_friend_button := Button.new()
    accept_friend_button.text = "Terima"
    accept_friend_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    accept_friend_button.pressed.connect(_accept_friend_request)
    friend_actions.add_child(accept_friend_button)
    var remove_friend_button := Button.new()
    remove_friend_button.text = "Hapus"
    remove_friend_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    remove_friend_button.pressed.connect(_remove_friend)
    friend_actions.add_child(remove_friend_button)
    var refresh_friends_button := Button.new()
    refresh_friends_button.text = "Muat Ulang Teman"
    refresh_friends_button.pressed.connect(_refresh_friends)
    menu.add_child(refresh_friends_button)
    friends_log = RichTextLabel.new()
    friends_log.custom_minimum_size = Vector2(270, 100)
    friends_log.bbcode_enabled = true
    friends_log.text = "Login dan masuk dunia online untuk memakai Friends."
    menu.add_child(friends_log)
    NakamaAuth.friends_updated.connect(_on_friends_updated)
    NakamaAuth.friends_action_result.connect(_on_friends_action_result)

    var guild_title := Label.new()
    guild_title.text = "GUILD ONLINE"
    guild_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(guild_title)
    guild_name_input = LineEdit.new()
    guild_name_input.placeholder_text = "Nama guild baru (3–32 karakter)"
    menu.add_child(guild_name_input)
    var create_guild_button := Button.new()
    create_guild_button.text = "Buat Guild Online"
    create_guild_button.pressed.connect(_create_online_guild)
    menu.add_child(create_guild_button)
    guild_search_input = LineEdit.new()
    guild_search_input.placeholder_text = "Cari nama guild"
    menu.add_child(guild_search_input)
    var guild_search_button := Button.new()
    guild_search_button.text = "Cari Guild Terbuka"
    guild_search_button.pressed.connect(_search_online_guilds)
    menu.add_child(guild_search_button)
    guild_id_input = LineEdit.new()
    guild_id_input.placeholder_text = "ID guild untuk bergabung / pilih"
    menu.add_child(guild_id_input)
    var guild_join_button := Button.new()
    guild_join_button.text = "Gabung Guild"
    guild_join_button.pressed.connect(_join_online_guild)
    menu.add_child(guild_join_button)
    var guild_member_row := HBoxContainer.new()
    menu.add_child(guild_member_row)
    guild_member_id_input = LineEdit.new()
    guild_member_id_input.placeholder_text = "ID pemain untuk undang"
    guild_member_id_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    guild_member_row.add_child(guild_member_id_input)
    var guild_invite_button := Button.new()
    guild_invite_button.text = "Undang"
    guild_invite_button.pressed.connect(_invite_online_guild_member)
    guild_member_row.add_child(guild_invite_button)
    var guild_role_row := HBoxContainer.new()
    menu.add_child(guild_role_row)
    var guild_promote_button := Button.new()
    guild_promote_button.text = "Naikkan Rank"
    guild_promote_button.pressed.connect(_promote_online_guild_member)
    guild_role_row.add_child(guild_promote_button)
    var guild_demote_button := Button.new()
    guild_demote_button.text = "Turunkan Rank"
    guild_demote_button.pressed.connect(_demote_online_guild_member)
    guild_role_row.add_child(guild_demote_button)
    var guild_kick_button := Button.new()
    guild_kick_button.text = "Keluarkan"
    guild_kick_button.pressed.connect(_kick_online_guild_member)
    guild_role_row.add_child(guild_kick_button)
    var guild_raid_button := Button.new()
    guild_raid_button.text = "Serang Guild Raid (Harian)"
    guild_raid_button.pressed.connect(_attack_online_guild_raid)
    menu.add_child(guild_raid_button)
    var guild_raid_refresh := Button.new()
    guild_raid_refresh.text = "Muat Status & Leaderboard Raid"
    guild_raid_refresh.pressed.connect(_refresh_online_guild_raid_status)
    menu.add_child(guild_raid_refresh)
    guild_raid_log = RichTextLabel.new()
    guild_raid_log.custom_minimum_size = Vector2(270, 120)
    guild_raid_log.bbcode_enabled = true
    guild_raid_log.text = "Boss guild belum dimuat."
    menu.add_child(guild_raid_log)
    NakamaAuth.guild_raid_status_updated.connect(_on_guild_raid_status_updated)

    var market_title := Label.new()
    market_title.text = "PASAR PEMAIN ONLINE"
    market_title.add_theme_font_size_override("font_size", 14)
    menu.add_child(market_title)
    var market_inventory_button := Button.new()
    market_inventory_button.text = "Cek Inventori Server"
    market_inventory_button.pressed.connect(_refresh_market_inventory)
    menu.add_child(market_inventory_button)
    NakamaAuth.market_inventory_updated.connect(_on_market_inventory_updated)
    market_item_input = LineEdit.new()
    market_item_input.placeholder_text = "Item: iron_ore / slime_gel / healing_herb / wolf_fang"
    menu.add_child(market_item_input)
    var market_values := HBoxContainer.new()
    menu.add_child(market_values)
    market_quantity_input = LineEdit.new()
    market_quantity_input.placeholder_text = "Jumlah"
    market_quantity_input.custom_minimum_size.x = 65
    market_values.add_child(market_quantity_input)
    market_price_input = LineEdit.new()
    market_price_input.placeholder_text = "Harga gold total"
    market_price_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    market_values.add_child(market_price_input)
    var market_list_button := Button.new()
    market_list_button.text = "Pasang Barang"
    market_list_button.pressed.connect(_create_market_listing)
    menu.add_child(market_list_button)
    var market_browse_button := Button.new()
    market_browse_button.text = "Muat Pasar"
    market_browse_button.pressed.connect(_browse_market)
    menu.add_child(market_browse_button)
    market_listing_id_input = LineEdit.new()
    market_listing_id_input.placeholder_text = "ID listing untuk beli / batal"
    menu.add_child(market_listing_id_input)
    var market_actions := HBoxContainer.new()
    menu.add_child(market_actions)
    var market_buy_button := Button.new()
    market_buy_button.text = "Beli"
    market_buy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    market_buy_button.pressed.connect(_buy_market_listing)
    market_actions.add_child(market_buy_button)
    var market_cancel_button := Button.new()
    market_cancel_button.text = "Batalkan"
    market_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    market_cancel_button.pressed.connect(_cancel_market_listing)
    market_actions.add_child(market_cancel_button)
    market_log = RichTextLabel.new()
    market_log.custom_minimum_size = Vector2(270, 120)
    market_log.bbcode_enabled = true
    market_log.text = "Pasar pemain belum dimuat."
    menu.add_child(market_log)
    NakamaAuth.market_updated.connect(_on_market_updated)
    NakamaAuth.market_action_result.connect(_on_market_action_result)
    var guild_refresh_button := Button.new()
    guild_refresh_button.text = "Anggota"
    guild_refresh_button.pressed.connect(_refresh_online_guild_members)
    menu.add_child(guild_refresh_button)
    var guild_leave_button := Button.new()
    guild_leave_button.text = "Keluar Guild"
    guild_leave_button.pressed.connect(_leave_online_guild)
    menu.add_child(guild_leave_button)
    guild_log = RichTextLabel.new()
    guild_log.custom_minimum_size = Vector2(270, 120)
    guild_log.bbcode_enabled = true
    guild_log.text = "Buat atau cari guild setelah login online."
    menu.add_child(guild_log)
    NakamaAuth.guilds_updated.connect(_on_guilds_updated)
    NakamaAuth.guild_action_result.connect(_on_guild_action_result)

    status_label = Label.new()
    status_label.text = "Pilih Daftar atau Login untuk akun online."
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    menu.add_child(status_label)
    if NakamaAuth.is_authenticated():
        status_label.text = "Sesi tersimpan: " + NakamaAuth.get_username()

    var help := Label.new()
    help.text = "PC: WASD bergerak • Space lompat • Klik untuk kamera"
    help.add_theme_font_size_override("font_size", 10)
    menu.add_child(help)

    _build_touch_controls(layer)
    _refresh_progression_hud()
    Presentation.apply_ui(layer, self)

func _build_touch_controls(layer: CanvasLayer) -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    var compact := viewport_size.x < 700.0

    # Left movement pad stays inside the safe screen area on narrow phones.
    var pad := GridContainer.new()
    pad.name = "MovementPad"
    pad.columns = 3
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position = Vector2(12, -145 if compact else -170)
    pad.add_theme_constant_override("h_separation", 4)
    pad.add_theme_constant_override("v_separation", 4)
    layer.add_child(pad)
    _add_action_button(pad, "", "", compact)
    _add_action_button(pad, "▲", "move_forward", compact)
    _add_action_button(pad, "", "", compact)
    _add_action_button(pad, "◀", "move_left", compact)
    _add_action_button(pad, "▼", "move_back", compact)
    _add_action_button(pad, "▶", "move_right", compact)

    # Combat and army commands use a compact two-column cluster at bottom-right.
    _add_combat_button(layer, "ATTACK", Vector2.ZERO, "attack")
    _add_combat_button(layer, "SOUL", Vector2.ZERO, "bolt")
    _add_combat_button(layer, "NOVA", Vector2.ZERO, "nova")
    _add_combat_button(layer, "FOLLOW", Vector2.ZERO, "follow")
    _add_combat_button(layer, "GUARD", Vector2.ZERO, "guard")
    _add_combat_button(layer, "HUNT", Vector2.ZERO, "hunt")
    _add_combat_button(layer, "GATHER", Vector2.ZERO, "gather")
    _add_combat_button(layer, "SPECIAL", Vector2.ZERO, "special")

    var jump_button := Button.new()
    jump_button.name = "JumpButton"
    jump_button.text = "JUMP"
    jump_button.custom_minimum_size = Vector2(76, 40) if compact else Vector2(88, 48)
    jump_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    jump_button.position = Vector2(-10 - jump_button.custom_minimum_size.x, -220 if compact else -250)
    jump_button.button_down.connect(func(): Input.action_press("jump"))
    jump_button.button_up.connect(func(): Input.action_release("jump"))
    layer.add_child(jump_button)

    progression_label = Label.new()
    progression_label.position = Vector2(12, 58)
    progression_label.add_theme_font_size_override("font_size", 13)
    progression_label.add_theme_color_override("font_color", Color(0.95, 0.84, 0.62))
    layer.add_child(progression_label)

func _add_combat_button(layer: CanvasLayer, caption: String, _offset: Vector2, action: String) -> void:
    var actions := ["attack", "bolt", "nova", "follow", "guard", "hunt", "gather", "special"]
    var index := actions.find(action)
    if index < 0:
        return
    var viewport_size := get_viewport().get_visible_rect().size
    var compact := viewport_size.x < 700.0
    var button_size := Vector2(74, 42) if compact else Vector2(92, 48)
    var column := index % 2
    var row := int(index / 2)
    var button := Button.new()
    button.name = "Action_" + action
    button.text = caption
    button.custom_minimum_size = button_size
    button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    button.position = Vector2(
        -10.0 - float(column + 1) * (button_size.x + 4.0),
        -10.0 - float(row + 1) * (button_size.y + 4.0)
    )
    button.add_theme_font_size_override("font_size", 10 if compact else 12)
    button.focus_mode = Control.FOCUS_NONE
    button.pressed.connect(func(): _combat_action(action))
    layer.add_child(button)

func _add_action_button(parent: GridContainer, caption: String, action: String, compact: bool = true) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(52, 44) if compact else Vector2(62, 54)
    button.focus_mode = Control.FOCUS_NONE
    button.disabled = action.is_empty()
    if not action.is_empty():
        button.button_down.connect(func(): Input.action_press(action))
        button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)

func _join_nakama_world() -> void:
    NakamaAuth.configure_server(address_input.text, 7350)
    if not NakamaAuth.is_authenticated():
        _set_status("Login akun Nakama terlebih dahulu.")
        return
    _set_status("Menghubungkan ke dunia Eternal Kingdom...")
    NakamaAuth.connect_realtime_world("eternal_kingdom_global")

func _on_nakama_world_joined(match_id: String) -> void:
    var nakama_peer := NakamaAuth.get_multiplayer_peer()
    if nakama_peer == null:
        _set_status("Bridge online gagal menyiapkan koneksi pemain.")
        return
    multiplayer.multiplayer_peer = nakama_peer
    if not multiplayer.peer_connected.is_connected(_on_peer_connected):
        multiplayer.peer_connected.connect(_on_peer_connected)
    if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
        multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    _spawn_local_player()
    if not multiplayer.is_server():
        rpc_id(1, "request_existing_players")
    _refresh_online_player_list()
    _set_status("Masuk dunia online! Ruang: %s" % match_id)

func _on_nakama_world_failed(message: String) -> void:
    _set_status(message)

func _register_online_account() -> void:
    NakamaAuth.configure_server(address_input.text, 7350)
    NakamaAuth.register_account(email_input.text, password_input.text, username_input.text)

func _login_online_account() -> void:
    NakamaAuth.configure_server(address_input.text, 7350)
    NakamaAuth.login_account(email_input.text, password_input.text)

func _on_authentication_succeeded(user_id: String, username: String) -> void:
    _set_status("Login online berhasil: %s (%s). Server akun terhubung." % [username, user_id])

func _on_authentication_failed(message: String) -> void:
    _set_status("Akun online: " + message)

func _start_server() -> void:
    var peer := ENetMultiplayerPeer.new()
    var result := peer.create_server(PORT, MAX_CLIENTS)
    if result != OK:
        _set_status("Server gagal dimulai. Kode: %s" % result)
        return
    multiplayer.multiplayer_peer = peer
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    _spawn_local_player()
    _set_status("Host aktif di port %d. Pemain lain dapat Join memakai IP host." % PORT)

func _join_server() -> void:
    var host_address := address_input.text.strip_edges()
    if host_address.is_empty():
        _set_status("Masukkan alamat IP server.")
        return
    var peer := ENetMultiplayerPeer.new()
    var result := peer.create_client(host_address, PORT)
    if result != OK:
        _set_status("Tidak bisa menghubungi server. Kode: %s" % result)
        return
    multiplayer.multiplayer_peer = peer
    multiplayer.connected_to_server.connect(_on_connected_to_server)
    multiplayer.connection_failed.connect(func(): _set_status("Koneksi gagal. Periksa IP, port 7777, dan server."))
    multiplayer.server_disconnected.connect(func(): _set_status("Koneksi ke server terputus."))
    _set_status("Menghubungkan ke %s:%d ..." % [host_address, PORT])

func _on_connected_to_server() -> void:
    _spawn_local_player()
    _set_status("Terhubung! Selamat datang di Eternal Kingdom.")
    rpc_id(1, "request_existing_players")

func _on_peer_connected(peer_id: int) -> void:
    if multiplayer.is_server():
        rpc("spawn_remote_player", peer_id)
    _refresh_online_player_list()

func _on_peer_disconnected(peer_id: int) -> void:
    _remove_remote_player(peer_id)
    _refresh_online_player_list()

@rpc("any_peer", "reliable")
func request_existing_players() -> void:
    if not multiplayer.is_server():
        return
    var requester := multiplayer.get_remote_sender_id()
    rpc_id(requester, "spawn_remote_player", 1)
    for peer_id in multiplayer.get_peers():
        rpc_id(requester, "spawn_remote_player", peer_id)

@rpc("authority", "call_local", "reliable")
func spawn_remote_player(peer_id: int) -> void:
    if peer_id == multiplayer.get_unique_id() or remote_players.has(peer_id):
        return
    var player := PLAYER_SCENE.instantiate() as ShadowLordPlayer
    player.name = "RemotePlayer_%d" % peer_id
    player.is_local = false
    player.position = Vector3(float(peer_id % 5) * 2.0, 0.1, -3.0)
    add_child(player)
    remote_players[peer_id] = player
    _refresh_online_player_list()

func _spawn_local_player() -> void:
    if is_instance_valid(local_player):
        return
    local_player = PLAYER_SCENE.instantiate() as ShadowLordPlayer
    local_player.name = "LocalPlayer"
    local_player.is_local = true
    local_player.position = Vector3(0, 0.1, 2)
    add_child(local_player)
    local_player.add_to_group("players")
    var combat_component := Node.new()
    combat_component.name = "NecromancerCombat"
    combat_component.set_script(preload("res://scripts/necromancer_combat.gd"))
    local_player.add_child(combat_component)
    local_player.state_changed.connect(_on_local_state_changed)
    _refresh_online_player_list()

func _remove_remote_player(peer_id: int) -> void:
    if remote_players.has(peer_id):
        remote_players[peer_id].queue_free()
        remote_players.erase(peer_id)
    _refresh_online_player_list()

func _refresh_online_player_list() -> void:
    if not is_instance_valid(online_players_list):
        return
    if not multiplayer.has_multiplayer_peer():
        online_players_list.text = "Belum terhubung ke dunia online."
        return
    var ids: Array[int] = []
    var local_id := multiplayer.get_unique_id()
    if local_id > 0:
        ids.append(local_id)
    for peer_id in remote_players.keys():
        var id := int(peer_id)
        if id != local_id and not ids.has(id):
            ids.append(id)
    ids.sort()
    var lines := PackedStringArray()
    for id in ids:
        if id == local_id:
            var player_name := NakamaAuth.get_username()
            if player_name.is_empty():
                player_name = "Kamu"
            lines.append("[color=gold]● %s (Kamu)[/color]" % player_name)
        else:
            lines.append("[color=lightgreen]● Pemain #%d[/color]" % id)
    online_players_list.text = "\n".join(lines) if not lines.is_empty() else "Menunggu pemain lain bergabung..."

func _on_local_state_changed(pos: Vector3, yaw: float) -> void:
    if not multiplayer.has_multiplayer_peer():
        return
    if multiplayer.is_server():
        rpc("update_remote_player", 1, pos, yaw)
    else:
        rpc_id(1, "submit_player_state", pos, yaw)

@rpc("any_peer", "unreliable")
func submit_player_state(pos: Vector3, yaw: float) -> void:
    if not multiplayer.is_server():
        return
    var sender := multiplayer.get_remote_sender_id()
    rpc("update_remote_player", sender, pos, yaw)

@rpc("authority", "call_local", "unreliable")
func update_remote_player(peer_id: int, pos: Vector3, yaw: float) -> void:
    if remote_players.has(peer_id):
        (remote_players[peer_id] as ShadowLordPlayer).apply_remote_state(pos, yaw)

func _set_status(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = message

func _send_friend_request() -> void:
    NakamaAuth.send_friend_request(friend_username_input.text)

func _accept_friend_request() -> void:
    NakamaAuth.accept_friend_request(friend_id_input.text)

func _remove_friend() -> void:
    NakamaAuth.remove_friend(friend_id_input.text)

func _refresh_friends() -> void:
    NakamaAuth.refresh_friends()

func _on_friends_updated(display_text: String) -> void:
    if is_instance_valid(friends_log):
        friends_log.text = display_text

func _on_friends_action_result(message: String) -> void:
    _set_status(message)

func _send_global_chat(message: String) -> void:
    if message.strip_edges().is_empty():
        return
    NakamaAuth.send_global_chat(message)
    global_chat_input.clear()

func _on_global_chat_message(sender: String, message: String) -> void:
    if is_instance_valid(global_chat_log):
        global_chat_log.append_text("\\n[color=gold]%s:[/color] %s" % [sender, message])

func _on_global_chat_presence(message: String) -> void:
    if is_instance_valid(global_chat_log):
        global_chat_log.append_text("\\n[color=gray]%s[/color]" % message)


func _create_online_guild() -> void:
    NakamaAuth.create_online_guild(guild_name_input.text, "Guild petualang Eternal Kingdom.")

func _search_online_guilds() -> void:
    NakamaAuth.search_online_guilds(guild_search_input.text)

func _join_online_guild() -> void:
    NakamaAuth.join_online_guild(guild_id_input.text)

func _invite_online_guild_member() -> void:
    NakamaAuth.invite_online_guild_member(guild_member_id_input.text)

func _refresh_online_guild_members() -> void:
    NakamaAuth.refresh_online_guild_members()

func _leave_online_guild() -> void:
    NakamaAuth.leave_online_guild()

func _on_guilds_updated(display_text: String) -> void:
    if is_instance_valid(guild_log):
        guild_log.text = display_text

func _on_guild_action_result(message: String) -> void:
    _set_status(message)


func _promote_online_guild_member() -> void:
    NakamaAuth.promote_online_guild_member(guild_member_id_input.text)

func _demote_online_guild_member() -> void:
    NakamaAuth.demote_online_guild_member(guild_member_id_input.text)

func _kick_online_guild_member() -> void:
    NakamaAuth.kick_online_guild_member(guild_member_id_input.text)


func _attack_online_guild_raid() -> void:
    NakamaAuth.attack_online_guild_raid()


func _refresh_online_guild_raid_status() -> void:
    NakamaAuth.refresh_online_guild_raid_status()

func _on_guild_raid_status_updated(display_text: String) -> void:
    if is_instance_valid(guild_raid_log):
        guild_raid_log.text = display_text


func _refresh_market_inventory() -> void:
    NakamaAuth.refresh_market_inventory()

func _on_market_inventory_updated(display_text: String) -> void:
    if is_instance_valid(market_log):
        market_log.text = display_text

func _create_market_listing() -> void:
    NakamaAuth.create_player_market_listing(market_item_input.text, market_quantity_input.text, market_price_input.text)

func _browse_market() -> void:
    NakamaAuth.browse_player_market()

func _buy_market_listing() -> void:
    NakamaAuth.buy_player_market_listing(market_listing_id_input.text)

func _cancel_market_listing() -> void:
    NakamaAuth.cancel_player_market_listing(market_listing_id_input.text)

func _on_market_updated(display_text: String) -> void:
    if is_instance_valid(market_log):
        market_log.text = display_text

func _on_market_action_result(message: String) -> void:
    _set_status(message)
