extends Node2D
## 2D isometric runtime: Shadow-only training grounds, monster ecology, and basic combat.
## The original 3D implementation remains on the godot-migration branch.

const TILE_W := 64.0
const TILE_H := 32.0
const MAP_SIZE := 20
const FOOD_PATCHES: Array[Vector2] = [Vector2(3, 8), Vector2(15, 7), Vector2(13, 16), Vector2(5, 16)]

var player_cell := Vector2(8.0, 8.0)
var camera_cell := Vector2(8.0, 8.0)
var attack_effect_timer := 0.0
var move_axis := Vector2.ZERO
var move_velocity := Vector2.ZERO
const PLAYER_MOVE_SPEED := 2.35
const PLAYER_ACCELERATION := 10.0
const PLAYER_DECELERATION := 15.0
var joystick_active := false
var joystick_touch_index := -1
var joystick_vector := Vector2.ZERO
var joystick_center := Vector2.ZERO
const JOYSTICK_RADIUS := 64.0
var held := {"up": false, "down": false, "left": false, "right": false}
var training_cooldown := 0.0
var archery_cooldown := 0.0
var status_text := "Desa Elarion — tempat latihan"
var local_xp := 0
var slimes := [Vector2(3.0, 5.0), Vector2(16.0, 12.0), Vector2(14.0, 4.0)]
var slime_wander := [0.0, 1.2, 2.4]
var slime_hp := [20, 20, 20]
var slime_hunger := [18.0, 42.0, 58.0]
var slime_growth := [1.0, 1.0, 1.0]
var slime_attack_timer := [0.0, 0.0, 0.0]
var slime_reproduction_timer := 0.0
var wild_monsters: Array[Dictionary] = [
    {"species": "Dread Wolf", "position": Vector2(2.0, 13.0), "home": Vector2(2.0, 13.0), "habitat": "Hutan Barat", "hp": 34, "max_hp": 34, "attack": 7, "speed": 0.78, "cooldown": 0.0, "wander": 0.0},
    {"species": "Skeleton", "position": Vector2(17.0, 5.0), "home": Vector2(17.0, 5.0), "habitat": "Reruntuhan Utara", "hp": 42, "max_hp": 42, "attack": 6, "speed": 0.48, "cooldown": 0.0, "wander": 1.0},
    {"species": "Goblin Raider", "position": Vector2(17.0, 16.0), "home": Vector2(17.0, 16.0), "habitat": "Perkemahan Timur", "hp": 30, "max_hp": 30, "attack": 8, "speed": 0.62, "cooldown": 0.0, "wander": 2.0},
    {"species": "Orc Brute", "position": Vector2(2.0, 17.0), "home": Vector2(2.0, 17.0), "habitat": "Lembah Orc", "hp": 68, "max_hp": 68, "attack": 11, "speed": 0.38, "cooldown": 0.0, "wander": 3.0}
]
var wild_respawn_queue: Array[Dictionary] = []
var territory_review_timer := 0.0
var territory_control: Dictionary = {}
var territory_claim_progress: Dictionary = {}
var wild_monster_reproduction_cooldowns: Dictionary = {"Dread Wolf": 0.0, "Skeleton": 0.0, "Goblin Raider": 0.0, "Orc Brute": 0.0}
var player_hp := 100
var player_max_hp := 100
var player_attack_cooldown := 0.0
var mana_regen_accumulator := 0.0
var hit_flash := 0.0
var world_time := 0.0
var visual_refresh_accumulator := 0.0
var hud_refresh_accumulator := 0.0
var panel_refresh_accumulator := 0.0
var autosave_accumulator := 0.0
const AUTOSAVE_INTERVAL := 10.0
var movement_phase := 0.0
var shadow_formation := "follow"
var shadows: Array[Dictionary] = []
var ui_layer: CanvasLayer
var hud_panel: PanelContainer
var ui_action_buttons: Dictionary = {}
var ui_move_buttons: Dictionary = {}
var xp_label: Label
var status_label: Label
var startup_loading_layer: CanvasLayer
var startup_loading_progress: ProgressBar
var startup_loading_subtitle: Label
var startup_loading_elapsed := 0.0
var startup_loading_finished := false
var inventory_panel: PanelContainer
var inventory_label: Label
var inventory_button: Button
var army_button: Button
var army_panel: PanelContainer
var army_label: Label
var army_stack: VBoxContainer
var craft_button: Button
var territory_button: Button
var territory_panel: PanelContainer
var territory_label: Label
var kingdom_button: Button
var kingdom_panel: PanelContainer
var kingdom_label: Label
var kingdom_income_timer := 0.0
var kingdom_buildings: Dictionary = {"hall": 0, "barracks": 0, "watchtower": 0, "treasury": 0}
var kingdom_claims: Dictionary = {"Hutan Barat": false, "Reruntuhan Utara": false, "Perkemahan Timur": false, "Lembah Orc": false}
var enemy_controlled_regions: Dictionary = {"Hutan Barat": false, "Reruntuhan Utara": false, "Perkemahan Timur": false, "Lembah Orc": false}
var kingdom_region_integrity: Dictionary = {"Hutan Barat": 3, "Reruntuhan Utara": 3, "Perkemahan Timur": 3, "Lembah Orc": 3}
var enemy_kingdom_timer := 55.0
var enemy_kingdom_siege: Dictionary = {}
var enemy_kingdom_troops: Array[Dictionary] = []
var enemy_kingdom_raids_repulsed := 0
var last_siege_report := "Belum ada laporan pengepungan."

func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    startup_loading_layer = _show_loading_screen()
    await get_tree().process_frame

    _set_loading_stage("MENYIAPKAN KARAKTER...", 12.0)
    player_max_hp = PlayerProgression.max_hp
    player_hp = PlayerProgression.hp
    await get_tree().process_frame

    _set_loading_stage("MEMUAT PASUKAN SHADOW...", 28.0)
    _load_shadows()
    await get_tree().process_frame

    _set_loading_stage("MEMUAT KERAJAAN...", 45.0)
    _load_kingdom()
    await get_tree().process_frame

    _set_loading_stage("MEMUAT DUNIA DAN HABITAT...", 62.0)
    _load_world_state()
    camera_cell = player_cell
    await get_tree().process_frame

    _set_loading_stage("MENYIAPKAN ANTARMUKA...", 84.0)
    _build_mobile_ui()
    queue_redraw()
    await get_tree().process_frame

    _set_loading_stage("SIAP! MEMASUKI KERAJAAN...", 100.0)
    await _finish_loading_screen(startup_loading_layer)
    startup_loading_finished = true

func _show_loading_screen() -> CanvasLayer:
    var layer := CanvasLayer.new()
    layer.name = "IsometricStartupLoading"
    layer.layer = 100
    add_child(layer)
    var backdrop := ColorRect.new()
    backdrop.color = Color("#080d19")
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(backdrop)
    var title := Label.new()
    title.text = "SHADOW LORD"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    title.offset_left = -190
    title.offset_right = 190
    title.offset_top = -58
    title.offset_bottom = -18
    title.add_theme_font_size_override("font_size", 32)
    title.add_theme_color_override("font_color", Color("#e7c987"))
    backdrop.add_child(title)
    var subtitle := Label.new()
    subtitle.name = "LoadingSubtitle"
    subtitle.text = "ETERNAL KINGDOM  •  MEMUAT DUNIA..."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    subtitle.offset_left = -190
    subtitle.offset_right = 190
    subtitle.offset_top = 2
    subtitle.offset_bottom = 28
    subtitle.add_theme_font_size_override("font_size", 12)
    subtitle.add_theme_color_override("font_color", Color("#9eabc2"))
    backdrop.add_child(subtitle)
    startup_loading_subtitle = subtitle
    var progress := ProgressBar.new()
    progress.name = "LoadingProgress"
    progress.min_value = 0
    progress.max_value = 100
    progress.value = 12
    progress.show_percentage = false
    progress.set_anchors_preset(Control.PRESET_CENTER)
    progress.offset_left = -135
    progress.offset_right = 135
    progress.offset_top = 48
    progress.offset_bottom = 62
    layer.add_child(progress)
    startup_loading_progress = progress
    return layer


func _set_loading_stage(message: String, percent: float) -> void:
    if is_instance_valid(startup_loading_subtitle):
        startup_loading_subtitle.text = "ETERNAL KINGDOM  •  " + message
    if is_instance_valid(startup_loading_progress):
        startup_loading_progress.value = clampf(percent, 0.0, 100.0)


func _finish_loading_screen(layer: CanvasLayer) -> void:
    if not is_instance_valid(layer):
        return
    var progress := layer.get_node_or_null("LoadingProgress") as ProgressBar
    if progress != null:
        progress.value = 100
    var fade := create_tween()
    fade.tween_property(layer, "modulate:a", 0.0, 0.35)
    await fade.finished
    if is_instance_valid(layer):
        layer.queue_free()

func _process(delta: float) -> void:
    if not startup_loading_finished and is_instance_valid(startup_loading_layer):
        startup_loading_elapsed += delta
        if startup_loading_elapsed >= 20.0:
            startup_loading_finished = true
            startup_loading_layer.queue_free()
            startup_loading_layer = null
            push_error("Startup loading exceeded 20 seconds; loading overlay was dismissed to avoid an endless loading screen.")
    autosave_accumulator += delta
    if autosave_accumulator >= AUTOSAVE_INTERVAL:
        autosave_accumulator = 0.0
        _save_game()
    world_time += delta
    camera_cell = camera_cell.lerp(player_cell, 1.0 - exp(-delta * 12.0))
    attack_effect_timer = maxf(0.0, attack_effect_timer - delta)
    if move_axis.length_squared() > 0.0:
        movement_phase += delta * 8.0 * move_velocity.length() / PLAYER_MOVE_SPEED
    else:
        movement_phase = 0.0
    training_cooldown = maxf(0.0, training_cooldown - delta)
    archery_cooldown = maxf(0.0, archery_cooldown - delta)
    player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
    hit_flash = maxf(0.0, hit_flash - delta)
    mana_regen_accumulator += delta
    if mana_regen_accumulator >= 2.0:
        mana_regen_accumulator = 0.0
        if PlayerProgression.mana < PlayerProgression.max_mana:
            PlayerProgression.mana = mini(PlayerProgression.max_mana, PlayerProgression.mana + 3)
            PlayerProgression.save_data()
    var keyboard_axis := Vector2(
        float(held["right"]) - float(held["left"]),
        float(held["down"]) - float(held["up"])
    )
    move_axis = (keyboard_axis + joystick_vector).limit_length(1.0)
    var target_velocity := Vector2.ZERO
    if move_axis.length_squared() > 0.0:
        # Convert screen-space input to isometric movement while preserving analog magnitude.
        var grid_direction := Vector2(move_axis.x + move_axis.y, move_axis.y - move_axis.x).normalized()
        target_velocity = grid_direction * PLAYER_MOVE_SPEED * move_axis.length()
    var response := PLAYER_ACCELERATION if move_axis.length_squared() > 0.0 else PLAYER_DECELERATION
    move_velocity = move_velocity.move_toward(target_velocity, response * delta)
    if move_velocity.length_squared() > 0.0001:
        var movement := move_velocity * delta
        var next_cell := player_cell + movement
        next_cell.x = clampf(next_cell.x, 0.5, MAP_SIZE - 0.5)
        next_cell.y = clampf(next_cell.y, 0.5, MAP_SIZE - 0.5)
        if _is_walkable_cell(next_cell):
            player_cell = next_cell
        else:
            # Axis-separated collision lets the hero slide along walls instead of freezing.
            var slide_x := Vector2(clampf(player_cell.x + movement.x, 0.5, MAP_SIZE - 0.5), player_cell.y)
            if _is_walkable_cell(slide_x):
                player_cell = slide_x
            var slide_y := Vector2(player_cell.x, clampf(player_cell.y + movement.y, 0.5, MAP_SIZE - 0.5))
            if _is_walkable_cell(slide_y):
                player_cell = slide_y
    _process_shadow_squad(delta)
    _process_kingdom_economy(delta)
    _process_enemy_kingdom(delta)
    for i in range(slimes.size()):
        slime_attack_timer[i] = maxf(0.0, slime_attack_timer[i] - delta)
        var distance_to_player: float = slimes[i].distance_to(player_cell)
        slime_hunger[i] = minf(100.0, slime_hunger[i] + delta * 1.4)
        var guarding_shadow := _nearest_shadow_index(slimes[i]) if shadow_formation == "guard" else -1
        if guarding_shadow >= 0 and slimes[i].distance_to(shadows[guarding_shadow]["position"]) < 0.9 and slime_attack_timer[i] <= 0.0:
            slime_attack_timer[i] = 1.6
            var guarded: Dictionary = shadows[guarding_shadow]
            guarded["hp"] = maxi(0, int(guarded["hp"]) - 4)
            if int(guarded["hp"]) <= 0:
                var fallen_species := str(guarded["species"])
                shadows.remove_at(guarding_shadow)
                _save_shadows()
                _set_status("%s gugur selamanya saat menjaga wilayah!" % fallen_species)
            else:
                shadows[guarding_shadow] = guarded
                _save_shadows()
                _set_status("Shadow diserang! HP %d/%d" % [int(guarded["hp"]), int(guarded["max_hp"])])
            continue
        if distance_to_player < 4.2:
            if distance_to_player > 0.85:
                slimes[i] += (player_cell - slimes[i]).normalized() * 1.05 * delta
            elif slime_attack_timer[i] <= 0.0:
                slime_attack_timer[i] = 1.6
                PlayerProgression.take_damage(4)
                player_hp = PlayerProgression.hp
                hit_flash = 0.18
                _set_status("Slime menyerang! HP %d/%d" % [player_hp, player_max_hp])
        else:
            if slime_hunger[i] >= 65.0:
                var food_target := _nearest_food_patch(slimes[i])
                if slimes[i].distance_to(food_target) <= 0.7:
                    slime_hunger[i] = 0.0
                    slime_growth[i] = minf(1.8, slime_growth[i] + 0.08)
                    slime_hp[i] = mini(20 + int((slime_growth[i] - 1.0) * 10.0), slime_hp[i] + 3)
                else:
                    slimes[i] += (food_target - slimes[i]).normalized() * 0.62 * delta
            else:
                slime_wander[i] += delta
                if slime_wander[i] >= 2.8 + float(i) * 0.4:
                    slime_wander[i] = 0.0
                    var drift := Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8))
                    slimes[i] += drift
                    slimes[i].x = clampf(slimes[i].x, 1.0, MAP_SIZE - 1.0)
                    slimes[i].y = clampf(slimes[i].y, 1.0, MAP_SIZE - 1.0)
    _process_wild_monsters(delta)
    _process_wild_respawns(delta)
    _process_wild_ecology(delta)
    _process_wild_territory_dominance(delta)
    _process_slime_reproduction(delta)
    hud_refresh_accumulator += delta
    if hud_refresh_accumulator >= 0.15:
        hud_refresh_accumulator = 0.0
        if xp_label:
            xp_label.text = "Lv.%d XP %d/%d  HP %d/%d  MP %d  Gold %d  Core %d  Shadow %d" % [PlayerProgression.level, PlayerProgression.xp, PlayerProgression.xp_to_next, player_hp, player_max_hp, PlayerProgression.mana, PlayerProgression.gold, int(PlayerProgression.inventory.get("slime_core", 0)), shadows.size()]
    panel_refresh_accumulator += delta
    if panel_refresh_accumulator >= 0.35:
        panel_refresh_accumulator = 0.0
        if territory_panel and territory_panel.visible:
            _refresh_territory_panel()
        if kingdom_panel and kingdom_panel.visible:
            _refresh_kingdom_panel()
    visual_refresh_accumulator += delta
    # Let Godot redraw on every rendered frame; the old 30 FPS redraw gate caused visible judder.
    queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
        _save_game()

func _save_game() -> void:
    PlayerProgression.save_data()
    _save_shadows()
    _save_kingdom()
    var cfg := ConfigFile.new()
    cfg.set_value("world", "version", 1)
    cfg.set_value("world", "player_cell", player_cell)
    cfg.set_value("world", "slimes", slimes)
    cfg.set_value("world", "slime_hp", slime_hp)
    cfg.set_value("world", "slime_hunger", slime_hunger)
    cfg.set_value("world", "slime_growth", slime_growth)
    cfg.set_value("world", "slime_wander", slime_wander)
    cfg.set_value("world", "wild_monsters", wild_monsters)
    cfg.set_value("world", "wild_respawn_queue", wild_respawn_queue)
    cfg.set_value("world", "territory_control", territory_control)
    cfg.set_value("world", "territory_claim_progress", territory_claim_progress)
    cfg.set_value("world", "wild_monster_reproduction_cooldowns", wild_monster_reproduction_cooldowns)
    cfg.set_value("world", "slime_reproduction_timer", slime_reproduction_timer)
    cfg.save("user://shadowlord_world.cfg")

func _load_world_state() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://shadowlord_world.cfg") != OK:
        return
    player_cell = cfg.get_value("world", "player_cell", player_cell)
    slimes = cfg.get_value("world", "slimes", slimes)
    slime_hp = cfg.get_value("world", "slime_hp", slime_hp)
    slime_hunger = cfg.get_value("world", "slime_hunger", slime_hunger)
    slime_growth = cfg.get_value("world", "slime_growth", slime_growth)
    slime_wander = cfg.get_value("world", "slime_wander", slime_wander)
    wild_monsters = cfg.get_value("world", "wild_monsters", wild_monsters)
    wild_respawn_queue = cfg.get_value("world", "wild_respawn_queue", wild_respawn_queue)
    territory_control = cfg.get_value("world", "territory_control", territory_control)
    territory_claim_progress = cfg.get_value("world", "territory_claim_progress", territory_claim_progress)
    wild_monster_reproduction_cooldowns = cfg.get_value("world", "wild_monster_reproduction_cooldowns", wild_monster_reproduction_cooldowns)
    slime_reproduction_timer = float(cfg.get_value("world", "slime_reproduction_timer", slime_reproduction_timer))

func _iso(cell: Vector2) -> Vector2:
    var viewport_size := get_viewport_rect().size
    var map_center := Vector2(0.0, (MAP_SIZE - 1) * TILE_H * 0.5)
    var map_scale := minf(viewport_size.x / 720.0, viewport_size.y / 660.0)
    var iso_position := Vector2((cell.x - cell.y) * TILE_W * 0.5, (cell.x + cell.y) * TILE_H * 0.5)
    var camera_position := Vector2((camera_cell.x - camera_cell.y) * TILE_W * 0.5, (camera_cell.x + camera_cell.y) * TILE_H * 0.5)
    return viewport_size * 0.5 + (iso_position - camera_position) * map_scale

func _is_walkable_cell(cell: Vector2) -> bool:
    # True means the destination is clear; false means it overlaps a wall segment.
    # The south gate is the only opening in the enclosure.
    if cell.x <= 5.15 and cell.y >= 4.0 and cell.y <= 10.0:
        return false
    if cell.x >= 10.85 and cell.y >= 4.0 and cell.y <= 10.0:
        return false
    if cell.y <= 4.15 and cell.x >= 5.0 and cell.x <= 11.0:
        return false
    if cell.y >= 9.95 and cell.x >= 5.0 and cell.x <= 11.0:
        return cell.x >= 5.5 and cell.x <= 10.5
    return true

func _diamond(center: Vector2, color: Color, outline: Color = Color(0.10, 0.12, 0.13)) -> void:
    var points := PackedVector2Array([
        center + Vector2(0, -TILE_H * 0.5),
        center + Vector2(TILE_W * 0.5, 0),
        center + Vector2(0, TILE_H * 0.5),
        center + Vector2(-TILE_W * 0.5, 0)
    ])
    draw_colored_polygon(points, color)
    draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), outline, 1.0, false)

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color("#111923"))
    # Ground tiles with deterministic color variation for a crisp pixel-art look.
    for y in range(MAP_SIZE):
        for x in range(MAP_SIZE):
            var variation := ((x * 13 + y * 7) % 5)
            var grass: Color = [Color("#344b3d"), Color("#38513f"), Color("#3b5542"), Color("#30483a"), Color("#405743")][variation]
            _diamond(_iso(Vector2(x, y)), grass, Color("#24372f"))
    _draw_ground_details()
    _draw_ambient_atmosphere()
    _draw_stone_path()
    _draw_training_walls()
    _draw_training_hall()
    _draw_training_props()
    _draw_kingdom_claims()
    _draw_kingdom_buildings()
    _draw_enemy_siege()
    _draw_enemy_troops()
    _draw_forest_edges()
    _draw_food_patches()
    # Simple roaming monsters are deliberately separate from the training props.
    for i in range(slimes.size()):
        _draw_slime(_iso(slimes[i]), float(slime_growth[i]))
    for monster in wild_monsters:
        _draw_wild_monster(_iso(monster["position"]), str(monster["species"]), float(monster.get("growth", 1.0)), bool(monster.get("territory_leader", false)))
    for shadow in shadows:
        _draw_shadow(_iso(shadow["position"]))
    _draw_player(_iso(player_cell))
    _draw_title_marks()
    _draw_virtual_joystick()

func _draw_ground_details() -> void:
    # Deterministic tufts, pebbles and moss break up the flat ground without noisy randomness.
    for y in range(MAP_SIZE):
        for x in range(MAP_SIZE):
            var seed_value := x * 31 + y * 17
            var p := _iso(Vector2(x, y))
            if seed_value % 4 == 0:
                var sway := sin(world_time * 1.8 + float(seed_value)) * 1.2
                draw_line(p + Vector2(-7 + sway, 2), p + Vector2(-9 + sway, -3), Color("#78905b"), 1.2)
                draw_line(p + Vector2(-3 + sway, 3), p + Vector2(-1 + sway, -2), Color("#91a36a"), 1.2)
                draw_line(p + Vector2(2 + sway, 3), p + Vector2(5 + sway, -1), Color("#627e50"), 1.2)
            if seed_value % 9 == 0:
                draw_rect(Rect2(p + Vector2(13, 3), Vector2(3, 2)), Color("#657068"))
                draw_rect(Rect2(p + Vector2(16, 4), Vector2(2, 1)), Color("#a09b85"))
            if seed_value % 13 == 0:
                draw_rect(Rect2(p + Vector2(-18, 5), Vector2(5, 2)), Color("#263b31"))

func _draw_ambient_atmosphere() -> void:
    # Ruined kingdom traces, bioluminescent flora and drifting soul motes.
    # Positions are deterministic so the world remains visually stable between saves.
    var ruins := [Vector2(1, 5), Vector2(18, 9), Vector2(3, 18), Vector2(16, 17), Vector2(12, 2)]
    for i in range(ruins.size()):
        var p := _iso(ruins[i])
        _draw_ground_ellipse(p + Vector2(0, 3), Vector2(13, 5), Color("#111a20", 0.75))
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-8, 0), p + Vector2(-7, -17), p + Vector2(-3, -22),
            p + Vector2(5, -20), p + Vector2(7, -2), p + Vector2(2, 1)
        ]), Color("#555b5b"))
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-7, -17), p + Vector2(-3, -22),
            p + Vector2(5, -20), p + Vector2(7, -15)
        ]), Color("#92918a"))
        draw_line(p + Vector2(-4, -14), p + Vector2(3, -12), Color("#343e43"), 1.2)
        draw_line(p + Vector2(-2, -7), p + Vector2(4, -5), Color("#343e43"), 1.0)
        if i % 2 == 0:
            draw_circle(p + Vector2(0, -25), 2.2, Color("#9b6bd5", 0.72))
            draw_circle(p + Vector2(0, -25), 4.5, Color("#7542ad", 0.16))
    var mushrooms := [Vector2(3, 6), Vector2(15, 2), Vector2(18, 13), Vector2(4, 17), Vector2(12, 18), Vector2(1, 9)]
    for i in range(mushrooms.size()):
        var p := _iso(mushrooms[i])
        var glow := 0.65 + 0.25 * sin(world_time * 2.4 + float(i))
        draw_line(p, p + Vector2(0, -5), Color("#b8a58a"), 2.0)
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-5, -5), p + Vector2(-3, -9),
            p + Vector2(0, -11), p + Vector2(4, -9), p + Vector2(5, -5)
        ]), Color(0.48, 0.30, 0.72, glow))
        draw_circle(p + Vector2(0, -8), 1.5, Color("#e4c8ff", glow))
        draw_circle(p + Vector2(0, -8), 7.0, Color(0.48, 0.25, 0.78, 0.08))
    for i in range(9):
        var phase := world_time * (0.55 + float(i % 3) * 0.12) + float(i) * 2.17
        var cell := Vector2(1.0 + fposmod(float(i * 7), 18.0), 1.0 + fposmod(float(i * 11), 18.0))
        var p := _iso(cell) + Vector2(sin(phase) * 9.0, cos(phase * 0.8) * 5.0 - 9.0)
        var alpha := 0.35 + 0.45 * (0.5 + 0.5 * sin(phase * 1.7))
        draw_circle(p, 4.0, Color(0.45, 0.72, 0.95, alpha * 0.12))
        draw_circle(p, 1.5, Color(0.72, 0.88, 1.0, alpha))
    # Weathered stepping stones and tiny fern clusters add scale near the paths.
    for i in range(12):
        var cell := Vector2(float((i * 5 + 2) % MAP_SIZE), float((i * 7 + 3) % MAP_SIZE))
        var p := _iso(cell) + Vector2(float((i % 3) * 5 - 5), 7)
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-4, 0), p + Vector2(-2, -2),
            p + Vector2(3, -1), p + Vector2(5, 1), p + Vector2(0, 2)
        ]), Color("#59635b", 0.72))
        if i % 3 == 0:
            draw_line(p + Vector2(-2, 0), p + Vector2(-5, -5), Color("#7e9a61"), 1.2)
            draw_line(p + Vector2(0, 0), p + Vector2(1, -6), Color("#8da66a"), 1.2)
            draw_line(p + Vector2(2, 0), p + Vector2(6, -4), Color("#668653"), 1.2)

func _draw_stone_path() -> void:
    for i in range(5, 12):
        _diamond(_iso(Vector2(8, i)), Color("#77756c"), Color("#454943"))

func _draw_training_walls() -> void:
    # A single enclosed training yard, with one double gate on the south side.
    for x in range(5, 12):
        _draw_wall_segment(Vector2(x, 4), Vector2(0, -1))
        _draw_wall_segment(Vector2(x, 10), Vector2(0, 1), x not in [6, 7, 8, 9, 10])
    for y in range(5, 10):
        _draw_wall_segment(Vector2(5, y), Vector2(-1, 0))
        _draw_wall_segment(Vector2(11, y), Vector2(1, 0))

func _draw_wall_segment(cell: Vector2, facing: Vector2, visible := true) -> void:
    if not visible:
        return
    var p := _iso(cell)
    var top := p + Vector2(0, -15)
    var side := Vector2(facing.x * 11.0 - facing.y * 7.0, 8.0)
    var points := PackedVector2Array([top + Vector2(-16, 0), top + Vector2(16, 0), top + Vector2(16, 15), top + Vector2(-16, 15)])
    draw_colored_polygon(points, Color("#777b7b"))
    draw_colored_polygon(PackedVector2Array([points[1], points[2], points[2] + side, points[1] + side]), Color("#414b50"))
    draw_line(points[0], points[1], Color("#b8b5a8"), 2.0)
    # Individual masonry seams and chipped highlights make the wall read as stone.
    for seam in range(3):
        var sx := lerpf(points[0].x + 5.0, points[1].x - 5.0, float(seam + 1) / 4.0)
        draw_line(Vector2(sx, points[0].y + 4.0), Vector2(sx - 1.0, points[0].y + 12.0), Color("#596166"), 1.0)
    draw_line(points[3] + Vector2(3, 3), points[2] + Vector2(-3, 3), Color("#8d9290"), 1.0)

func _draw_training_hall() -> void:
    var p := _iso(Vector2(8, 5))
    # Roof, timber front, stone foundation: intentionally the only building in the starter yard.
    draw_colored_polygon(PackedVector2Array([p + Vector2(-48, -35), p + Vector2(0, -62), p + Vector2(48, -35), p + Vector2(0, -8)]), Color("#49333a"))
    draw_colored_polygon(PackedVector2Array([p + Vector2(-38, -34), p + Vector2(0, -55), p + Vector2(38, -34), p + Vector2(0, -15)]), Color("#75434a"))
    draw_colored_polygon(PackedVector2Array([p + Vector2(-34, -15), p + Vector2(0, 2), p + Vector2(34, -15), p + Vector2(0, -34)]), Color("#76583f"))
    draw_rect(Rect2(p + Vector2(-7, -27), Vector2(14, 25)), Color("#30252a"))
    draw_rect(Rect2(p + Vector2(-3, -23), Vector2(6, 21)), Color("#b28a52"))
    draw_line(p + Vector2(-40, -15), p + Vector2(0, 4), Color("#b58a55"), 2.0)
    draw_line(p + Vector2(0, 4), p + Vector2(40, -15), Color("#b58a55"), 2.0)
    # Timber framing, roof tiles, lit windows and a stone step.
    for beam in [-25.0, 25.0]:
        draw_line(p + Vector2(beam, -27), p + Vector2(beam * 0.72, -5), Color("#3a2927"), 3.0)
    for row in range(3):
        draw_line(p + Vector2(-31.0 + row * 4.0, -38.0 + row * 5.0), p + Vector2(31.0 - row * 4.0, -38.0 + row * 5.0), Color("#98606a"), 1.0)
    draw_rect(Rect2(p + Vector2(-27, -25), Vector2(8, 8)), Color("#d5a85c"))
    draw_rect(Rect2(p + Vector2(19, -25), Vector2(8, 8)), Color("#d5a85c"))
    draw_rect(Rect2(p + Vector2(-13, 1), Vector2(26, 5)), Color("#4a4540"))
    draw_rect(Rect2(p + Vector2(-2, -18), Vector2(4, 4)), Color("#d9b56b"))

func _draw_kingdom_claims() -> void:
    var regions: Array[Dictionary] = [
        {"name": "Hutan Barat", "center": Vector2(2, 13)},
        {"name": "Reruntuhan Utara", "center": Vector2(17, 5)},
        {"name": "Perkemahan Timur", "center": Vector2(17, 16)},
        {"name": "Lembah Orc", "center": Vector2(2, 17)}
    ]
    for region in regions:
        var region_name := str(region["name"])
        if not bool(kingdom_claims.get(region_name, false)):
            continue
        var center: Vector2 = region["center"]
        for y in range(-2, 3):
            for x in range(-2, 3):
                var cell := center + Vector2(x, y)
                if cell.x < 0 or cell.y < 0 or cell.x >= MAP_SIZE or cell.y >= MAP_SIZE:
                    continue
                var edge: bool = abs(x) == 2 or abs(y) == 2
                _diamond(_iso(cell), Color(0.22, 0.48, 0.72, 0.13 if not edge else 0.24), Color(0.45, 0.72, 0.96, 0.72 if edge else 0.18))
        _draw_kingdom_outpost(_iso(center + Vector2(0, 1)))

func _draw_kingdom_outpost(p: Vector2) -> void:
    _draw_ground_ellipse(p + Vector2(0, 4), Vector2(16, 5), Color("#17201d"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-9, -3), p + Vector2(0, -9),
        p + Vector2(9, -3), p + Vector2(0, 3)
    ]), Color("#77766c"))
    draw_rect(Rect2(p + Vector2(-5, -19), Vector2(3, 17)), Color("#60432e"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-2, -18), p + Vector2(10, -15),
        p + Vector2(-2, -10)
    ]), Color("#4d91c4"))
    draw_line(p + Vector2(-7, -3), p + Vector2(7, -3), Color("#b58a55"), 2.0)

func _draw_kingdom_buildings() -> void:
    # Kingdom structures are placed outside the Shadow training yard.
    _draw_kingdom_structure(Vector2(14, 3), "hall", int(kingdom_buildings.get("hall", 0)))
    _draw_kingdom_structure(Vector2(15, 9), "barracks", int(kingdom_buildings.get("barracks", 0)))
    _draw_kingdom_structure(Vector2(3, 14), "watchtower", int(kingdom_buildings.get("watchtower", 0)))
    _draw_kingdom_structure(Vector2(14, 15), "treasury", int(kingdom_buildings.get("treasury", 0)))

func _draw_kingdom_structure(cell: Vector2, building_id: String, level: int) -> void:
    if level <= 0:
        return
    var p := _iso(cell)
    var foundation := Color("#77766c")
    var wall := Color("#806b55")
    var roof := Color("#563d48")
    var roof_light := Color("#95616a")
    match building_id:
        "hall":
            wall = Color("#8a765c")
            roof = Color("#49333a")
            roof_light = Color("#a45d69")
        "barracks":
            wall = Color("#625b50")
            roof = Color("#394b59")
            roof_light = Color("#64849a")
        "watchtower":
            wall = Color("#777b7b")
            roof = Color("#4c5660")
            roof_light = Color("#a5b0b5")
        "treasury":
            wall = Color("#8c794d")
            roof = Color("#66502e")
            roof_light = Color("#c49a4d")
    var width := 24.0 + float(level) * 3.0
    var height := 18.0 + float(level) * 4.0
    _draw_ground_ellipse(p + Vector2(0, 5), Vector2(width + 7.0, 8.0), Color("#17201d"))
    _diamond(p + Vector2(0, 3), foundation, Color("#3d4543"))
    # Front and side walls create a compact isometric footprint.
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-width, -height * 0.45),
        p + Vector2(0, -height * 0.45 + 13),
        p + Vector2(0, 13),
        p + Vector2(-width, 0)
    ]), wall)
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(0, -height * 0.45 + 13),
        p + Vector2(width, -height * 0.45),
        p + Vector2(width, 0),
        p + Vector2(0, 13)
    ]), wall.darkened(0.28))
    if building_id == "watchtower":
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-width * 0.72, -height * 0.45),
            p + Vector2(-width * 0.72, -height - 15.0 - level * 3.0),
            p + Vector2(width * 0.72, -height - 15.0 - level * 3.0),
            p + Vector2(width * 0.72, -height * 0.45)
        ]), wall.lightened(0.12))
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-width, -height - 13.0 - level * 3.0),
            p + Vector2(0, -height - 29.0 - level * 3.0),
            p + Vector2(width, -height - 13.0 - level * 3.0),
            p + Vector2(0, -height * 0.45 - 3.0)
        ]), roof)
        draw_line(p + Vector2(0, -height - 29.0 - level * 3.0), p + Vector2(0, -height - 40.0 - level * 3.0), roof_light, 2.0)
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(0, -height - 40.0 - level * 3.0),
            p + Vector2(9, -height - 35.0 - level * 3.0),
            p + Vector2(0, -height - 30.0 - level * 3.0),
            p + Vector2(-9, -height - 35.0 - level * 3.0)
        ]), roof_light)
    else:
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-width - 3.0, -height * 0.45),
            p + Vector2(0, -height - 17.0 - level * 3.0),
            p + Vector2(width + 3.0, -height * 0.45),
            p + Vector2(0, 8)
        ]), roof)
        draw_colored_polygon(PackedVector2Array([
            p + Vector2(-width * 0.72, -height * 0.45 - 2.0),
            p + Vector2(0, -height - 9.0 - level * 3.0),
            p + Vector2(width * 0.72, -height * 0.45 - 2.0),
            p + Vector2(0, 2)
        ]), roof_light)
    # Entrance and warm windows make each completed structure readable at phone scale.
    draw_rect(Rect2(p + Vector2(-5, -12), Vector2(10, 15)), Color("#30252a"))
    draw_rect(Rect2(p + Vector2(-3, -9), Vector2(6, 11)), Color("#b28a52"))
    if building_id != "watchtower":
        draw_rect(Rect2(p + Vector2(-width * 0.62, -height * 0.42), Vector2(6, 6)), Color("#e2bd70"))
        draw_rect(Rect2(p + Vector2(width * 0.42, -height * 0.42), Vector2(6, 6)), Color("#e2bd70"))
    # Each upgrade adds a visible crest marker above the roof.
    for crest in range(level):
        draw_rect(Rect2(p + Vector2(-2.0 + crest * 5.0, -height - 8.0 - level * 3.0), Vector2(3, 5)), roof_light)

func _draw_training_props() -> void:
    # The yard belongs to summoned Shadows: targets are soul-bound effigies, not human dummies.
    _draw_shadow_effigy(_iso(Vector2(6, 7)), 0.0)
    _draw_shadow_effigy(_iso(Vector2(9, 7)), 1.7)
    _draw_shadow_effigy(_iso(Vector2(7, 9)), 3.1)
    _draw_soul_target(_iso(Vector2(10, 8)))
    _draw_weapon_rack(_iso(Vector2(10, 6)))
    _draw_training_torch(_iso(Vector2(5.8, 8.8)), 0.4)
    _draw_training_torch(_iso(Vector2(10.2, 8.8)), 2.1)

func _draw_weapon_rack(p: Vector2) -> void:
    # Timber A-frame rack with readable weapon silhouettes.
    _draw_ground_ellipse(p + Vector2(0, 3), Vector2(15, 4), Color("#17201d"))
    draw_line(p + Vector2(-12, -18), p + Vector2(-9, 5), Color("#493126"), 3.0)
    draw_line(p + Vector2(12, -18), p + Vector2(9, 5), Color("#493126"), 3.0)
    draw_line(p + Vector2(-12, -12), p + Vector2(12, -12), Color("#9b7044"), 3.0)
    draw_line(p + Vector2(-10, -3), p + Vector2(10, -3), Color("#6b4932"), 2.0)
    # Practice sword, spear and a small shield.
    draw_line(p + Vector2(-7, -27), p + Vector2(-7, -8), Color("#c2c5bd"), 2.0)
    draw_line(p + Vector2(-10, -19), p + Vector2(-4, -19), Color("#8c6842"), 2.0)
    draw_line(p + Vector2(1, -29), p + Vector2(1, -5), Color("#b9b9ad"), 2.0)
    draw_line(p + Vector2(-2, -23), p + Vector2(4, -23), Color("#795538"), 2.0)
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(6, -23), p + Vector2(13, -20),
        p + Vector2(12, -9), p + Vector2(7, -6),
        p + Vector2(3, -10), p + Vector2(3, -20)
    ]), Color("#76513a"))
    draw_line(p + Vector2(5, -19), p + Vector2(11, -19), Color("#c49b61"), 1.0)

func _draw_training_torch(p: Vector2, phase: float) -> void:
    var flicker := sin(world_time * 13.0 + phase) * 1.5
    # Violet soul-fire marks a training ground reserved for summoned Shadows.
    _draw_ground_ellipse(p + Vector2(0, 3), Vector2(10, 4), Color("#302044"))
    draw_line(p + Vector2(0, 2), p + Vector2(0, -13), Color("#493126"), 3.0)
    draw_rect(Rect2(p + Vector2(-4, -15), Vector2(8, 4)), Color("#765239"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(0, -16 - flicker), p + Vector2(-4, -20),
        p + Vector2(-2, -26 - flicker), p + Vector2(2, -24),
        p + Vector2(4, -19)
    ]), Color("#8752d6"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(0, -17 - flicker), p + Vector2(-2, -21),
        p + Vector2(0, -24 - flicker), p + Vector2(2, -20)
    ]), Color("#d9b8ff"))

func _draw_shadow_effigy(p: Vector2, phase: float) -> void:
    var pulse := sin(world_time * 2.2 + phase) * 1.5
    _draw_ground_ellipse(p + Vector2(0, 3), Vector2(13, 4), Color("#171020"))
    # Dark stone plinth with a suspended shadow-form instead of a human-shaped dummy.
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-11, -3), p + Vector2(0, -8),
        p + Vector2(11, -3), p + Vector2(0, 2)
    ]), Color("#51445e"))
    draw_rect(Rect2(p + Vector2(-8, -24 + pulse), Vector2(16, 19)), Color("#171321"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-8, -22 + pulse), p + Vector2(-4, -31 + pulse),
        p + Vector2(0, -35 + pulse), p + Vector2(5, -30 + pulse),
        p + Vector2(8, -22 + pulse), p + Vector2(4, -8 + pulse),
        p + Vector2(-5, -8 + pulse)
    ]), Color("#30213f"))
    draw_line(p + Vector2(-5, -19 + pulse), p + Vector2(5, -19 + pulse), Color("#8752d6"), 2.0)
    draw_rect(Rect2(p + Vector2(-4, -25 + pulse), Vector2(2, 2)), Color("#d9b8ff"))
    draw_rect(Rect2(p + Vector2(3, -25 + pulse), Vector2(2, 2)), Color("#d9b8ff"))
    draw_line(p + Vector2(-6, -9 + pulse), p + Vector2(-10, -2), Color("#69419c"), 2.0)
    draw_line(p + Vector2(6, -9 + pulse), p + Vector2(10, -2), Color("#69419c"), 2.0)

func _draw_soul_target(p: Vector2) -> void:
    # A floating rune-disc gives Shadows a magical ranged-combat target.
    var pulse := sin(world_time * 3.0) * 1.2
    _draw_ground_ellipse(p + Vector2(0, 3), Vector2(14, 4), Color("#171020"))
    draw_line(p + Vector2(0, -3), p + Vector2(0, 16), Color("#55436d"), 3.0)
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(0, -34 - pulse), p + Vector2(12, -22),
        p + Vector2(0, -10 + pulse), p + Vector2(-12, -22)
    ]), Color("#38244f"))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(0, -30 - pulse), p + Vector2(8, -22),
        p + Vector2(0, -14 + pulse), p + Vector2(-8, -22)
    ]), Color("#8955d1"))
    draw_rect(Rect2(p + Vector2(-2, -24 - pulse), Vector2(4, 4)), Color("#ead7ff"))
    draw_line(p + Vector2(-14, -22), p + Vector2(14, -22), Color("#68458f"), 1.0)

func _draw_forest_edges() -> void:
    var trees := [Vector2(2, 3), Vector2(3, 14), Vector2(16, 3), Vector2(17, 15), Vector2(2, 17), Vector2(15, 18), Vector2(18, 7), Vector2(7, 1), Vector2(12, 1), Vector2(19, 11), Vector2(0, 8), Vector2(0, 3), Vector2(4, 1), Vector2(18, 2), Vector2(19, 17), Vector2(1, 19), Vector2(9, 19), Vector2(13, 19), Vector2(19, 5), Vector2(4, 18), Vector2(1, 11)]
    for i in range(trees.size()):
        _draw_dark_fantasy_tree(_iso(trees[i]), i)

func _draw_dark_fantasy_tree(p: Vector2, seed_value: int) -> void:
    var sway := sin(world_time * 1.1 + float(seed_value)) * 1.2
    _draw_ground_ellipse(p + Vector2(0, 4), Vector2(17, 6), Color("#111a18", 0.82))
    draw_rect(Rect2(p + Vector2(-4, -12), Vector2(8, 17)), Color("#35251f"))
    draw_line(p + Vector2(-1, -9), p + Vector2(-2, -25), Color("#79533a"), 2.0)
    var crown := p + Vector2(sway, -35)
    draw_colored_polygon(PackedVector2Array([crown + Vector2(-18, 8), crown + Vector2(-15, -9), crown + Vector2(-7, -21), crown + Vector2(2, -26), crown + Vector2(15, -17), crown + Vector2(19, -3), crown + Vector2(12, 11), crown + Vector2(-7, 15)]), Color("#142b24"))
    draw_colored_polygon(PackedVector2Array([crown + Vector2(-13, 0), crown + Vector2(-9, -13), crown + Vector2(-1, -20), crown + Vector2(10, -15), crown + Vector2(14, -4), crown + Vector2(7, 8), crown + Vector2(-5, 10)]), Color("#234536"))
    draw_colored_polygon(PackedVector2Array([crown + Vector2(-8, -7), crown + Vector2(-4, -16), crown + Vector2(3, -19), crown + Vector2(9, -11), crown + Vector2(3, -5), crown + Vector2(-4, -4)]), Color("#315c43"))
    draw_line(crown + Vector2(-7, 3), crown + Vector2(3, -7), Color("#47704b"), 1.5)
    if seed_value % 3 == 0:
        draw_circle(crown + Vector2(7, 3), 2.0, Color("#bd8c55"))

func _draw_ground_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    # Godot CanvasItem has no draw_ellipse helper; approximate soft ground shadows with a polygon.
    var points := PackedVector2Array()
    for i in range(20):
        var angle := TAU * float(i) / 20.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)

func _draw_food_patches() -> void:
    for patch in FOOD_PATCHES:
        var p := _iso(patch)
        draw_rect(Rect2(p + Vector2(-8, -2), Vector2(16, 5)), Color("#27452f"))
        draw_rect(Rect2(p + Vector2(-5, -7), Vector2(4, 5)), Color("#6d984d"))
        draw_rect(Rect2(p + Vector2(1, -8), Vector2(5, 6)), Color("#7eaa58"))
        draw_rect(Rect2(p + Vector2(-2, -10), Vector2(3, 3)), Color("#b64c55"))
        draw_rect(Rect2(p + Vector2(5, -5), Vector2(3, 3)), Color("#b64c55"))

func _draw_slime(p: Vector2, growth: float = 1.0) -> void:
    # Layered pixel silhouette: darker underside, rounded body, wet highlights and readable face.
    var bob := sin(world_time * 4.0 + p.x * 0.07) * 2.0
    var body := p + Vector2(0, bob)
    var pulse := 1.0 + sin(world_time * 2.3 + p.y * 0.11) * 0.025
    var scale_factor := growth * pulse
    _draw_ground_ellipse(p + Vector2(0, 1), Vector2(13, 4) * growth, Color("#17251f"))
    var silhouette := PackedVector2Array([
        body + Vector2(-12, -5) * scale_factor,
        body + Vector2(-11, -12) * scale_factor,
        body + Vector2(-7, -17) * scale_factor,
        body + Vector2(-2, -19) * scale_factor,
        body + Vector2(5, -18) * scale_factor,
        body + Vector2(10, -13) * scale_factor,
        body + Vector2(12, -6) * scale_factor,
        body + Vector2(9, -2) * scale_factor,
        body + Vector2(-8, -2) * scale_factor
    ])
    draw_colored_polygon(silhouette, Color("#31563d"))
    draw_polyline(PackedVector2Array([silhouette[0], silhouette[1], silhouette[2], silhouette[3], silhouette[4], silhouette[5], silhouette[6]]), Color("#182f29"), 2.0)
    draw_colored_polygon(PackedVector2Array([
        body + Vector2(-9, -10) * scale_factor,
        body + Vector2(-6, -16) * scale_factor,
        body + Vector2(-1, -17) * scale_factor,
        body + Vector2(3, -15) * scale_factor,
        body + Vector2(0, -11) * scale_factor,
        body + Vector2(-5, -9) * scale_factor
    ]), Color("#659b60"))
    draw_colored_polygon(PackedVector2Array([
        body + Vector2(-6, -16) * scale_factor,
        body + Vector2(-2, -18) * scale_factor,
        body + Vector2(2, -17) * scale_factor,
        body + Vector2(-1, -15) * scale_factor
    ]), Color("#a5cb78"))
    draw_rect(Rect2(body + Vector2(-7, -12) * scale_factor, Vector2(3, 2) * scale_factor), Color("#c0dc91"))
    draw_rect(Rect2(body + Vector2(-5, -10) * scale_factor, Vector2(2, 3) * scale_factor), Color("#14251f"))
    draw_rect(Rect2(body + Vector2(3, -10) * scale_factor, Vector2(2, 3) * scale_factor), Color("#14251f"))
    draw_rect(Rect2(body + Vector2(-4, -10) * scale_factor, Vector2(1, 1) * scale_factor), Color("#e5edc0"))
    draw_rect(Rect2(body + Vector2(4, -10) * scale_factor, Vector2(1, 1) * scale_factor), Color("#e5edc0"))
    draw_line(body + Vector2(-1, -6) * scale_factor, body + Vector2(2, -6) * scale_factor, Color("#244331"), 1.0)
    draw_rect(Rect2(body + Vector2(7, -5) * scale_factor, Vector2(2, 2) * scale_factor), Color("#8fbd69"))

func _process_slime_reproduction(delta: float) -> void:
    slime_reproduction_timer = maxf(0.0, slime_reproduction_timer - delta)
    if slime_reproduction_timer > 0.0:
        return
    for i in range(slimes.size()):
        if slime_growth[i] < 1.2 or slime_hunger[i] >= 30.0:
            continue
        for j in range(i + 1, slimes.size()):
            if slime_growth[j] < 1.2 or slime_hunger[j] >= 30.0:
                continue
            if slimes[i].distance_to(slimes[j]) <= 2.5:
                var nest: Vector2 = (slimes[i] as Vector2 + slimes[j] as Vector2) * 0.5
                nest += Vector2(randf_range(-0.35, 0.35), randf_range(-0.35, 0.35))
                slimes.append(nest)
                slime_wander.append(0.0)
                slime_hp.append(12)
                slime_hunger.append(20.0)
                slime_growth.append(0.65)
                slime_attack_timer.append(0.0)
                slime_reproduction_timer = 45.0
                _set_status("Dua Forest Slime berkembang biak. Populasi: %d" % slimes.size())
                return

func _nearest_food_patch(from: Vector2) -> Vector2:
    var nearest := FOOD_PATCHES[0]
    var best_distance := from.distance_to(nearest)
    for patch in FOOD_PATCHES:
        var distance := from.distance_to(patch)
        if distance < best_distance:
            best_distance = distance
            nearest = patch
    return nearest

func _draw_player(p: Vector2) -> void:
    var robe := Color("#211b32") if hit_flash <= 0.0 else Color("#8d3e55")
    var trim := Color("#9c70d4") if hit_flash <= 0.0 else Color("#f3a5a5")
    var bob := absf(sin(movement_phase)) * 2.6 if movement_phase > 0.0 else sin(world_time * 2.0) * 0.8
    var body := p + Vector2(0, -bob)
    var step := sin(movement_phase) * 2.0 if movement_phase > 0.0 else 0.0
    _draw_ground_ellipse(p + Vector2(0, 3), Vector2(14, 5), Color("#0b1018", 0.78))
    # Flowing split cloak and boots create a readable silhouette at mobile scale.
    draw_colored_polygon(PackedVector2Array([body + Vector2(-8, -18), body + Vector2(-13, -5), body + Vector2(-8, 1 + step), body + Vector2(0, -5), body + Vector2(8, 1 - step), body + Vector2(13, -5), body + Vector2(7, -19)]), Color("#171326"))
    draw_colored_polygon(PackedVector2Array([body + Vector2(-7, -17), body + Vector2(-4, -22), body + Vector2(5, -22), body + Vector2(9, -14), body + Vector2(6, -5), body + Vector2(-6, -5)]), robe)
    draw_line(body + Vector2(-7, -14), body + Vector2(-10, -4), trim.darkened(0.25), 2.0)
    draw_line(body + Vector2(7, -14), body + Vector2(10, -4), trim.darkened(0.25), 2.0)
    draw_colored_polygon(PackedVector2Array([body + Vector2(-6, -24), body + Vector2(-5, -32), body + Vector2(0, -36), body + Vector2(6, -32), body + Vector2(7, -24), body + Vector2(4, -19), body + Vector2(-4, -19)]), Color("#211b2e"))
    draw_colored_polygon(PackedVector2Array([body + Vector2(-4, -25), body + Vector2(-3, -31), body + Vector2(0, -33), body + Vector2(4, -30), body + Vector2(4, -25)]), Color("#b98f78"))
    draw_colored_polygon(PackedVector2Array([body + Vector2(-7, -25), body + Vector2(-5, -34), body + Vector2(0, -39), body + Vector2(7, -33), body + Vector2(9, -24), body + Vector2(4, -27), body + Vector2(0, -30), body + Vector2(-4, -27)]), Color("#302542"))
    draw_line(body + Vector2(-5, -23), body + Vector2(5, -23), Color("#c7a15b"), 2.0)
    draw_rect(Rect2(body + Vector2(-3, -20), Vector2(6, 3)), Color("#c69b55"))
    draw_rect(Rect2(body + Vector2(-5, -4 + step), Vector2(4, 7)), Color("#171a27"))
    draw_rect(Rect2(body + Vector2(2, -4 - step), Vector2(4, 7)), Color("#171a27"))
    # Arcane staff and animated violet soul crystal.
    draw_line(body + Vector2(10, -7), body + Vector2(15, -35), Color("#543b2d"), 3.0)
    draw_line(body + Vector2(10, -7), body + Vector2(15, -35), Color("#a17a52"), 1.0)
    var rune_glow := 0.65 + sin(world_time * 4.0) * 0.2
    draw_circle(body + Vector2(15, -39), 5.0, Color(0.45, 0.18, 0.82, rune_glow * 0.35))
    draw_colored_polygon(PackedVector2Array([body + Vector2(15, -45), body + Vector2(19, -39), body + Vector2(15, -33), body + Vector2(11, -39)]), Color("#c7a1ff"))
    draw_circle(body + Vector2(15, -39), 1.5, Color("#f2e6ff"))
    if attack_effect_timer > 0.0:
        var slash_alpha := clampf(attack_effect_timer / 0.24, 0.0, 1.0)
        draw_arc(body + Vector2(0, -13), 25.0, -1.15, 1.15, 20, Color(0.76, 0.60, 1.0, slash_alpha), 3.0, true)
        draw_arc(body + Vector2(0, -13), 31.0, -0.92, 0.92, 20, Color(0.93, 0.79, 1.0, slash_alpha * 0.55), 1.5, true)

func _draw_title_marks() -> void:
    var gate := _iso(Vector2(8, 10))
    draw_rect(Rect2(gate + Vector2(-18, -24), Vector2(36, 7)), Color("#60432e"))
    draw_rect(Rect2(gate + Vector2(-14, -22), Vector2(28, 3)), Color("#a77a45"))
    draw_string(ThemeDB.fallback_font, _iso(Vector2(8, 3)) + Vector2(-46, -35), "SHADOW TRAINING GROUNDS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#e6d6a8"))

func _apply_ui_theme_recursive(node: Node, theme: Theme) -> void:
    if node is Control:
        (node as Control).theme = theme
    for child in node.get_children():
        _apply_ui_theme_recursive(child, theme)

func _build_dark_fantasy_theme() -> Theme:
    var theme := Theme.new()
    var panel := StyleBoxFlat.new()
    panel.bg_color = Color(0.035, 0.045, 0.075, 0.96)
    panel.border_color = Color("#9a7444")
    panel.set_border_width_all(2)
    panel.set_corner_radius_all(9)
    panel.content_margin_left = 10
    panel.content_margin_right = 10
    panel.content_margin_top = 8
    panel.content_margin_bottom = 8
    panel.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
    panel.shadow_size = 6
    theme.set_stylebox("panel", "PanelContainer", panel)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.075, 0.085, 0.13, 0.96)
    normal.border_color = Color("#66513b")
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(7)
    normal.content_margin_left = 7
    normal.content_margin_right = 7
    normal.content_margin_top = 5
    normal.content_margin_bottom = 5
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color("#302744")
    hover.border_color = Color("#c39a5b")
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color("#49345f")
    pressed.border_color = Color("#d2b477")
    theme.set_stylebox("normal", "Button", normal)
    theme.set_stylebox("hover", "Button", hover)
    theme.set_stylebox("pressed", "Button", pressed)
    theme.set_stylebox("focus", "Button", hover)
    theme.set_color("font_color", "Button", Color("#e8d7b5"))
    theme.set_color("font_hover_color", "Button", Color("#fff0c8"))
    theme.set_color("font_pressed_color", "Button", Color("#ffffff"))
    theme.set_font_size("font_size", "Button", 12)
    theme.set_color("font_color", "Label", Color("#e5e1e8"))
    theme.set_font_size("font_size", "Label", 12)
    return theme

func _build_mobile_ui() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)
    var panel := PanelContainer.new()
    hud_panel = panel
    panel.position = Vector2(12, 12)
    panel.size = Vector2(245, 70)
    ui_layer.add_child(panel)
    var stack := VBoxContainer.new()
    panel.add_child(stack)
    var title := Label.new()
    title.text = "SHADOW LORD: ETERNAL KINGDOM"
    title.add_theme_font_size_override("font_size", 12)
    stack.add_child(title)
    xp_label = Label.new()
    xp_label.text = "Lv. 1   XP 0"
    xp_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stack.add_child(xp_label)
    status_label = Label.new()
    status_label.text = status_text
    status_label.position = Vector2(300, 16)
    status_label.add_theme_font_size_override("font_size", 14)
    ui_layer.add_child(status_label)
    var view := get_viewport_rect().size
    inventory_button = Button.new()
    inventory_button.text = "BAG"
    inventory_button.position = Vector2(view.x - 94, 12)
    inventory_button.size = Vector2(82, 36)
    ui_layer.add_child(inventory_button)
    inventory_button.pressed.connect(_toggle_inventory)
    army_button = Button.new()
    army_button.text = "ARMY"
    army_button.position = Vector2(view.x - 190, 12)
    army_button.size = Vector2(82, 36)
    ui_layer.add_child(army_button)
    army_button.pressed.connect(_toggle_army_panel)
    territory_button = Button.new()
    territory_button.text = "WILAYAH"
    territory_button.position = Vector2(view.x - 286, 12)
    territory_button.size = Vector2(88, 36)
    ui_layer.add_child(territory_button)
    territory_button.pressed.connect(_toggle_territory_panel)
    kingdom_button = Button.new()
    kingdom_button.text = "KERAJAAN"
    kingdom_button.position = Vector2(view.x - 386, 12)
    kingdom_button.size = Vector2(94, 36)
    ui_layer.add_child(kingdom_button)
    kingdom_button.pressed.connect(_toggle_kingdom_panel)
    for top_button in [inventory_button, army_button, territory_button, kingdom_button]:
        top_button.add_to_group("responsive_top_buttons")
    territory_panel = PanelContainer.new()
    territory_panel.position = Vector2(view.x - 300, 56)
    territory_panel.custom_minimum_size = Vector2(286, 224)
    territory_panel.size = Vector2(286, 224)
    territory_panel.visible = false
    ui_layer.add_child(territory_panel)
    var territory_scroll := ScrollContainer.new()
    territory_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    territory_panel.add_child(territory_scroll)
    territory_label = Label.new()
    territory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    territory_scroll.add_child(territory_label)
    kingdom_panel = PanelContainer.new()
    kingdom_panel.position = Vector2(view.x - 356, 56)
    kingdom_panel.custom_minimum_size = Vector2(340, 300)
    kingdom_panel.size = Vector2(340, 300)
    kingdom_panel.visible = false
    ui_layer.add_child(kingdom_panel)
    var kingdom_scroll := ScrollContainer.new()
    kingdom_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    kingdom_panel.add_child(kingdom_scroll)
    var kingdom_stack := VBoxContainer.new()
    kingdom_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    kingdom_scroll.add_child(kingdom_stack)
    kingdom_label = Label.new()
    kingdom_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    kingdom_stack.add_child(kingdom_label)
    var hall_build_button := Button.new()
    hall_build_button.text = "BANGUN BALAI KERAJAAN"
    hall_build_button.pressed.connect(_construct_kingdom_building.bind("hall"))
    kingdom_stack.add_child(hall_build_button)
    var barracks_build_button := Button.new()
    barracks_build_button.text = "BANGUN BARAK SHADOW"
    barracks_build_button.pressed.connect(_construct_kingdom_building.bind("barracks"))
    kingdom_stack.add_child(barracks_build_button)
    var tower_build_button := Button.new()
    tower_build_button.text = "BANGUN MENARA PENJAGA"
    tower_build_button.pressed.connect(_construct_kingdom_building.bind("watchtower"))
    kingdom_stack.add_child(tower_build_button)
    var treasury_build_button := Button.new()
    treasury_build_button.text = "BANGUN PERBENDAHARAAN"
    treasury_build_button.pressed.connect(_construct_kingdom_building.bind("treasury"))
    kingdom_stack.add_child(treasury_build_button)
    var west_claim_button := Button.new()
    west_claim_button.text = "KLAIM HUTAN BARAT"
    west_claim_button.pressed.connect(_claim_kingdom_region.bind("Hutan Barat"))
    kingdom_stack.add_child(west_claim_button)
    var north_claim_button := Button.new()
    north_claim_button.text = "KLAIM RERUNTUHAN UTARA"
    north_claim_button.pressed.connect(_claim_kingdom_region.bind("Reruntuhan Utara"))
    kingdom_stack.add_child(north_claim_button)
    var east_claim_button := Button.new()
    east_claim_button.text = "KLAIM PERKEMAHAN TIMUR"
    east_claim_button.pressed.connect(_claim_kingdom_region.bind("Perkemahan Timur"))
    kingdom_stack.add_child(east_claim_button)
    var south_claim_button := Button.new()
    south_claim_button.text = "KLAIM LEMBAH ORC"
    south_claim_button.pressed.connect(_claim_kingdom_region.bind("Lembah Orc"))
    kingdom_stack.add_child(south_claim_button)
    var counter_regions := ["Hutan Barat", "Reruntuhan Utara", "Perkemahan Timur", "Lembah Orc"]
    for counter_region in counter_regions:
        var counter_button := Button.new()
        counter_button.text = "SERANG BALIK " + counter_region.to_upper()
        counter_button.pressed.connect(_launch_counterattack.bind(counter_region))
        kingdom_stack.add_child(counter_button)
    army_panel = PanelContainer.new()
    army_panel.position = Vector2(view.x - 238, 56)
    army_panel.custom_minimum_size = Vector2(226, 230)
    army_panel.size = Vector2(226, 230)
    army_panel.visible = false
    ui_layer.add_child(army_panel)
    var army_scroll := ScrollContainer.new()
    army_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    army_panel.add_child(army_scroll)
    army_stack = VBoxContainer.new()
    army_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    army_scroll.add_child(army_stack)
    army_label = Label.new()
    army_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    army_stack.add_child(army_label)
    inventory_panel = PanelContainer.new()
    inventory_panel.position = Vector2(view.x - 238, 56)
    inventory_panel.custom_minimum_size = Vector2(226, 190)
    inventory_panel.size = Vector2(226, 190)
    inventory_panel.visible = false
    ui_layer.add_child(inventory_panel)
    var inventory_stack := VBoxContainer.new()
    inventory_panel.add_child(inventory_stack)
    var inventory_title := Label.new()
    inventory_title.text = "INVENTARIS"
    inventory_title.add_theme_font_size_override("font_size", 16)
    inventory_stack.add_child(inventory_title)
    inventory_label = Label.new()
    inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    inventory_stack.add_child(inventory_label)
    craft_button = Button.new()
    craft_button.text = "CRAFT SHADOW FANG"
    craft_button.pressed.connect(_craft_shadow_fang)
    inventory_stack.add_child(craft_button)
    var armor_button := Button.new()
    armor_button.text = "CRAFT SHADOW ARMOR"
    armor_button.pressed.connect(_craft_shadow_armor)
    inventory_stack.add_child(armor_button)
    _refresh_inventory()
    var bottom := view.y - 150.0
    joystick_center = Vector2(92.0, view.y - 112.0)
    _add_action_button("ATTACK", Vector2(view.x - 190, bottom - 38), Vector2(88, 42), _attack)
    _add_action_button("SOUL", Vector2(view.x - 96, bottom - 38), Vector2(82, 42), _archery)
    _add_action_button("FOLLOW", Vector2(view.x - 190, bottom + 10), Vector2(88, 34), _follow)
    _add_action_button("GUARD", Vector2(view.x - 96, bottom + 10), Vector2(82, 34), _guard)
    _add_action_button("HUNT", Vector2(view.x - 96, bottom + 50), Vector2(82, 34), _hunt)
    _add_action_button("AWAKEN", Vector2(view.x - 190, bottom + 50), Vector2(88, 34), _awaken)
    _add_action_button("TRAIN", Vector2(view.x - 190, bottom + 90), Vector2(88, 34), _train)
    _apply_ui_theme_recursive(ui_layer, _build_dark_fantasy_theme())
    get_viewport().size_changed.connect(_apply_responsive_ui_layout)
    _apply_responsive_ui_layout()

func _toggle_army_panel() -> void:
    army_panel.visible = not army_panel.visible
    army_button.text = "CLOSE" if army_panel.visible else "ARMY"
    if army_panel.visible:
        inventory_panel.visible = false
        inventory_button.text = "BAG"
        territory_panel.visible = false
        territory_button.text = "WILAYAH"
        kingdom_panel.visible = false
        kingdom_button.text = "KERAJAAN"
        _refresh_army_panel()

func _refresh_army_panel() -> void:
    if army_label == null:
        return
    var lines: Array[String] = ["PASUKAN SHADOW: %d" % shadows.size(), "Perintah: %s" % shadow_formation.to_upper()]
    if shadows.is_empty():
        lines.append("Belum ada Shadow. Kalahkan monster lalu bangkitkan dengan SOUL.")
    else:
        for i in range(shadows.size()):
            var shadow: Dictionary = shadows[i]
            lines.append("")
            var display_name := str(shadow.get("evolution_name", shadow.get("species", "Shadow")))
            lines.append("%d. %s" % [i + 1, display_name])
            lines.append("Evolusi: %d/2" % int(shadow.get("evolution_stage", 0)))
            if int(shadow.get("evolution_stage", 0)) < 2:
                var next_level := 10 if int(shadow.get("evolution_stage", 0)) == 0 else 20
                var next_kills := 10 if int(shadow.get("evolution_stage", 0)) == 0 else 50
                lines.append("Syarat berikutnya: Lv.%d, %d kill" % [next_level, next_kills])
            lines.append("Lv.%d | XP %d" % [int(shadow.get("level", 1)), int(shadow.get("xp", 0))])
            lines.append("HP %d/%d | ATK %d" % [int(shadow.get("hp", 0)), int(shadow.get("max_hp", 0)), int(shadow.get("attack", 0)) + PlayerProgression.shadow_attack_bonus])
            lines.append("Skill: %s (+%d damage / 6s)" % [str(shadow.get("skill_name", "Shadow Skill")), int(shadow.get("skill_damage", 4))])
            lines.append("Kill: %d" % int(shadow.get("farm_kills", 0)))
            lines.append("Armor: %s" % ("Aktif" if PlayerProgression.crafted_shadow_armor else "Belum ada"))
            lines.append("Tugas: %s" % _shadow_garrison_name(str(shadow.get("garrison_region", ""))))
    army_label.text = "\n".join(lines)
    if army_stack:
        for child in army_stack.get_children():
            if child != army_label:
                child.queue_free()
        for shadow_index in range(shadows.size()):
            var assignment_button := Button.new()
            var assigned_region := str(shadows[shadow_index].get("garrison_region", ""))
            assignment_button.text = "TUGAS #%d: %s (UBAH)" % [shadow_index + 1, _shadow_garrison_name(assigned_region)]
            assignment_button.pressed.connect(_cycle_shadow_garrison.bind(shadow_index))
            army_stack.add_child(assignment_button)

func _shadow_garrison_name(region_name: String) -> String:
    return "Lapangan / Farming" if region_name == "" else "Garnisun: " + region_name

func _cycle_shadow_garrison(index: int) -> void:
    if index < 0 or index >= shadows.size():
        return
    var regions: Array[String] = ["", "Hutan Barat", "Reruntuhan Utara", "Perkemahan Timur", "Lembah Orc"]
    var current := str(shadows[index].get("garrison_region", ""))
    var next_index := (regions.find(current) + 1) % regions.size()
    shadows[index]["garrison_region"] = regions[next_index]
    _save_shadows()
    _refresh_army_panel()
    _set_status("Shadow #%d ditugaskan ke %s." % [index + 1, _shadow_garrison_name(regions[next_index])])

func _toggle_territory_panel() -> void:
    territory_panel.visible = not territory_panel.visible
    territory_button.text = "TUTUP" if territory_panel.visible else "WILAYAH"
    if territory_panel.visible:
        army_panel.visible = false
        army_button.text = "ARMY"
        inventory_panel.visible = false
        inventory_button.text = "BAG"
        kingdom_panel.visible = false
        kingdom_button.text = "KERAJAAN"
        _refresh_territory_panel()

func _refresh_territory_panel() -> void:
    if territory_label == null:
        return
    var habitats: Array[Dictionary] = [
        {"name": "Hutan Barat", "home": Vector2(2.0, 13.0)},
        {"name": "Reruntuhan Utara", "home": Vector2(17.0, 5.0)},
        {"name": "Perkemahan Timur", "home": Vector2(17.0, 16.0)},
        {"name": "Lembah Orc", "home": Vector2(2.0, 17.0)}
    ]
    var lines: Array[String] = ["PETA DOMINASI HABITAT", "Pembaruan kontrol setiap 8 detik."]
    for habitat in habitats:
        var habitat_name := str(habitat["name"])
        var center: Vector2 = habitat["home"]
        var populations: Dictionary = {}
        var alpha_name := "Belum ada"
        var alpha_level := 0
        for resident in wild_monsters:
            var resident_home: Vector2 = resident.get("home", resident["position"])
            if resident_home.distance_to(center) > 1.0 or resident["position"].distance_to(center) > 4.5:
                continue
            var species := str(resident["species"])
            populations[species] = int(populations.get(species, 0)) + 1
            if bool(resident.get("territory_leader", false)):
                alpha_name = species
                alpha_level = int(resident.get("generation", 0))
        var controller := str(territory_control.get(habitat_name, ""))
        var control_text := controller if controller != "" else "Netral"
        lines.append("\n%s — %s" % [habitat_name, control_text])
        if territory_claim_progress.has(habitat_name):
            var claim_status: Dictionary = territory_claim_progress[habitat_name]
            lines.append("  Perang wilayah: %s %d/3 kemenangan" % [str(claim_status.get("species", "Rival")), int(claim_status.get("wins", 0))])
        else:
            lines.append("  Status: %s" % ("Dikuasai" if controller != "" else "Netral"))
        if populations.is_empty():
            lines.append("  Populasi: kosong")
        else:
            var species_names: Array = populations.keys()
            species_names.sort()
            var population_total := 0
            for species_name in species_names:
                population_total += int(populations[species_name])
                lines.append("  %s: %d" % [str(species_name), int(populations[species_name])])
            lines.append("  Total penghuni: %d" % population_total)
        if controller != "":
            lines.append("  Alpha: %s (Gen %d)" % [alpha_name, alpha_level])
            for resident in wild_monsters:
                if bool(resident.get("territory_leader", false)) and str(resident.get("species", "")) == controller and str(resident.get("habitat", "")) == habitat_name:
                    lines.append("  Sifat Alpha: %s" % str(resident.get("alpha_trait", _wild_alpha_trait_for_species(controller))))
                    break
        var bloodlines: Dictionary = {}
        for resident in wild_monsters:
            var resident_home: Vector2 = resident.get("home", resident["position"])
            if resident_home.distance_to(center) <= 1.0 and resident["position"].distance_to(center) <= 4.5:
                var trait_name := str(resident.get("bloodline_trait", ""))
                if trait_name != "":
                    bloodlines[trait_name] = int(bloodlines.get(trait_name, 0)) + 1
        if not bloodlines.is_empty():
            for trait_name in bloodlines:
                lines.append("  Keturunan %s: %d" % [trait_name, int(bloodlines[trait_name])])
    lines.append("\nWILAYAH KERAJAAN ELARION")
    for region_name in kingdom_claims.keys():
        if bool(kingdom_claims[region_name]):
            lines.append("  Panji Elarion: %s" % str(region_name))
    territory_label.text = "\n".join(lines)


func _toggle_kingdom_panel() -> void:
    kingdom_panel.visible = not kingdom_panel.visible
    kingdom_button.text = "TUTUP" if kingdom_panel.visible else "KERAJAAN"
    if kingdom_panel.visible:
        inventory_panel.visible = false
        inventory_button.text = "BAG"
        army_panel.visible = false
        army_button.text = "ARMY"
        territory_panel.visible = false
        territory_button.text = "WILAYAH"
        _refresh_kingdom_panel()

func _refresh_kingdom_panel() -> void:
    if kingdom_label == null:
        return
    var lines: Array[String] = ["KERAJAAN ELARION", "Gold: %d | Pendapatan perbendaharaan: +%d Gold / 30 detik" % [PlayerProgression.gold, int(kingdom_buildings.get("treasury", 0))]]
    lines.append("Balai Kerajaan Lv.%d — +10 HP maksimum pemain/level" % int(kingdom_buildings.get("hall", 0)))
    lines.append("Barak Shadow Lv.%d — +2 serangan Shadow/level" % int(kingdom_buildings.get("barracks", 0)))
    lines.append("Menara Penjaga Lv.%d — +5 HP maksimum Shadow/level" % int(kingdom_buildings.get("watchtower", 0)))
    lines.append("Perbendaharaan Lv.%d — menghasilkan Gold otomatis" % int(kingdom_buildings.get("treasury", 0)))
    lines.append("Biaya pembangunan:")
    lines.append("Balai: 40 Gold + 3 Bone Shard")
    lines.append("Barak: 60 Gold + 3 Raider Token")
    lines.append("Menara: 50 Gold + 2 Orc Fang")
    lines.append("Perbendaharaan: 30 Gold + 3 Wolf Pelt")
    lines.append("Setiap bangunan dapat ditingkatkan hingga Lv.3.")
    lines.append("")
    lines.append("PERLUASAN KERAJAAN")
    lines.append("Butuh Balai Kerajaan Lv.1, 100 Gold, dan 5 material wilayah.")
    for region_name in ["Hutan Barat", "Reruntuhan Utara", "Perkemahan Timur", "Lembah Orc"]:
        var owned := bool(kingdom_claims.get(region_name, false))
        var integrity := int(kingdom_region_integrity.get(region_name, 3))
        var enemy_owned := bool(enemy_controlled_regions.get(region_name, false))
        var region_status := "Wilayah Elarion | Pertahanan %d/3" % integrity if owned else "Dikuasai musuh — serang balik!" if enemy_owned else "Belum diklaim"
        lines.append("%s: %s" % [region_name, region_status])
    lines.append("")
    lines.append("PERTAHANAN PERBATASAN")
    lines.append("Serangan musuh diperkirakan setiap 55–105 detik.")
    lines.append("Serangan dipukul mundur: %d" % enemy_kingdom_raids_repulsed)
    lines.append("LAPORAN PENGEPUNGAN TERAKHIR")
    lines.append(last_siege_report)
    if not enemy_kingdom_siege.is_empty():
        var operation_type := str(enemy_kingdom_siege.get("type", "siege"))
        var operation_label := "SERANG BALIK" if operation_type == "counterattack" else "DISERANG"
        lines.append("%s: %s | tersisa %d detik" % [operation_label, str(enemy_kingdom_siege.get("region", "?")), ceili(float(enemy_kingdom_siege.get("timer", 0.0)))])
        lines.append("Shadow di sekitar wilayah akan ikut bertempur." if operation_type == "counterattack" else "Kirim Shadow atau datang ke pos sebelum waktu habis!")
    else:
        lines.append("Bayangi pos dengan Shadow untuk memperkuat pertahanan.")
    kingdom_label.text = "\n".join(lines)

func _launch_counterattack(region_name: String) -> void:
    if not bool(enemy_controlled_regions.get(region_name, false)):
        _set_status("Wilayah ini belum direbut musuh.")        return
    if not enemy_kingdom_siege.is_empty():
        _set_status("Selesaikan operasi militer yang sedang berlangsung terlebih dahulu.")
        return
    if shadows.is_empty():
        _set_status("Butuh minimal 1 Shadow untuk memulai serangan balik.")
        return
    if int(kingdom_buildings.get("hall", 0)) < 1:
        _set_status("Butuh Balai Kerajaan Lv.1 untuk memimpin serangan balik.")
        return
    enemy_kingdom_siege = {"type": "counterattack", "region": region_name, "timer": 18.0, "wave": 1, "total_waves": 1}
    var region_centers: Dictionary = {
        "Hutan Barat": Vector2(2.0, 13.0),
        "Reruntuhan Utara": Vector2(17.0, 5.0),
        "Perkemahan Timur": Vector2(17.0, 16.0),
        "Lembah Orc": Vector2(2.0, 17.0)
    }
    var center: Vector2 = region_centers.get(region_name, Vector2(10.0, 10.0))
    enemy_kingdom_troops.clear()
    for defender_index in range(3):
        var defender_role := "penjaga" if defender_index == 0 else "pemanah" if defender_index == 1 else "penyerbu"
        var defender_offset := Vector2(-0.8, 0.0) if defender_index == 0 else Vector2(0.8, -0.8) if defender_index == 1 else Vector2(0.0, 0.9)
        var defender_hp := 34 if defender_role == "penjaga" else 22 if defender_role == "pemanah" else 26
        enemy_kingdom_troops.append({
            "position": center + defender_offset,
            "role": defender_role,
            "formation_offset": defender_offset,
            "hp": defender_hp,
            "max_hp": defender_hp,
            "attack": 5 if defender_role == "penjaga" else 4,
            "speed": 0.48 if defender_role == "pemanah" else 0.58,
            "cooldown": 0.8
        })
    last_siege_report = "SERANGAN BALIK DIMULAI — pasukan Shadow bergerak menuju %s dan menghadapi tiga penjaga musuh." % region_name
    _save_kingdom()
    _refresh_kingdom_panel()
    _set_status("Serangan balik dimulai! Shadow menuju %s. Siapkan pasukan selama 18 detik." % region_name)
    queue_redraw()

func _construct_kingdom_building(building_id: String) -> void:
    var levels := int(kingdom_buildings.get(building_id, 0))
    if levels >= 3:
        _set_status("Bangunan ini sudah mencapai level maksimum.")
        return
    var costs: Dictionary = {
        "hall": {"gold": 40, "item": "bone_shard", "amount": 3},
        "barracks": {"gold": 60, "item": "raider_token", "amount": 3},
        "watchtower": {"gold": 50, "item": "orc_fang", "amount": 2},
        "treasury": {"gold": 30, "item": "wolf_pelt", "amount": 3}
    }
    if not costs.has(building_id):
        return
    var cost: Dictionary = costs[building_id]
    var item_id := str(cost["item"])
    var item_amount := int(cost["amount"])
    if PlayerProgression.gold < int(cost["gold"]) or int(PlayerProgression.inventory.get(item_id, 0)) < item_amount:
        _set_status("Material atau Gold belum cukup untuk pembangunan.")
        return
    PlayerProgression.gold -= int(cost["gold"])
    PlayerProgression.inventory[item_id] = int(PlayerProgression.inventory.get(item_id, 0)) - item_amount
    kingdom_buildings[building_id] = levels + 1
    match building_id:
        "hall":
            PlayerProgression.max_hp += 10
            PlayerProgression.hp = mini(PlayerProgression.max_hp, PlayerProgression.hp + 10)
        "barracks":
            PlayerProgression.shadow_attack_bonus += 2
        "watchtower":
            PlayerProgression.shadow_armor_bonus += 5
            for i in range(shadows.size()):
                var shadow: Dictionary = shadows[i]
                shadow["max_hp"] = int(shadow.get("max_hp", 20)) + 5
                shadow["hp"] = int(shadow.get("hp", 20)) + 5
                shadows[i] = shadow
            _save_shadows()
        "treasury":
            kingdom_income_timer = 0.0
    PlayerProgression.save_data()
    PlayerProgression.stats_changed.emit()
    _save_kingdom()
    _refresh_kingdom_panel()
    _refresh_inventory()
    queue_redraw()
    _set_status("Pembangunan %s berhasil! Level %d." % [building_id.capitalize(), levels + 1])
    AudioManager.play_success()

func _claim_kingdom_region(region_name: String) -> void:
    if not kingdom_claims.has(region_name):
        return
    if bool(kingdom_claims[region_name]):
        _set_status("Wilayah %s sudah menjadi milik kerajaan." % region_name)
        return
    if int(kingdom_buildings.get("hall", 0)) < 1:
        _set_status("Bangun Balai Kerajaan minimal Lv.1 sebelum memperluas wilayah.")
        return
    var region_costs: Dictionary = {
        "Hutan Barat": {"item": "wolf_pelt", "amount": 5},
        "Reruntuhan Utara": {"item": "bone_shard", "amount": 5},
        "Perkemahan Timur": {"item": "raider_token", "amount": 5},
        "Lembah Orc": {"item": "orc_fang", "amount": 5}
    }
    var cost: Dictionary = region_costs[region_name]
    var item_id := str(cost["item"])
    var amount := int(cost["amount"])
    if PlayerProgression.gold < 100 or int(PlayerProgression.inventory.get(item_id, 0)) < amount:
        _set_status("Klaim wilayah butuh 100 Gold dan 5 %s." % item_id.replace("_", " ").capitalize())
        return
    PlayerProgression.gold -= 100
    PlayerProgression.inventory[item_id] = int(PlayerProgression.inventory.get(item_id, 0)) - amount
    kingdom_claims[region_name] = true
    PlayerProgression.save_data()
    PlayerProgression.stats_changed.emit()
    _save_kingdom()
    _refresh_kingdom_panel()
    _refresh_inventory()
    queue_redraw()
    _set_status("Kerajaan memperluas wilayah! %s kini berada di bawah panji Elarion." % region_name)

func _process_enemy_kingdom(delta: float) -> void:
    var region_centers: Dictionary = {
        "Hutan Barat": Vector2(2, 13),
        "Reruntuhan Utara": Vector2(17, 5),
        "Perkemahan Timur": Vector2(17, 16),
        "Lembah Orc": Vector2(2, 17)
    }
    if not enemy_kingdom_siege.is_empty():
        enemy_kingdom_siege["timer"] = float(enemy_kingdom_siege.get("timer", 0.0)) - delta
        var target_region := str(enemy_kingdom_siege.get("region", ""))
        var target_center: Vector2 = region_centers.get(target_region, Vector2(10, 10))
        for troop_index in range(enemy_kingdom_troops.size() - 1, -1, -1):
            var troop: Dictionary = enemy_kingdom_troops[troop_index]
            troop["cooldown"] = maxf(0.0, float(troop.get("cooldown", 0.0)) - delta)
            var troop_position: Vector2 = troop.get("position", target_center)
            var defeated_by_shadow := false
            var engaged_shadow_index := -1
            var engaged_shadow_distance := 1.15
            # Each enemy troop engages only one Shadow per attack cycle.
            # Pick the closest ready Shadow so the first roster slot is not unfairly targeted.
            for shadow_index in range(shadows.size()):
                var candidate_shadow: Dictionary = shadows[shadow_index]
                var candidate_distance: float = troop_position.distance_to(candidate_shadow.get("position", Vector2(-100, -100)))
                if candidate_distance <= engaged_shadow_distance and float(candidate_shadow.get("cooldown", 0.0)) <= 0.0:
                    engaged_shadow_distance = candidate_distance
                    engaged_shadow_index = shadow_index
            if engaged_shadow_index >= 0:
                var attacking_shadow: Dictionary = shadows[engaged_shadow_index]
                attacking_shadow["cooldown"] = 1.2
                var shadow_damage := int(attacking_shadow.get("attack", 5)) + PlayerProgression.shadow_attack_bonus
                troop["hp"] = maxi(0, int(troop.get("hp", 1)) - shadow_damage)
                shadows[engaged_shadow_index] = attacking_shadow
                if int(troop["hp"]) <= 0:
                    defeated_by_shadow = true
                    if str(troop.get("role", "")) == "komandan":
                        _set_status("KOMANDAN MUSUH TUMBANG! Aura komando pasukan musuh telah hilang.")
                    else:
                        _set_status("%s mengalahkan prajurit kerajaan musuh!" % str(attacking_shadow.get("species", "Shadow")))
            if defeated_by_shadow:
                enemy_kingdom_troops.remove_at(troop_index)
                continue
            var nearest_shadow := -1
            var nearest_distance := 4.5
            for shadow_index in range(shadows.size()):
                var shadow_position: Vector2 = shadows[shadow_index].get("position", Vector2(-100, -100))
                var shadow_distance := troop_position.distance_to(shadow_position)
                if shadow_distance < nearest_distance:
                    nearest_distance = shadow_distance
                    nearest_shadow = shadow_index
            # Guards prioritize Shadows threatening nearby archers or the commander.
            if str(troop.get("role", "")) == "penjaga":
                var intercept_shadow := -1
                var intercept_distance := 999.0
                for protected_troop in enemy_kingdom_troops:
                    var protected_role := str(protected_troop.get("role", ""))
                    if protected_role != "pemanah" and protected_role != "komandan":
                        continue
                    var protected_position: Vector2 = protected_troop.get("position", target_center)
                    if troop_position.distance_to(protected_position) > 3.5:
                        continue
                    for shadow_index in range(shadows.size()):
                        var threatening_position: Vector2 = shadows[shadow_index].get("position", Vector2(-100, -100))
                        if threatening_position.distance_to(protected_position) > 2.8:
                            continue
                        var guard_distance := troop_position.distance_to(threatening_position)
                        if guard_distance < intercept_distance:
                            intercept_distance = guard_distance
                            intercept_shadow = shadow_index
                if intercept_shadow >= 0:
                    nearest_shadow = intercept_shadow
                    nearest_distance = intercept_distance
            if nearest_shadow >= 0:
                var enemy_target: Dictionary = shadows[nearest_shadow]
                var enemy_target_position: Vector2 = enemy_target.get("position", target_center)
                var troop_role := str(troop.get("role", "penyerbu"))
                var attack_range := 3.2 if troop_role == "pemanah" else 0.85
                if troop_role == "pemanah" and nearest_distance < 1.8:
                    var retreat_direction := (troop_position - enemy_target_position).normalized()
                    troop_position += retreat_direction * float(troop.get("speed", 0.52)) * delta
                elif nearest_distance > attack_range:
                    troop_position = troop_position.move_toward(enemy_target_position, float(troop.get("speed", 0.72)) * delta)
                elif float(troop["cooldown"]) <= 0.0:
                    troop["cooldown"] = 2.0 if troop_role == "pemanah" else 1.6
                    var commander_bonus := _enemy_commander_bonus(troop_position)
                    enemy_target["hp"] = maxi(0, int(enemy_target.get("hp", 1)) - int(troop.get("attack", 4)) - commander_bonus)
                    if int(enemy_target["hp"]) <= 0:
                        var fallen_name := str(enemy_target.get("species", "Shadow"))
                        shadows.remove_at(nearest_shadow)
                        _save_shadows()
                        _set_status("%s gugur saat mempertahankan %s!" % [fallen_name, target_region])
                    else:
                        shadows[nearest_shadow] = enemy_target
            else:
                var outpost_target := target_center + Vector2(0, 1)
                var formation_offset: Vector2 = troop.get("formation_offset", Vector2.ZERO)
                var formation_target := outpost_target + formation_offset * 0.45
                troop_position = troop_position.move_toward(formation_target, float(troop.get("speed", 0.72)) * delta * 0.65)
            troop["position"] = troop_position
            enemy_kingdom_troops[troop_index] = troop
        if float(enemy_kingdom_siege["timer"]) <= 0.0:
            _resolve_enemy_siege()
        return
    var owned_regions: Array[String] = []
    for region_name in kingdom_claims.keys():
        if bool(kingdom_claims[region_name]):
            owned_regions.append(str(region_name))
    if owned_regions.is_empty():
        enemy_kingdom_timer = 55.0
        return
    enemy_kingdom_timer -= delta
    if enemy_kingdom_timer > 0.0:
        return
    var target_region := owned_regions[randi_range(0, owned_regions.size() - 1)]
    var threat := 2 + (1 if target_region == "Lembah Orc" else 0) + randi_range(0, 2)
    enemy_kingdom_siege = {"region": target_region, "timer": 20.0, "threat": threat, "initial_threat": threat, "wave": 1, "total_waves": 2}
    enemy_kingdom_troops.clear()
    for troop_index in range(threat):
        var is_commander := troop_index == 0 and threat >= 3
        var troop_role := "komandan" if is_commander else "pemanah" if troop_index % 3 == 1 else "penjaga" if troop_index % 3 == 2 else "penyerbu"
        var formation_offset := Vector2.ZERO
        match troop_role:
            "komandan":
                formation_offset = Vector2(0, -1.2)
            "pemanah":
                formation_offset = Vector2(-1.1 if troop_index % 2 == 1 else 1.1, -1.8)
            "penjaga":
                formation_offset = Vector2(-1.0 if troop_index % 2 == 0 else 1.0, 0.2)
            _:
                formation_offset = Vector2(0, 1.1 + float(troop_index % 2) * 0.35)
        var troop_spawn := Vector2(
            clampf(float(region_centers[target_region].x) + formation_offset.x + randf_range(-0.18, 0.18), 0.5, MAP_SIZE - 0.5),
            clampf(float(region_centers[target_region].y) + formation_offset.y + randf_range(-0.18, 0.18), 0.5, MAP_SIZE - 0.5)        )
        var troop_hp := 52 if is_commander else 22 if troop_role == "pemanah" else 40 if troop_role == "penjaga" else 24 + troop_index * 3
        var troop_attack := 7 if is_commander else 5 if troop_role == "pemanah" else 6 if troop_role == "penjaga" else 4
        var troop_speed := 0.56 if is_commander else 0.52 if troop_role == "pemanah" else 0.45 if troop_role == "penjaga" else 0.68 + float(troop_index % 2) * 0.12
        var troop_cooldown := 1.0 if is_commander else 2.0 if troop_role == "pemanah" else 1.4 if troop_role == "penjaga" else 0.8 + float(troop_index) * 0.25
        enemy_kingdom_troops.append({
            "position": troop_spawn, "role": troop_role,
            "formation_offset": formation_offset,
            "hp": troop_hp, "max_hp": troop_hp,
            "attack": troop_attack + (1 if target_region == "Lembah Orc" else 0),
            "speed": troop_speed, "cooldown": troop_cooldown
        })
    enemy_kingdom_timer = randf_range(75.0, 105.0)
    var commander_warning := " Dipimpin KOMANDAN MUSUH!" if threat >= 3 else ""
    _set_status("PASUKAN KERAJAAN MUSUH MENYERANG %s!%s Bertahan selama 20 detik!" % [target_region, commander_warning])
    if kingdom_panel and kingdom_panel.visible:
        _refresh_kingdom_panel()
    queue_redraw()

func _resolve_enemy_siege() -> void:
    if enemy_kingdom_siege.is_empty():
        return
    # Counterattacks resolve separately from defensive sieges. Capture the type
    # before clearing the operation dictionary.
    if str(enemy_kingdom_siege.get("type", "")) == "counterattack":
        var counter_region := str(enemy_kingdom_siege.get("region", ""))
        var counter_centers: Dictionary = {"Hutan Barat": Vector2(2.0, 13.0), "Reruntuhan Utara": Vector2(17.0, 5.0), "Perkemahan Timur": Vector2(17.0, 16.0), "Lembah Orc": Vector2(2.0, 17.0)}
        var counter_center: Vector2 = counter_centers.get(counter_region, Vector2(10.0, 10.0))
        var assault_power := 0
        var assault_count := 0
        for shadow in shadows:
            var shadow_position: Vector2 = shadow.get("position", Vector2(-100.0, -100.0))
            if shadow_position.distance_to(counter_center) > 3.0:
                continue
            assault_count += 1
            assault_power += maxi(1, int(shadow.get("attack", 5)) + int(shadow.get("level", 1)) / 5 + PlayerProgression.shadow_attack_bonus)
        var difficulty := 24 + (1 if counter_region == "Lembah Orc" else 0)
        var defenders_defeated := enemy_kingdom_troops.is_empty()
        enemy_kingdom_siege.clear()
        enemy_kingdom_troops.clear()
        if defenders_defeated and assault_count > 0 and assault_power >= difficulty:
            kingdom_claims[counter_region] = true
            enemy_controlled_regions[counter_region] = false
            kingdom_region_integrity[counter_region] = 3
            PlayerProgression.add_gold(25)
            var recapture_item := "orc_fang" if counter_region == "Lembah Orc" else "wolf_pelt" if counter_region == "Hutan Barat" else "bone_shard" if counter_region == "Reruntuhan Utara" else "raider_token"
            PlayerProgression.add_item(recapture_item, 2)
            last_siege_report = "SERANGAN BALIK BERHASIL — %s direbut kembali! Kekuatan %d vs pertahanan musuh %d. %d Shadow dikerahkan. Hadiah +25 Gold dan 2 material." % [counter_region, assault_power, difficulty, assault_count]
            _set_status("%s berhasil direbut kembali! +25 Gold dan 2 material." % counter_region)
        else:
            last_siege_report = "SERANGAN BALIK GAGAL — %s masih dikuasai musuh. Kekuatan %d vs pertahanan %d. Tambah level atau jumlah Shadow, lalu coba lagi." % [counter_region, assault_power, difficulty]
            _set_status("Serangan balik %s gagal. Pasukan selamat; perkuat Shadow lalu coba lagi." % counter_region)
        _save_kingdom()
        PlayerProgression.save_data()
        if kingdom_panel and kingdom_panel.visible:
            _refresh_kingdom_panel()
        if territory_panel and territory_panel.visible:
            _refresh_territory_panel()
        queue_redraw()
        return
    var region_name := str(enemy_kingdom_siege.get("region", ""))
    var threat := int(enemy_kingdom_siege.get("threat", 2))
    var region_centers: Dictionary = {
        "Hutan Barat": Vector2(2, 13),
        "Reruntuhan Utara": Vector2(17, 5),
        "Perkemahan Timur": Vector2(17, 16),
        "Lembah Orc": Vector2(2, 17)
    }
    var center: Vector2 = region_centers.get(region_name, Vector2(10, 10))
    var garrison := 0
    var stationed_shadows := 0
    var veteran_bonus := 0
    var tank_bonus := 0
    var vanguard_bonus := 0
    var support_bonus := 0
    var tank_count := 0
    var vanguard_count := 0
    var support_count := 0
    for shadow in shadows:
        var shadow_position: Vector2 = shadow.get("position", Vector2(-100, -100))
        if shadow_position.distance_to(center) <= 5.0:
            stationed_shadows += 1
            var veteran := int(int(shadow.get("level", 1)) >= 10)
            veteran_bonus += veteran
            garrison += 1 + veteran
            var shadow_name := str(shadow.get("evolution_name", shadow.get("species", ""))).to_lower()
            if shadow_name.contains("grave knight") or shadow_name.contains("bone sovereign") or shadow_name.contains("fenrir") or shadow_name.contains("orc brute"):
                tank_bonus += 2
                tank_count += 1
            elif shadow_name.contains("marauder") or shadow_name.contains("warlord") or shadow_name.contains("dreadfang") or shadow_name.contains("wolf") or shadow_name.contains("warg"):
                vanguard_bonus += 1
                vanguard_count += 1
            elif shadow_name.contains("slime"):
                support_bonus += 1
                support_count += 1
    var player_support := 2 if player_cell.distance_to(center) <= 4.5 else 0
    var formation_bonus := stationed_shadows if shadow_formation == "guard" else 0
    var defense := garrison + tank_bonus + vanguard_bonus + support_bonus + formation_bonus + player_support + int(kingdom_buildings.get("watchtower", 0)) * 2 + int(kingdom_buildings.get("barracks", 0))
    var surviving_raiders := enemy_kingdom_troops.size()
    var commander_count := 0
    var archer_count := 0
    var guard_count := 0
    var raider_count := 0
    for troop in enemy_kingdom_troops:
        match str(troop.get("role", "penyerbu")):
            "komandan": commander_count += 1
            "pemanah": archer_count += 1
            "penjaga": guard_count += 1
            _: raider_count += 1
    threat = maxi(1, surviving_raiders)
    var current_wave := int(enemy_kingdom_siege.get("wave", 1))
    var total_waves := int(enemy_kingdom_siege.get("total_waves", 1))
    if current_wave < total_waves:
        var reinforcements := int(enemy_kingdom_siege.get("initial_threat", 2))
        enemy_kingdom_siege["wave"] = current_wave + 1
        enemy_kingdom_siege["timer"] = 8.0
        for reinforcement_index in range(reinforcements):
            var reinforcement_role := "penjaga" if reinforcement_index % 2 == 0 else "penyerbu"
            var reinforcement_offset := Vector2(-0.8 if reinforcement_index % 2 == 0 else 0.8, 1.0 + float(reinforcement_index) * 0.2)
            var reinforcement_position: Vector2 = center + reinforcement_offset + Vector2(randf_range(-0.15, 0.15), randf_range(-0.15, 0.15))
            var reinforcement_hp := 34 if reinforcement_role == "penjaga" else 28
            enemy_kingdom_troops.append({
                "position": reinforcement_position,
                "role": reinforcement_role,
                "formation_offset": reinforcement_offset,
                "hp": reinforcement_hp,
                "max_hp": reinforcement_hp,
                "attack": 5 if reinforcement_role == "penjaga" else 4,
                "speed": 0.48 if reinforcement_role == "penjaga" else 0.68,
                "cooldown": 0.8
            })
        _set_status("GELOMBANG 2/%d! Bala bantuan musuh tiba di %s! Bertahan 8 detik lagi!" % [total_waves, region_name])
        queue_redraw()
        return
    var wave_count := int(enemy_kingdom_siege.get("total_waves", 1))
    var support_text := "Pemain hadir" if player_support > 0 else "Pemain tidak hadir"
    var role_text := "Tank %d (+%d) | Vanguard %d (+%d) | Support %d (+%d) | Formasi Guard +%d" % [tank_count, tank_bonus, vanguard_count, vanguard_bonus, support_count, support_bonus, formation_bonus]
    var attacker_text := "Komandan %d | Pemanah %d | Penjaga %d | Penyerbu %d" % [commander_count, archer_count, guard_count, raider_count]
    enemy_kingdom_siege.clear()
    enemy_kingdom_troops.clear()
    if defense >= threat:
        enemy_kingdom_raids_repulsed += 1
        var reward := randi_range(12, 20)
        PlayerProgression.add_gold(reward)
        var reward_item := "wolf_pelt" if region_name == "Hutan Barat" else "bone_shard" if region_name == "Reruntuhan Utara" else "raider_token" if region_name == "Perkemahan Timur" else "orc_fang"
        PlayerProgression.add_item(reward_item, 1)
        PlayerProgression.save_data()
        _save_kingdom()
        last_siege_report = "MENANG — %s | %d gelombang | Pertahanan %d vs %d penyerbu | %d Shadow (+%d veteran) | %s | %s | Musuh: %s | Hadiah +%d Gold +1 %s." % [region_name, wave_count, defense, threat, stationed_shadows, veteran_bonus, role_text, support_text, attacker_text, reward, reward_item.replace("_", " ").capitalize()]
        _set_status("Serangan %s dipukul mundur! Pertahanan %d vs %d. +%d Gold dan +1 %s." % [region_name, defense, threat, reward, reward_item.replace("_", " ").capitalize()])
    else:
        var integrity := maxi(0, int(kingdom_region_integrity.get(region_name, 3)) - 1)
        kingdom_region_integrity[region_name] = integrity
        last_siege_report = "KALAH — %s | %d gelombang | Pertahanan %d vs %d penyerbu | %d Shadow (+%d veteran) | %s | %s | Musuh: %s | Integritas pos %d/3." % [region_name, wave_count, defense, threat, stationed_shadows, veteran_bonus, role_text, support_text, attacker_text, integrity]
        if integrity <= 0:
            kingdom_claims[region_name] = false
            enemy_controlled_regions[region_name] = true
            kingdom_region_integrity[region_name] = 3
            last_siege_report += " Wilayah direbut musuh."
            _set_status("%s jatuh ke tangan kerajaan musuh! Wilayah harus direbut kembali." % region_name)
        else:
            _set_status("Pertahanan %s ditembus! Daya tahan pos tersisa %d/3 (pertahanan %d vs ancaman %d)." % [region_name, integrity, defense, threat])
        _save_kingdom()
    if kingdom_panel and kingdom_panel.visible:
        _refresh_kingdom_panel()
    if territory_panel and territory_panel.visible:
        _refresh_territory_panel()
    queue_redraw()

func _enemy_commander_bonus(position: Vector2) -> int:
    for troop in enemy_kingdom_troops:
        if str(troop.get("role", "")) == "komandan" and int(troop.get("hp", 0)) > 0:
            var commander_position: Vector2 = troop.get("position", Vector2.ZERO)
            if position.distance_to(commander_position) <= 3.0:
                return 1
    return 0

func _draw_enemy_troops() -> void:
    for troop in enemy_kingdom_troops:
        var p: Vector2 = _iso(troop.get("position", Vector2.ZERO))
        var bob := sin(world_time * 5.0 + p.x * 0.08) * 1.2
        var troop_role := str(troop.get("role", "penyerbu"))
        var is_commander := troop_role == "komandan"
        var is_archer := troop_role == "pemanah"
        var is_guard := troop_role == "penjaga"
        var body_color := Color("#59313a") if is_commander else Color("#526b83") if is_archer else Color("#56604b") if is_guard else Color("#7b3038")
        var helmet_color := Color("#c08a38") if is_commander else Color("#7198b8") if is_archer else Color("#a2a68a") if is_guard else Color("#a94b45")
        _draw_ground_ellipse(p + Vector2(0, 3), Vector2(12 if is_commander else 10, 4), Color("#101015"))
        draw_rect(Rect2(p + Vector2(-7 if is_commander else -6, -18 + bob), Vector2(14 if is_commander else 12, 14 if is_commander else 13)), body_color)
        draw_rect(Rect2(p + Vector2(-6 if is_commander else -5, -28 + bob), Vector2(12 if is_commander else 10, 10 if is_commander else 9)), helmet_color)
        draw_rect(Rect2(p + Vector2(-4, -25 + bob), Vector2(2, 2)), Color("#f2c078"))
        draw_rect(Rect2(p + Vector2(2, -25 + bob), Vector2(2, 2)), Color("#f2c078"))
        if is_archer:
            draw_line(p + Vector2(7, -17 + bob), p + Vector2(12, -7 + bob), Color("#d9c9a0"), 1.5)
            draw_line(p + Vector2(7, -17 + bob), p + Vector2(7, -7 + bob), Color("#d9c9a0"), 1.0)
        else:
            draw_line(p + Vector2(6, -12 + bob), p + Vector2(12, -3 + bob), Color("#c5c0b4"), 2.0)
        if is_guard:
            draw_rect(Rect2(p + Vector2(-11, -15 + bob), Vector2(4, 9)), Color("#a2a68a"))
        if is_commander:
            draw_line(p + Vector2(-7, -17 + bob), p + Vector2(-7, -36 + bob), Color("#c8c2b4"), 1.5)
            draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -36 + bob), p + Vector2(2, -33 + bob), p + Vector2(-7, -29 + bob)]), Color("#e0b34e"))
        var hp_ratio := clampf(float(troop.get("hp", 0)) / maxf(1.0, float(troop.get("max_hp", 1))), 0.0, 1.0)
        draw_rect(Rect2(p + Vector2(-8, -30 + bob), Vector2(16, 2)), Color("#2a2022"))
        draw_rect(Rect2(p + Vector2(-8, -30 + bob), Vector2(16 * hp_ratio, 2)), Color("#d95750"))

func _draw_enemy_siege() -> void:
    if enemy_kingdom_siege.is_empty():
        return
    var region_centers: Dictionary = {
        "Hutan Barat": Vector2(2, 13),
        "Reruntuhan Utara": Vector2(17, 5),
        "Perkemahan Timur": Vector2(17, 16),
        "Lembah Orc": Vector2(2, 17)
    }
    var region_name := str(enemy_kingdom_siege.get("region", ""))
    var center: Vector2 = region_centers.get(region_name, Vector2(10, 10))
    var p := _iso(center + Vector2(0, 1))
    draw_line(p + Vector2(0, -4), p + Vector2(0, -34), Color("#c8c2b4"), 2.0)
    var is_counterattack := str(enemy_kingdom_siege.get("type", "")) == "counterattack"
    var banner_color := Color("#477fc2") if is_counterattack else Color("#b84a45")
    var marker_color := Color("#72b8f0") if is_counterattack else Color("#f06a55")
    draw_colored_polygon(PackedVector2Array([p + Vector2(0, -33), p + Vector2(19, -28), p + Vector2(0, -21)]), banner_color)
    draw_circle(p + Vector2(0, -39), 4.0 + sin(world_time * 7.0) * 1.5, marker_color)
    # Fixed-screen operation HUD: distinguish an offensive counterattack from a defensive siege.
    var wave := int(enemy_kingdom_siege.get("wave", 1))
    var total_waves := int(enemy_kingdom_siege.get("total_waves", 1))
    var remaining := maxf(0.0, float(enemy_kingdom_siege.get("timer", 0.0)))
    var phase_duration := 18.0 if is_counterattack else 8.0 if wave >= 2 else 20.0
    var progress := clampf(remaining / phase_duration, 0.0, 1.0)
    var hud_rect := Rect2(Vector2(14, 92), Vector2(224, 48))
    draw_rect(hud_rect, Color(0.055, 0.065, 0.085, 0.94))
    draw_rect(Rect2(hud_rect.position, Vector2(hud_rect.size.x, 2)), banner_color)
    var operation_label := "SERANG BALIK" if is_counterattack else "PENGEPUNGAN"
    draw_string(ThemeDB.fallback_font, Vector2(23, 109), "%s: %s" % [operation_label, region_name.to_upper()], HORIZONTAL_ALIGNMENT_LEFT, 205, 10, Color("#f0d8c0"))
    draw_string(ThemeDB.fallback_font, Vector2(23, 125), "GELOMBANG %d/%d  |  %.1f dtk" % [wave, total_waves, remaining], HORIZONTAL_ALIGNMENT_LEFT, 205, 11, Color("#ffffff"))
    draw_rect(Rect2(Vector2(23, 131), Vector2(205, 4)), Color("#392d31"))
    draw_rect(Rect2(Vector2(23, 131), Vector2(205.0 * progress, 4)), banner_color)

func _process_kingdom_economy(delta: float) -> void:
    var treasury_level := int(kingdom_buildings.get("treasury", 0))
    if treasury_level <= 0:
        return
    kingdom_income_timer += delta
    if kingdom_income_timer >= 30.0:
        kingdom_income_timer -= 30.0
        PlayerProgression.add_gold(treasury_level)
        if kingdom_panel and kingdom_panel.visible:
            _refresh_kingdom_panel()
        _set_status("Perbendaharaan menghasilkan +%d Gold." % treasury_level)
func _save_kingdom() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("kingdom", "buildings", kingdom_buildings)
    cfg.set_value("kingdom", "claims", kingdom_claims)
    cfg.set_value("kingdom", "enemy_controlled_regions", enemy_controlled_regions)
    cfg.set_value("kingdom", "region_integrity", kingdom_region_integrity)
    cfg.set_value("kingdom", "enemy_raids_repulsed", enemy_kingdom_raids_repulsed)
    cfg.set_value("kingdom", "last_siege_report", last_siege_report)
    cfg.save("user://shadowlord_kingdom.cfg")

func _load_kingdom() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://shadowlord_kingdom.cfg") != OK:
        return
    var saved: Dictionary = cfg.get_value("kingdom", "buildings", {})
    for building_id in ["hall", "barracks", "watchtower", "treasury"]:
        kingdom_buildings[building_id] = clampi(int(saved.get(building_id, 0)), 0, 3)
    var saved_claims: Dictionary = cfg.get_value("kingdom", "claims", {})
    var saved_integrity: Dictionary = cfg.get_value("kingdom", "region_integrity", {})
    var saved_enemy_regions: Dictionary = cfg.get_value("kingdom", "enemy_controlled_regions", {})
    for region_name in kingdom_claims.keys():
        kingdom_claims[region_name] = bool(saved_claims.get(region_name, false))
        enemy_controlled_regions[region_name] = bool(saved_enemy_regions.get(region_name, false))
        kingdom_region_integrity[region_name] = clampi(int(saved_integrity.get(region_name, 3)), 0, 3)
    enemy_kingdom_raids_repulsed = int(cfg.get_value("kingdom", "enemy_raids_repulsed", 0))
    last_siege_report = str(cfg.get_value("kingdom", "last_siege_report", "Belum ada laporan pengepungan."))

func _toggle_inventory() -> void:
    inventory_panel.visible = not inventory_panel.visible
    inventory_button.text = "CLOSE" if inventory_panel.visible else "BAG"
    if inventory_panel.visible:
        army_panel.visible = false
        army_button.text = "ARMY"
        territory_panel.visible = false
        territory_button.text = "WILAYAH"
        kingdom_panel.visible = false
        kingdom_button.text = "KERAJAAN"
        _refresh_inventory()

func _refresh_inventory() -> void:
    if inventory_label == null:
        return
    var lines := ["Gold: %d" % PlayerProgression.gold]
    var item_ids: Array = PlayerProgression.inventory.keys()
    item_ids.sort()
    if item_ids.is_empty():
        lines.append("Belum ada material.")
    else:
        for item_id in item_ids:
            var item_name := "Slime Core" if str(item_id) == "slime_core" else str(item_id).replace("_", " ").capitalize()
            lines.append("%s: %d" % [item_name, int(PlayerProgression.inventory[item_id])])
    lines.append("Material dari perburuan dapat dipakai untuk crafting.")
    lines.append("Shadow Fang: %s" % ("Dibuat (+3 damage)" if PlayerProgression.crafted_shadow_fang else "Belum dibuat"))
    lines.append("Shadow Armor: %s" % ("Dibuat (+20 HP Shadow)" if PlayerProgression.crafted_shadow_armor else "Belum dibuat"))
    inventory_label.text = " | ".join(lines)

func _craft_shadow_fang() -> void:
    if PlayerProgression.crafted_shadow_fang:
        _set_status("Shadow Fang sudah berhasil dibuat.")
        return
    var cores := int(PlayerProgression.inventory.get("slime_core", 0))
    if cores < 3 or PlayerProgression.gold < 15:
        _set_status("Butuh 3 Slime Core dan 15 Gold untuk membuat Shadow Fang.")
        return
    PlayerProgression.inventory["slime_core"] = cores - 3
    PlayerProgression.gold -= 15
    PlayerProgression.weapon_damage_bonus += 3
    PlayerProgression.crafted_shadow_fang = true
    PlayerProgression.save_data()
    PlayerProgression.stats_changed.emit()
    _refresh_inventory()
    _set_status("Shadow Fang berhasil dibuat! Serangan Necromancer +3 damage.")

func _craft_shadow_armor() -> void:
    if PlayerProgression.crafted_shadow_armor:
        _set_status("Shadow Armor sudah dibuat.")
        return
    var cores := int(PlayerProgression.inventory.get("slime_core", 0))
    if cores < 5 or PlayerProgression.gold < 25:
        _set_status("Butuh 5 Slime Core dan 25 Gold untuk Shadow Armor.")
        return
    PlayerProgression.inventory["slime_core"] = cores - 5
    PlayerProgression.gold -= 25
    PlayerProgression.shadow_armor_bonus = 20
    PlayerProgression.crafted_shadow_armor = true
    for i in range(shadows.size()):
        var shadow: Dictionary = shadows[i]
        shadow["max_hp"] = int(shadow.get("max_hp", 20)) + 20
        shadow["hp"] = int(shadow.get("hp", 20)) + 20
        shadows[i] = shadow
    _save_shadows()
    PlayerProgression.save_data()
    PlayerProgression.stats_changed.emit()
    _refresh_inventory()
    _set_status("Shadow Armor selesai! Seluruh Shadow mendapat +20 HP maksimum.")

func _apply_responsive_ui_layout() -> void:
    if not is_instance_valid(ui_layer):
        return
    var view := get_viewport_rect().size
    if view.x <= 0.0 or view.y <= 0.0:
        return
    var margin := clampf(minf(view.x, view.y) * 0.018, 8.0, 16.0)
    var top_buttons: Array = [kingdom_button, territory_button, army_button, inventory_button]
    var top_button_height := clampf(view.y * 0.075, 34.0, 42.0)
    var panel_width: float
    var panel_top: float
    var panel_height: float

    if view.x < view.y:
        # Portrait: stack navigation below the HUD in a two-column grid.
        var hud_width := view.x - margin * 2.0
        hud_panel.position = Vector2(margin, margin)
        hud_panel.size = Vector2(hud_width, 82.0)
        hud_panel.custom_minimum_size = Vector2(hud_width, 0.0)
        status_label.position = Vector2(margin + 4.0, margin + 82.0)
        status_label.size = Vector2(hud_width - 8.0, 28.0)
        status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        var nav_gap := 5.0
        var nav_width := (view.x - margin * 2.0 - nav_gap) * 0.5
        for i in range(top_buttons.size()):
            var button: Button = top_buttons[i]
            button.size = Vector2(nav_width, top_button_height)
            button.position = Vector2(margin + (i % 2) * (nav_width + nav_gap), margin + 114.0 + floori(float(i) / 2.0) * (top_button_height + nav_gap))
        panel_width = view.x - margin * 2.0
        panel_top = margin + 114.0 + 2.0 * (top_button_height + nav_gap) + 4.0
        panel_height = maxf(110.0, view.y - panel_top - 160.0)
        for panel in [territory_panel, kingdom_panel, army_panel, inventory_panel]:
            if is_instance_valid(panel):
                panel.position = Vector2(margin, panel_top)
                panel.size = Vector2(panel_width, panel_height)
                panel.custom_minimum_size = panel.size
    else:
        # Landscape: keep the HUD at upper left and navigation at upper right.
        var top_button_width := clampf(view.x * 0.105, 54.0, 94.0)
        var top_gap := clampf(view.x * 0.008, 4.0, 8.0)
        var top_right := view.x - margin
        for button in top_buttons:
            if is_instance_valid(button):
                button.size = Vector2(top_button_width, top_button_height)
                top_right -= top_button_width
                button.position = Vector2(top_right, margin)
                top_right -= top_gap
        var hud_width := clampf(view.x * 0.36, 190.0, 340.0)
        hud_panel.position = Vector2(margin, margin)
        hud_panel.size = Vector2(hud_width, 76.0)
        hud_panel.custom_minimum_size = Vector2(hud_width, 0.0)
        status_label.position = Vector2(margin + hud_width + 10.0, margin + 8.0)
        status_label.size = Vector2(maxf(80.0, top_right - status_label.position.x), 48.0)
        status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        panel_width = clampf(view.x * 0.43, 210.0, 340.0)
        panel_top = margin + top_button_height + 8.0
        panel_height = minf(clampf(view.y * 0.62, 150.0, 340.0), view.y - top_button_height - margin * 3.0)
        for panel in [territory_panel, kingdom_panel, army_panel, inventory_panel]:
            if is_instance_valid(panel):
                panel.position = Vector2(view.x - panel_width - margin, panel_top)
                panel.size = Vector2(panel_width, panel_height)
                panel.custom_minimum_size = panel.size

    # Movement and combat controls are anchored to opposite lower corners.
    var move_size := clampf(minf(view.x, view.y) * 0.095, 40.0, 52.0)
    var move_center := Vector2(margin + move_size * 1.55, view.y - margin - move_size * 1.55)
    var move_positions := {
        "up": move_center + Vector2(0.0, -move_size * 0.82),
        "down": move_center + Vector2(0.0, move_size * 0.82),
        "left": move_center + Vector2(-move_size * 1.12, 0.0),
        "right": move_center + Vector2(move_size * 1.12, 0.0)
    }
    for direction in move_positions:
        var move_button: Button = ui_move_buttons.get(direction)
        if is_instance_valid(move_button):
            move_button.position = move_positions[direction] - Vector2(move_size * 0.5, move_size * 0.5)
            move_button.size = Vector2(move_size, move_size)

    var action_width := clampf(view.x * 0.105, 58.0, 92.0)
    var action_height := clampf(minf(view.y * 0.072, view.x * 0.09), 32.0, 40.0)
    var action_gap := 5.0
    var action_left := view.x - margin - action_width * 2.0 - action_gap
    var action_top := view.y - margin - action_height * 4.0 - action_gap * 3.0
    var action_rows := [
        ["ATTACK", "SOUL"],
        ["FOLLOW", "GUARD"],
        ["TRAIN", "HUNT"],
        ["AWAKEN", ""]
    ]
    for row_index in range(action_rows.size()):
        for col_index in range(2):
            var caption: String = action_rows[row_index][col_index]
            if caption.is_empty():
                continue
            var action_button: Button = ui_action_buttons.get(caption)
            if is_instance_valid(action_button):
                action_button.position = Vector2(action_left + col_index * (action_width + action_gap), action_top + row_index * (action_height + action_gap))
                action_button.size = Vector2(action_width, action_height)



func _add_hold_button(caption: String, pos: Vector2, direction: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(48, 48)
    button.modulate = Color(0.82, 0.86, 0.9, 0.88)
    ui_layer.add_child(button)
    ui_move_buttons[direction] = button
    button.button_down.connect(func(): held[direction] = true)
    button.button_up.connect(func(): held[direction] = false)

func _add_action_button(caption: String, pos: Vector2, button_size: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = button_size
    ui_layer.add_child(button)
    ui_action_buttons[caption] = button
    button.pressed.connect(action)

func _attack() -> void:
    if player_attack_cooldown > 0.0:
        return
    player_attack_cooldown = 0.55
    attack_effect_timer = 0.24
    AudioManager.play_combat()
    for i in range(slimes.size()):
        if slimes[i].distance_to(player_cell) <= 1.7:
            slime_hp[i] = maxi(0, slime_hp[i] - (10 + PlayerProgression.weapon_damage_bonus))
            _set_status("Serangan mengenai slime! Sisa HP %d" % slime_hp[i])
            if slime_hp[i] <= 0:
                _remove_slime(i)
                _award_xp(12, "Slime dikalahkan! +12 XP")
                _grant_monster_loot()
                if PlayerProgression.awakened:
                    _raise_shadow("Forest Slime")
            return
    for i in range(wild_monsters.size()):
        var wild: Dictionary = wild_monsters[i]
        if player_cell.distance_to(wild["position"]) <= 1.7:
            wild["hp"] = maxi(0, int(wild["hp"]) - (10 + PlayerProgression.weapon_damage_bonus))
            if int(wild["hp"]) <= 0:
                var defeated_species := str(wild["species"])
                wild_monsters.remove_at(i)
                _queue_wild_respawn(defeated_species)
                _award_xp(20, defeated_species + " dikalahkan! +20 XP")
                _grant_wild_loot(defeated_species)
                if PlayerProgression.awakened:
                    _raise_shadow(defeated_species)
            else:
                wild_monsters[i] = wild
                _set_status("%s terkena serangan! HP %d/%d" % [str(wild["species"]), int(wild["hp"]), int(wild["max_hp"])])            return
    if player_cell.distance_to(Vector2(6, 7)) < 2.2 or player_cell.distance_to(Vector2(9, 7)) < 2.2 or player_cell.distance_to(Vector2(7, 9)) < 2.2:
        _set_status("Area latihan ini khusus Shadow. Perintahkan pasukan dengan TRAIN.")
    else:
        _set_status("Tidak ada monster dalam jangkauan serangan.")

func _archery() -> void:
    if archery_cooldown > 0.0:
        _set_status("Energi jiwa sedang pulih.")
        return
    var target := _nearest_slime_index(player_cell)
    var wild_target := _nearest_wild_monster_index(player_cell)
    var use_wild := wild_target >= 0 and (target < 0 or player_cell.distance_to(wild_monsters[wild_target]["position"]) < player_cell.distance_to(slimes[target]))
    var has_slime_target := target >= 0 and player_cell.distance_to(slimes[target]) <= 5.5
    var has_wild_target := use_wild and player_cell.distance_to(wild_monsters[wild_target]["position"]) <= 5.5
    if not has_slime_target and not has_wild_target:
        _set_status("Tidak ada monster dalam jangkauan Soul Bolt.")
        return
    if not PlayerProgression.spend_mana(12):
        _set_status("Mana tidak cukup untuk Soul Bolt.")
        return
    archery_cooldown = 1.0
    AudioManager.play_magic()
    var damage := 18 + PlayerProgression.weapon_damage_bonus
    if has_wild_target:
        var wild: Dictionary = wild_monsters[wild_target]
        wild["hp"] = maxi(0, int(wild["hp"]) - damage)
        if int(wild["hp"]) <= 0:
            var defeated_species := str(wild["species"])
            wild_monsters.remove_at(wild_target)
            _award_xp(20, "Soul Bolt menghabisi " + defeated_species + "! +20 XP")
            _grant_wild_loot(defeated_species)
            if PlayerProgression.awakened:
                _raise_shadow(defeated_species)
        else:
            wild_monsters[wild_target] = wild
            _set_status("Soul Bolt mengenai %s! HP %d/%d" % [str(wild["species"]), int(wild["hp"]), int(wild["max_hp"])])
    else:
        slime_hp[target] = maxi(0, slime_hp[target] - damage)
        if slime_hp[target] <= 0:
            _remove_slime(target)
            _award_xp(12, "Soul Bolt menghabisi Slime! +12 XP")
            _grant_monster_loot()
            if PlayerProgression.awakened:
                _raise_shadow("Forest Slime")
        else:
            _set_status("Soul Bolt mengenai Slime! HP tersisa %d" % slime_hp[target])
func _award_xp(amount: int, message: String) -> void:
    local_xp += amount
    PlayerProgression.add_xp(amount)
    player_max_hp = PlayerProgression.max_hp
    player_hp = PlayerProgression.hp
    _set_status(message)

func _train() -> void:
    if shadows.is_empty():
        _set_status("Belum ada Shadow. Bangkitkan monster terlebih dahulu.")
        return
    shadow_formation = "train"
    _save_shadows()
    _set_status("Perintah TRAIN: Shadow menuju effigy dan Soul Target.")

func _follow() -> void:
    shadow_formation = "follow"
    _save_shadows()
    _set_status("Perintah Shadow: Follow")

func _guard() -> void:
    shadow_formation = "guard"
    _save_shadows()
    _set_status("Perintah Shadow: Guard")

func _hunt() -> void:
    shadow_formation = "hunt"
    _save_shadows()
    _set_status("Perintah Shadow: Hunt")

func _awaken() -> void:
    if PlayerProgression.awaken_necromancer():
        _set_status("KEBANGKITAN! Kekuatan Necromancer terbuka.")
    elif PlayerProgression.awakened:
        _set_status("Kekuatan Necromancer sudah terbangkitkan.")
    else:
        _set_status("Kebangkitan terbuka pada Level 10. Level saat ini: %d" % PlayerProgression.level)

func _remove_slime(index: int) -> void:
    if index < 0 or index >= slimes.size():
        return
    slimes.remove_at(index)
    slime_hp.remove_at(index)
    slime_hunger.remove_at(index)
    slime_growth.remove_at(index)
    slime_wander.remove_at(index)
    slime_attack_timer.remove_at(index)

func _raise_shadow(species: String) -> void:
    var max_slots := 3 + int(PlayerProgression.level / 10)
    if shadows.size() >= max_slots:
        _set_status("Kapasitas Shadow penuh (%d/%d)." % [shadows.size(), max_slots])
        return
    var skill_name := "Acid Burst" if species.to_lower().contains("slime") else "Shadow Slash"
    var skill_damage := 4 if skill_name == "Acid Burst" else 6
    shadows.append({"species": species, "level": 1, "hp": 20 + PlayerProgression.shadow_armor_bonus, "max_hp": 20 + PlayerProgression.shadow_armor_bonus, "attack": 5, "xp": 0, "farm_kills": 0, "skill_name": skill_name, "skill_damage": skill_damage, "skill_cooldown": 0.0, "position": player_cell + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)), "cooldown": 0.0})
    _save_shadows()
    _set_status("%s berhasil dibangkitkan sebagai Shadow! (%d)" % [species, shadows.size()])

func _process_shadow_squad(delta: float) -> void:
    var training_spots: Array[Vector2] = [Vector2(6, 7), Vector2(9, 7), Vector2(7, 9), Vector2(10, 8)]
    for i in range(shadows.size()):
        var shadow: Dictionary = shadows[i]
        shadow["cooldown"] = maxf(0.0, float(shadow.get("cooldown", 0.0)) - delta)
        shadow["skill_cooldown"] = maxf(0.0, float(shadow.get("skill_cooldown", 0.0)) - delta)
        shadow["training_timer"] = maxf(0.0, float(shadow.get("training_timer", 0.0)) - delta)
        var destination: Vector2 = player_cell + Vector2(cos(float(i) * 2.4), sin(float(i) * 2.4)) * 1.25
        var assigned_region := str(shadow.get("garrison_region", ""))
        if not enemy_kingdom_siege.is_empty() and str(enemy_kingdom_siege.get("type", "")) == "counterattack":
            var counter_centers: Dictionary = {"Hutan Barat": Vector2(2.0, 13.0), "Reruntuhan Utara": Vector2(17.0, 5.0), "Perkemahan Timur": Vector2(17.0, 16.0), "Lembah Orc": Vector2(2.0, 17.0)}
            var counter_center: Vector2 = counter_centers.get(str(enemy_kingdom_siege.get("region", "")), player_cell)
            destination = counter_center + Vector2(cos(float(i) * 2.4), sin(float(i) * 2.4)) * 0.8
        elif assigned_region != "":
            var garrison_centers: Dictionary = {"Hutan Barat": Vector2(2.0, 13.0), "Reruntuhan Utara": Vector2(17.0, 5.0), "Perkemahan Timur": Vector2(17.0, 16.0), "Lembah Orc": Vector2(2.0, 17.0)}
            var garrison_center: Vector2 = garrison_centers.get(assigned_region, player_cell)
            destination = garrison_center + Vector2(cos(float(i) * 2.4), sin(float(i) * 2.4)) * 1.1
        elif shadow_formation == "guard":
            destination = Vector2(8.0, 8.0) + Vector2(cos(float(i) * 2.4), sin(float(i) * 2.4)) * 2.0
        elif shadow_formation == "train":
            destination = training_spots[i % training_spots.size()]
            if shadow["position"].distance_to(destination) < 0.8 and float(shadow["training_timer"]) <= 0.0:
                shadow["training_timer"] = 4.0
                shadow["xp"] = int(shadow.get("xp", 0)) + 6
                shadows[i] = shadow
                _level_shadow(i)
                _save_shadows()
                shadow = shadows[i]
                if int(shadow["level"]) > 1:
                    _set_status("%s berlatih: Lv.%d, XP %d" % [str(shadow["species"]), int(shadow["level"]), int(shadow["xp"])])
                else:
                    _set_status("%s mendapat +6 XP latihan." % str(shadow["species"]))
        elif shadow_formation == "hunt":
            var prey_index := _nearest_slime_index(shadow["position"])
            var wild_index := _nearest_wild_monster_index(shadow["position"])
            var hunt_wild: bool = wild_index >= 0 and (prey_index < 0 or shadow["position"].distance_to(wild_monsters[wild_index]["position"]) < shadow["position"].distance_to(slimes[prey_index]))
            if hunt_wild:
                var wild: Dictionary = wild_monsters[wild_index]
                var wild_target: Vector2 = wild["position"]
                destination = _shadow_hunt_slot(wild_target, i)
                if shadow["position"].distance_to(wild_target) < 1.1 and float(shadow["cooldown"]) <= 0.0:
                    shadow["cooldown"] = 1.2
                    var wild_strike_damage := int(shadow["attack"]) + PlayerProgression.shadow_attack_bonus
                    if float(shadow.get("skill_cooldown", 0.0)) <= 0.0:
                        wild_strike_damage += int(shadow.get("skill_damage", 4))
                        shadow["skill_cooldown"] = 6.0
                        _set_status("%s menggunakan %s!" % [str(shadow["species"]), str(shadow.get("skill_name", "Shadow Skill"))])
                    wild["hp"] = maxi(0, int(wild["hp"]) - wild_strike_damage)
                    if int(wild["hp"]) <= 0:
                        var defeated_species := str(wild["species"])
                        wild_monsters.remove_at(wild_index)
                        _queue_wild_respawn(defeated_species)
                        shadow["xp"] = int(shadow.get("xp", 0)) + 16
                        shadow["farm_kills"] = int(shadow.get("farm_kills", 0)) + 1
                        shadows[i] = shadow
                        _level_shadow(i)
                        shadow = shadows[i]
                        _try_evolve_shadow(i)
                        shadow = shadows[i]
                        _save_shadows()
                        _grant_wild_loot(defeated_species)
                        _set_status("%s mengalahkan %s! Kill #%d, +16 XP" % [str(shadow["species"]), defeated_species, int(shadow["farm_kills"])])
                    else:
                        wild_monsters[wild_index] = wild
            elif prey_index >= 0:
                var slime_target: Vector2 = slimes[prey_index]
                destination = _shadow_hunt_slot(slime_target, i)
                if shadow["position"].distance_to(slime_target) < 1.1 and float(shadow["cooldown"]) <= 0.0:
                    shadow["cooldown"] = 1.2
                    var slime_strike_damage := int(shadow["attack"]) + PlayerProgression.shadow_attack_bonus
                    if float(shadow.get("skill_cooldown", 0.0)) <= 0.0:
                        slime_strike_damage += int(shadow.get("skill_damage", 4))
                        shadow["skill_cooldown"] = 6.0
                        _set_status("%s menggunakan %s!" % [str(shadow["species"]), str(shadow.get("skill_name", "Shadow Skill"))])
                    slime_hp[prey_index] = maxi(0, slime_hp[prey_index] - slime_strike_damage)
                    if slime_hp[prey_index] <= 0:
                        _remove_slime(prey_index)
                        shadow["xp"] = int(shadow.get("xp", 0)) + 8
                        shadow["farm_kills"] = int(shadow.get("farm_kills", 0)) + 1
                        shadows[i] = shadow
                        _level_shadow(i)
                        shadow = shadows[i]
                        _try_evolve_shadow(i)
                        shadow = shadows[i]
                        _save_shadows()
                        _grant_monster_loot()
                        _set_status("%s mendapat kill #%d: +8 XP Shadow, loot masuk inventaris." % [str(shadow["species"]), int(shadow["farm_kills"])])
        var current_position: Vector2 = shadow["position"]
        shadow["position"] = _move_shadow_with_wall_sliding(current_position, destination, delta)
        shadows[i] = shadow

func _shadow_hunt_slot(target_position: Vector2, shadow_index: int) -> Vector2:
    # Give each Shadow a stable position around the prey instead of sending
    # the entire squad to the exact same tile.
    var squad_size := maxi(shadows.size(), 1)
    var angle := TAU * float(shadow_index) / float(squad_size)
    return target_position + Vector2(cos(angle), sin(angle)) * 0.78

func _move_shadow_with_wall_sliding(current: Vector2, destination: Vector2, delta: float) -> Vector2:
    var next_position := current.move_toward(destination, 3.0 * delta)
    if _is_walkable_cell(next_position):
        return next_position

    # Slide along the blocked wall axis instead of walking through the wall.
    var horizontal_step := Vector2(next_position.x, current.y)
    var vertical_step := Vector2(current.x, next_position.y)
    var horizontal_clear := _is_walkable_cell(horizontal_step)
    var vertical_clear := _is_walkable_cell(vertical_step)

    if horizontal_clear and vertical_clear:
        return horizontal_step if horizontal_step.distance_to(destination) < vertical_step.distance_to(destination) else vertical_step
    if horizontal_clear:
        return horizontal_step
    if vertical_clear:
        return vertical_step
    return current

func _process_wild_monsters(delta: float) -> void:
    for i in range(wild_monsters.size()):
        var monster: Dictionary = wild_monsters[i]
        monster["cooldown"] = maxf(0.0, float(monster.get("cooldown", 0.0)) - delta)
        var position: Vector2 = monster["position"]
        var home: Vector2 = monster.get("home", position)
        var migration_active := float(monster.get("hunger", 0.0)) >= 65.0 and monster.has("migration_target")
        if migration_active:
            # Follow the destination leash while migrating; never pull the monster back to its old habitat.
            home = monster["migration_target"]
        var distance := position.distance_to(player_cell)
        if distance < 4.0:
            if distance > 0.85:
                position += (player_cell - position).normalized() * float(monster["speed"]) * delta
            elif float(monster["cooldown"]) <= 0.0:
                monster["cooldown"] = 1.8
                PlayerProgression.take_damage(int(monster["attack"]))
                player_hp = PlayerProgression.hp
                hit_flash = 0.18
                _set_status("%s menyerang! HP %d/%d" % [str(monster["species"]), player_hp, player_max_hp])
        elif migration_active:
            # Ecology already moves the monster toward its destination.
            pass
        elif str(monster["species"]) == "Goblin Raider":
            # Goblin raiders also hunt small slimes when prey is nearby.
            var prey_index := -1
            var prey_distance := 2.8            for slime_index in range(slimes.size()):
                var prey_range: float = position.distance_to(slimes[slime_index])
                if prey_range < prey_distance:
                    prey_distance = prey_range
                    prey_index = slime_index
            if prey_index >= 0:
                var prey_position: Vector2 = slimes[prey_index]
                if prey_distance > 0.75:
                    position += (prey_position - position).normalized() * float(monster["speed"]) * delta
                elif float(monster["cooldown"]) <= 0.0:
                    monster["cooldown"] = 2.4
                    slime_hp[prey_index] = maxi(0, int(slime_hp[prey_index]) - 3)
                    if slime_hp[prey_index] <= 0:
                        _remove_slime(prey_index)
                        monster["hp"] = mini(int(monster["max_hp"]), int(monster["hp"]) + 4)
                        _set_status("Goblin Raider memangsa Forest Slime untuk bertahan hidup.")
            else:
                var alpha_position := _wild_pack_leader_position(i)
                if alpha_position.x > -50.0 and position.distance_to(alpha_position) > 2.0:
                    position = position.move_toward(alpha_position, float(monster["speed"]) * delta * 0.7)
                else:
                    monster["wander"] = float(monster.get("wander", 0.0)) + delta
                    if float(monster["wander"]) >= 3.2:
                        monster["wander"] = 0.0
                        var drift := Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7))
                        var candidate := position + drift
                        if candidate.distance_to(home) <= 3.2:
                            position = candidate
        elif str(monster["species"]) == "Dread Wolf":
            # Wolves hunt slimes as their primary natural prey.
            var prey_index := -1
            var prey_distance := 3.8
            for slime_index in range(slimes.size()):
                var prey_range: float = position.distance_to(slimes[slime_index])
                if prey_range < prey_distance:
                    prey_distance = prey_range
                    prey_index = slime_index
            if prey_index >= 0:
                var prey_position: Vector2 = slimes[prey_index]
                if prey_distance > 0.75:
                    position += (prey_position - position).normalized() * float(monster["speed"]) * 1.15 * delta
                elif float(monster["cooldown"]) <= 0.0:
                    monster["cooldown"] = 2.1
                    slime_hp[prey_index] = maxi(0, int(slime_hp[prey_index]) - 6)
                    if slime_hp[prey_index] <= 0:
                        _remove_slime(prey_index)
                        monster["hp"] = mini(int(monster["max_hp"]), int(monster["hp"]) + 8)
                        monster["hunger"] = maxf(0.0, float(monster.get("hunger", 0.0)) - 22.0)
                        _set_status("Dread Wolf memangsa Forest Slime dan memulihkan tenaga.")
            else:
                monster["wander"] = float(monster.get("wander", 0.0)) + delta
                if float(monster["wander"]) >= 3.2:
                    monster["wander"] = 0.0
                    var drift := Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7))
                    var candidate := position + drift
                    if candidate.distance_to(home) <= 3.2:
                        position = candidate
        else:
            var leader_position := _wild_pack_leader_position(i)
            if leader_position.x > -50.0 and position.distance_to(leader_position) > 2.0:
                position = position.move_toward(leader_position, float(monster["speed"]) * delta * 0.7)
            else:
                var pack_center := Vector2.ZERO
                var pack_count := 0
                for pack_member in wild_monsters:
                    if str(pack_member.get("species", "")) == str(monster["species"]) and pack_member != monster:
                        var member_position: Vector2 = pack_member["position"]
                        if member_position.distance_to(position) <= 5.0:
                            pack_center += member_position
                            pack_count += 1
                if pack_count > 0:
                    pack_center /= float(pack_count)
                    if position.distance_to(pack_center) > 1.8:
                        position = position.move_toward(pack_center, float(monster["speed"]) * delta * 0.65)
            monster["wander"] = float(monster.get("wander", 0.0)) + delta
            if float(monster["wander"]) >= 3.2:
                monster["wander"] = 0.0
                var drift := Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7))
                var candidate := position + drift
                if candidate.distance_to(home) <= 3.2:
                    position = candidate
        if position.distance_to(home) > 4.2:
            position = position.move_toward(home, float(monster["speed"]) * delta * 1.4)
        position.x = clampf(position.x, 0.7, MAP_SIZE - 0.7)
        position.y = clampf(position.y, 0.7, MAP_SIZE - 0.7)
        monster["position"] = position
        wild_monsters[i] = monster
    _process_wild_territory_conflicts(delta)

func _process_wild_territory_conflicts(delta: float) -> void:
    # Different species contest nearby hunting grounds; migrating monsters avoid starting fights.
    var defeated: Array[int] = []
    for i in range(wild_monsters.size()):
        if defeated.has(i):
            continue
        var attacker: Dictionary = wild_monsters[i]
        if float(attacker.get("hunger", 0.0)) >= 65.0:
            continue
        var attacker_position: Vector2 = attacker["position"]
        var rival_index := -1
        var rival_distance := 2.6
        for j in range(wild_monsters.size()):
            if i == j or defeated.has(j):
                continue
            var rival: Dictionary = wild_monsters[j]
            if str(rival.get("species", "")) == str(attacker.get("species", "")):
                continue
            var distance: float = attacker_position.distance_to(rival["position"])
            if distance < rival_distance:
                rival_distance = distance
                rival_index = j
        if rival_index < 0:
            continue
        var rival: Dictionary = wild_monsters[rival_index]
        var cooldown := maxf(0.0, float(attacker.get("territory_cooldown", 0.0)) - delta)
        attacker["territory_cooldown"] = cooldown
        if rival_distance > 0.9:
            attacker_position = attacker_position.move_toward(rival["position"], float(attacker["speed"]) * delta * 0.55)
            attacker["position"] = attacker_position
        elif cooldown <= 0.0:
            attacker["territory_cooldown"] = 2.5
            var damage := maxi(2, int(float(attacker["attack"]) * 0.45))
            rival["hp"] = maxi(0, int(rival["hp"]) - damage)
            if int(rival["hp"]) <= 0:
                defeated.append(rival_index)
                _set_status("%s mengusir %s dari wilayah perburuan." % [str(attacker["species"]), str(rival["species"])])
            else:
                var retaliation := maxi(1, int(float(rival["attack"]) * 0.2))
                attacker["hp"] = maxi(0, int(attacker["hp"]) - retaliation)
                if int(attacker["hp"]) <= 0:
                    defeated.append(i)
                    _set_status("%s gugur saat mempertahankan wilayah dari %s." % [str(attacker["species"]), str(rival["species"])])
            wild_monsters[rival_index] = rival
        wild_monsters[i] = attacker
    defeated.sort()
    for k in range(defeated.size() - 1, -1, -1):
        var index: int = defeated[k]
        if index >= 0 and index < wild_monsters.size():
            var defeated_species := str(wild_monsters[index]["species"])
            wild_monsters.remove_at(index)
            _queue_wild_respawn(defeated_species)

func _process_wild_territory_dominance(delta: float) -> void:
    # Habitat control is recalculated periodically from living, settled residents.
    territory_review_timer = maxf(0.0, territory_review_timer - delta)
    if territory_review_timer > 0.0:
        return
    territory_review_timer = 8.0
    var habitats: Array[Dictionary] = [
        {"name": "Hutan Barat", "home": Vector2(2.0, 13.0)},
        {"name": "Reruntuhan Utara", "home": Vector2(17.0, 5.0)},
        {"name": "Perkemahan Timur", "home": Vector2(17.0, 16.0)},
        {"name": "Lembah Orc", "home": Vector2(2.0, 17.0)}
    ]
    for monster_index in range(wild_monsters.size()):
        var resident: Dictionary = wild_monsters[monster_index]
        resident["territory_leader"] = false
        wild_monsters[monster_index] = resident
    for habitat in habitats:
        var center: Vector2 = habitat["home"]
        var scores: Dictionary = {}
        var leader_indices: Dictionary = {}
        for i in range(wild_monsters.size()):
            var resident: Dictionary = wild_monsters[i]
            if float(resident.get("hunger", 0.0)) >= 65.0:
                continue
            var resident_home: Vector2 = resident.get("home", resident["position"])
            if resident_home.distance_to(center) > 1.0 or resident["position"].distance_to(center) > 4.5:
                continue
            var species := str(resident["species"])
            scores[species] = float(scores.get(species, 0.0)) + 10.0 + float(resident.get("hp", 0)) * 0.1
            # The strongest settled adult inherits leadership when the previous alpha dies or migrates.
            if not leader_indices.has(species) or int(resident.get("hp", 0)) > int(wild_monsters[int(leader_indices[species])].get("hp", 0)):
                leader_indices[species] = i
        var controller := ""
        var winning_score := 0.0
        for species_key in scores:
            if float(scores[species_key]) > winning_score:
                winning_score = float(scores[species_key])
                controller = str(species_key)
        var habitat_name := str(habitat["name"])
        var old_controller := str(territory_control.get(habitat_name, ""))
        # A rival must win three consecutive dominance reviews to conquer an occupied habitat.
        # This prevents a single population fluctuation from instantly changing ownership.
        if old_controller != "" and controller != "" and controller != old_controller:
            var claim: Dictionary = territory_claim_progress.get(habitat_name, {"species": controller, "wins": 0})
            if str(claim.get("species", "")) != controller:
                claim = {"species": controller, "wins": 0}
            claim["wins"] = int(claim.get("wins", 0)) + 1
            territory_claim_progress[habitat_name] = claim
            var wins := int(claim["wins"])
            if wins < 3:
                _set_status("%s menantang %s di %s! Perebutan %d/3." % [controller, old_controller, habitat_name, wins])
                controller = old_controller
            else:
                territory_claim_progress.erase(habitat_name)
                _set_status("%s menaklukkan %s dan merebut %s!" % [controller, habitat_name, old_controller])
        else:
            territory_claim_progress.erase(habitat_name)
        territory_control[habitat_name] = controller
        if controller != "" and leader_indices.has(controller):
            var leader_index := int(leader_indices[controller])
            var new_leader: Dictionary = wild_monsters[leader_index]
            new_leader["territory_leader"] = true
            if str(new_leader.get("alpha_trait", "")) == "":
                new_leader["alpha_trait"] = _wild_alpha_trait_for_species(str(new_leader.get("species", "")))
            wild_monsters[leader_index] = new_leader
        if controller != old_controller:
            if controller == "":
                _set_status("Wilayah %s kehilangan penguasaan monster." % str(habitat["name"]))
            elif old_controller == "":
                _set_status("%s mulai menguasai %s." % [controller, str(habitat["name"])])
            else:
                _set_status("%s merebut dominasi %s dari %s!" % [controller, str(habitat["name"]), old_controller])

func _wild_alpha_trait_for_species(species: String) -> String:
    match species:
        "Dread Wolf": return "Feral"
        "Skeleton": return "Ancient Bone"
        "Goblin Raider": return "Swift"
        "Orc Brute": return "Warborn"
    return "Resilient"

func _wild_trait_bonuses(trait_name: String) -> Dictionary:
    match trait_name:
        "Feral": return {"attack": 1.15, "hp": 1.0, "speed": 1.05}
        "Ancient Bone": return {"attack": 1.0, "hp": 1.15, "speed": 0.98}
        "Swift": return {"attack": 1.0, "hp": 1.0, "speed": 1.15}
        "Warborn": return {"attack": 1.10, "hp": 1.10, "speed": 0.95}
    return {"attack": 1.05, "hp": 1.05, "speed": 1.0}

func _wild_pack_leader_position(monster_index: int) -> Vector2:
    if monster_index < 0 or monster_index >= wild_monsters.size():
        return Vector2(-100.0, -100.0)
    var member: Dictionary = wild_monsters[monster_index]
    var species := str(member.get("species", ""))
    var habitat := str(member.get("habitat", ""))
    var best_index := -1
    var best_distance := 999.0
    for i in range(wild_monsters.size()):
        if i == monster_index:
            continue
        var candidate: Dictionary = wild_monsters[i]
        if str(candidate.get("species", "")) != species or str(candidate.get("habitat", "")) != habitat:
            continue
        if not bool(candidate.get("territory_leader", false)):
            continue
        var distance: float = member["position"].distance_to(candidate["position"])
        if distance < best_distance:
            best_distance = distance            best_index = i
    if best_index >= 0:
        return wild_monsters[best_index]["position"]
    return Vector2(-100.0, -100.0)

func _process_wild_ecology(delta: float) -> void:
    # Growth, hunger and lifespan regulate population naturally; there is no artificial population cap.
    for i in range(wild_monsters.size() - 1, -1, -1):
        var monster: Dictionary = wild_monsters[i]
        var species := str(monster["species"])
        var age := float(monster.get("age", 120.0)) + delta
        var maturity_age := 180.0
        var max_age := 1500.0
        match species:
            "Dread Wolf": max_age = 1800.0
            "Skeleton": max_age = 2100.0
            "Goblin Raider": max_age = 1350.0
            "Orc Brute": max_age = 1650.0
        var growth := clampf(age / maturity_age, 0.25, 1.0)
        monster["age"] = age
        monster["growth"] = growth
        monster["hunger"] = minf(100.0, float(monster.get("hunger", 10.0)) + delta * 0.32)
        var home: Vector2 = monster.get("home", _wild_home_for_species(species))
        var position: Vector2 = monster["position"]
        if age >= max_age or float(monster["hunger"]) >= 100.0:
            wild_monsters.remove_at(i)
            _queue_wild_respawn(species)
            var cause := "usia tua" if age >= max_age else "kelaparan"
            _set_status("%s mati karena %s. Habitat menunggu generasi baru." % [species, cause])
            continue
        if float(monster["hunger"]) >= 65.0:
            var destination: Dictionary = _least_crowded_wild_habitat(home)
            var target_home: Vector2 = destination["home"]
            if position.distance_to(target_home) > 0.7:
                position = position.move_toward(target_home, float(monster["speed"]) * delta * 0.8)
                monster["migration_target"] = target_home
            else:
                var migrated := position.distance_to(home) > 1.0
                home = target_home
                monster["home"] = home
                monster["habitat"] = str(destination["name"])
                monster["migration_target"] = home
                monster["hunger"] = 22.0
                monster["hp"] = mini(int(monster["max_hp"]), int(monster["hp"]) + 5)
                var event_text := "bermigrasi dan menemukan makanan" if migrated else "mencari makan"
                _set_status("%s %s di %s." % [species, event_text, str(destination["name"])])
        monster["position"] = position
        wild_monsters[i] = monster

    for species_variant in ["Dread Wolf", "Skeleton", "Goblin Raider", "Orc Brute"]:
        var species := str(species_variant)
        var cooldown := maxf(0.0, float(wild_monster_reproduction_cooldowns.get(species, 0.0)) - delta)
        wild_monster_reproduction_cooldowns[species] = cooldown
        if cooldown > 0.0:
            continue
        for i in range(wild_monsters.size()):
            var parent_a: Dictionary = wild_monsters[i]
            if str(parent_a["species"]) != species or float(parent_a.get("age", 120.0)) < 90.0 or float(parent_a.get("hunger", 0.0)) > 30.0:
                continue
            for j in range(i + 1, wild_monsters.size()):
                var parent_b: Dictionary = wild_monsters[j]
                if str(parent_b["species"]) != species or float(parent_b.get("age", 120.0)) < 90.0 or float(parent_b.get("hunger", 0.0)) > 30.0:
                    continue
                var parent_position: Vector2 = parent_a["position"]
                var other_position: Vector2 = parent_b["position"]
                if parent_position.distance_to(other_position) > 2.2:
                    continue
                var home: Vector2 = _wild_home_for_species(species)
                var stats := _wild_stats_for_species(species)
                var child_position := (parent_position + other_position) * 0.5 + Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3))
                var alpha_parent: Dictionary = parent_a if bool(parent_a.get("territory_leader", false)) else parent_b if bool(parent_b.get("territory_leader", false)) else parent_a if int(parent_a.get("attack", 0)) + int(parent_a.get("hp", 0)) >= int(parent_b.get("attack", 0)) + int(parent_b.get("hp", 0)) else parent_b
                var inherited_trait := str(alpha_parent.get("alpha_trait", alpha_parent.get("bloodline_trait", "")))
                if inherited_trait == "":
                    inherited_trait = _wild_alpha_trait_for_species(species)
                var trait_bonus := _wild_trait_bonuses(inherited_trait)
                var child_max_hp := int(float(stats["hp"]) * 0.5 * float(trait_bonus.get("hp", 1.0)))
                var child_attack := maxi(1, int(float(stats["attack"]) * 0.5 * float(trait_bonus.get("attack", 1.0))))
                var child_speed := float(stats["speed"]) * 0.75 * float(trait_bonus.get("speed", 1.0))
                var child_hp := maxi(8, child_max_hp)
                wild_monsters.append({
                    "species": species, "position": child_position, "home": home,
                    "habitat": str(stats["habitat"]), "hp": child_hp,
                    "max_hp": child_max_hp, "attack": child_attack,
                    "speed": child_speed, "cooldown": 0.0,
                    "wander": 0.0, "age": 0.0, "growth": 0.25, "hunger": 12.0,
                    "generation": maxi(int(parent_a.get("generation", 0)), int(parent_b.get("generation", 0))) + 1,
                    "bloodline_trait": inherited_trait, "inherited_from_alpha": bool(alpha_parent.get("territory_leader", false))
                })
                parent_a["hunger"] = 28.0
                parent_b["hunger"] = 28.0
                wild_monsters[i] = parent_a
                wild_monsters[j] = parent_b
                wild_monster_reproduction_cooldowns[species] = 150.0
                _set_status("Generasi baru %s lahir di %s! Generasi %d." % [species, str(stats["habitat"]), int(wild_monsters.back().get("generation", 1))])
                break
            if float(wild_monster_reproduction_cooldowns[species]) > 0.0:
                break

func _queue_wild_respawn(species: String) -> void:
    var home := _wild_home_for_species(species)
    wild_respawn_queue.append({"species": species, "home": home, "timer": randf_range(35.0, 55.0)})

func _least_crowded_wild_habitat(current_home: Vector2) -> Dictionary:
    var habitats: Array[Dictionary] = [
        {"name": "Hutan Barat", "home": Vector2(2.0, 13.0)},
        {"name": "Reruntuhan Utara", "home": Vector2(17.0, 5.0)},
        {"name": "Perkemahan Timur", "home": Vector2(17.0, 16.0)},
        {"name": "Lembah Orc", "home": Vector2(2.0, 17.0)}
    ]
    var best: Dictionary = habitats[0]
    var best_population := 2147483647
    for habitat in habitats:
        var habitat_home: Vector2 = habitat["home"]
        var population := 0
        for resident in wild_monsters:
            var resident_home: Vector2 = resident.get("home", resident["position"])
            if resident_home.distance_to(habitat_home) < 1.0:
                population += 1
        # Prefer a different region when populations are equally sparse.
        if population < best_population or (population == best_population and habitat_home.distance_to(current_home) > best["home"].distance_to(current_home)):
            best_population = population
            best = habitat
    return best

func _wild_home_for_species(species: String) -> Vector2:
    match species:
        "Dread Wolf": return Vector2(2.0, 13.0)
        "Skeleton": return Vector2(17.0, 5.0)
        "Goblin Raider": return Vector2(17.0, 16.0)
        "Orc Brute": return Vector2(2.0, 17.0)
    return Vector2(10.0, 10.0)

func _wild_stats_for_species(species: String) -> Dictionary:
    match species:
        "Dread Wolf": return {"hp": 34, "attack": 7, "speed": 0.78, "habitat": "Hutan Barat"}
        "Skeleton": return {"hp": 42, "attack": 6, "speed": 0.48, "habitat": "Reruntuhan Utara"}
        "Goblin Raider": return {"hp": 30, "attack": 8, "speed": 0.62, "habitat": "Perkemahan Timur"}
        "Orc Brute": return {"hp": 68, "attack": 11, "speed": 0.38, "habitat": "Lembah Orc"}
    return {"hp": 20, "attack": 4, "speed": 0.4, "habitat": "Liar"}

func _process_wild_respawns(delta: float) -> void:
    for i in range(wild_respawn_queue.size() - 1, -1, -1):
        var pending: Dictionary = wild_respawn_queue[i]
        pending["timer"] = float(pending["timer"]) - delta
        if float(pending["timer"]) <= 0.0:
            var species := str(pending["species"])
            var home: Vector2 = pending["home"]
            var stats := _wild_stats_for_species(species)
            var spawn := home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
            wild_monsters.append({
                "species": species, "position": spawn, "home": home,
                "habitat": str(stats["habitat"]), "hp": int(stats["hp"]),
                "max_hp": int(stats["hp"]), "attack": int(stats["attack"]),
                "speed": float(stats["speed"]), "cooldown": 0.0, "wander": 0.0,
                "age": 0.0, "growth": 0.25, "hunger": 12.0, "generation": 0
            })
            wild_respawn_queue.remove_at(i)
            _set_status("%s kembali muncul di habitat: %s." % [species, str(stats["habitat"])])
        else:
            wild_respawn_queue[i] = pending

func _nearest_wild_monster_index(from: Vector2) -> int:
    var best_distance := 7.0
    var best_index := -1
    for i in range(wild_monsters.size()):
        var distance: float = from.distance_to(wild_monsters[i]["position"])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    return best_index

func _grant_wild_loot(species: String) -> void:
    var reward_item := "wolf_pelt" if species.to_lower().contains("wolf") else "bone_shard" if species.to_lower().contains("skeleton") else "raider_token" if species.to_lower().contains("goblin") else "orc_fang"
    var gold_drop := randi_range(4, 9)
    PlayerProgression.add_gold(gold_drop)
    PlayerProgression.add_item(reward_item, 1)
    _set_status("Loot %s: +%d Gold, +1 %s" % [species, gold_drop, reward_item.replace("_", " ").capitalize()])

func _draw_wild_monster(p: Vector2, species: String, growth: float = 1.0, is_leader: bool = false) -> void:
    var bob := sin(world_time * 3.4 + p.x * 0.05) * 1.5
    var scale_factor := lerpf(0.58, 1.0, clampf(growth, 0.25, 1.0))
    var body := p + Vector2(0, bob)
    _draw_ground_ellipse(p + Vector2(0, 2), Vector2(12, 4) * scale_factor, Color("#10151a"))
    # Juveniles use a smaller silhouette while retaining their species-specific appearance.
    draw_set_transform(p, 0.0, Vector2.ONE * scale_factor)
    body = Vector2(0, bob)
    if species.to_lower().contains("wolf"):
        draw_colored_polygon(PackedVector2Array([body + Vector2(-13, -5), body + Vector2(-10, -14), body + Vector2(-5, -12), body + Vector2(0, -18), body + Vector2(7, -13), body + Vector2(13, -8), body + Vector2(10, -2), body + Vector2(-8, -2)]), Color("#59616a"))
        draw_colored_polygon(PackedVector2Array([body + Vector2(-8, -13), body + Vector2(-12, -22), body + Vector2(-3, -16)]), Color("#737b82"))
        draw_rect(Rect2(body + Vector2(5, -12), Vector2(3, 2)), Color("#e6a35b"))
    elif species.to_lower().contains("skeleton"):
        draw_rect(Rect2(body + Vector2(-6, -20), Vector2(12, 17)), Color("#b8b49e"))
        draw_rect(Rect2(body + Vector2(-5, -29), Vector2(10, 9)), Color("#d2cdb4"))
        draw_rect(Rect2(body + Vector2(-3, -26), Vector2(2, 2)), Color("#a34c55"))
        draw_rect(Rect2(body + Vector2(2, -26), Vector2(2, 2)), Color("#a34c55"))
        draw_line(body + Vector2(-5, -4), body + Vector2(-9, 3), Color("#c2bea9"), 3.0)
        draw_line(body + Vector2(5, -4), body + Vector2(9, 3), Color("#c2bea9"), 3.0)
    elif species.to_lower().contains("goblin"):
        draw_rect(Rect2(body + Vector2(-7, -17), Vector2(14, 15)), Color("#557b48"))
        draw_rect(Rect2(body + Vector2(-6, -25), Vector2(12, 9)), Color("#739b58"))
        draw_colored_polygon(PackedVector2Array([body + Vector2(-5, -24), body + Vector2(-13, -28), body + Vector2(-5, -20)]), Color("#739b58"))
        draw_rect(Rect2(body + Vector2(-4, -22), Vector2(2, 2)), Color("#f1d47a"))
        draw_rect(Rect2(body + Vector2(3, -22), Vector2(2, 2)), Color("#f1d47a"))
    else:
        draw_rect(Rect2(body + Vector2(-10, -22), Vector2(20, 20)), Color("#665044"))
        draw_rect(Rect2(body + Vector2(-8, -31), Vector2(16, 11)), Color("#80634c"))
        draw_colored_polygon(PackedVector2Array([body + Vector2(-7, -29), body + Vector2(-13, -38), body + Vector2(-3, -31)]), Color("#9b7954"))
        draw_rect(Rect2(body + Vector2(-5, -27), Vector2(3, 2)), Color("#f0a64c"))
        draw_rect(Rect2(body + Vector2(3, -27), Vector2(3, 2)), Color("#f0a64c"))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    if is_leader:
        draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -25), p + Vector2(-5, -32), p + Vector2(-1, -28), p + Vector2(2, -34), p + Vector2(5, -25)]), Color("#e6bd58"))
        draw_line(p + Vector2(-6, -24), p + Vector2(6, -24), Color("#f5df91"), 1.5)
func _nearest_slime_index(from: Vector2) -> int:
    var best_distance := 7.0
    var best_index := -1
    for i in range(slimes.size()):
        var distance := from.distance_to(slimes[i])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    return best_index
func _nearest_shadow_index(from: Vector2) -> int:
    var best_distance := 2.0
    var best_index := -1
    for i in range(shadows.size()):
        var distance: float = from.distance_to(shadows[i]["position"])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    return best_index
func _grant_monster_loot() -> void:
    var gold_drop := randi_range(2, 5)
    PlayerProgression.add_gold(gold_drop)
    PlayerProgression.add_item("slime_core", 1)
    _set_status("Loot: +%d Gold, +1 Slime Core" % gold_drop)

func _try_evolve_shadow(index: int) -> void:
    if index < 0 or index >= shadows.size():
        return
    var shadow: Dictionary = shadows[index]
    var stage := int(shadow.get("evolution_stage", 0))
    if stage >= 2:
        return
    var level := int(shadow.get("level", 1))
    var kills := int(shadow.get("farm_kills", 0))
    if stage == 0 and (level < 10 or kills < 10):
        return
    if stage == 1 and (level < 20 or kills < 50):
        return    var species := str(shadow.get("species", "Shadow")).to_lower()
    var archetype := "slime"
    if species.contains("wolf") or species.contains("warg"):
        archetype = "beast"
    elif species.contains("skeleton") or species.contains("bone"):
        archetype = "undead"
    elif species.contains("goblin") or species.contains("orc"):
        archetype = "raider"
    stage += 1
    shadow["evolution_stage"] = stage
    var evolution_names := {
        "slime": ["Abyssal Slime", "Void Slime"],
        "beast": ["Dreadfang Beast", "Fenrir Shade"],
        "undead": ["Grave Knight", "Bone Sovereign"],
        "raider": ["Shadow Marauder", "Eclipse Warlord"]
    }
    var skill_names := {
        "slime": ["Abyssal Acid", "Void Devour"],
        "beast": ["Phantom Pounce", "Fenrir Ravage"],
        "undead": ["Grave Cleave", "Soul Reaper"],
        "raider": ["Ruin Breaker", "Eclipse Crush"]
    }
    var archetype_names: Array = evolution_names[archetype]
    var archetype_skills: Array = skill_names[archetype]
    shadow["evolution_name"] = archetype_names[stage - 1]
    shadow["skill_name"] = archetype_skills[stage - 1]
    if stage == 1:
        shadow["max_hp"] = int(shadow.get("max_hp", 20)) + 40
        shadow["attack"] = int(shadow.get("attack", 5)) + 8
        shadow["skill_damage"] = int(shadow.get("skill_damage", 4)) + 8
    else:
        shadow["max_hp"] = int(shadow.get("max_hp", 20)) + 80
        shadow["attack"] = int(shadow.get("attack", 5)) + 15
        shadow["skill_damage"] = int(shadow.get("skill_damage", 4)) + 15
    shadow["hp"] = int(shadow["max_hp"])
    shadows[index] = shadow
    _save_shadows()
    _set_status("%s berevolusi menjadi %s!" % [str(shadow.get("species", "Shadow")), str(shadow["evolution_name"])])
func _level_shadow(index: int) -> void:
    if index < 0 or index >= shadows.size():
        return
    var shadow: Dictionary = shadows[index]
    var needed := int(40.0 * pow(float(shadow["level"]), 1.2))
    if int(shadow["xp"]) >= needed:
        shadow["xp"] = int(shadow["xp"]) - needed
        shadow["level"] = int(shadow["level"]) + 1
        shadow["max_hp"] = int(shadow["max_hp"]) + 8
        shadow["hp"] = shadow["max_hp"]
        shadow["attack"] = int(shadow["attack"]) + 2
        shadows[index] = shadow
        _try_evolve_shadow(index)
        _save_shadows()

func _save_shadows() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("army", "shadows", shadows)
    cfg.set_value("army", "formation", shadow_formation)
    cfg.save("user://shadowlord_shadows.cfg")

func _load_shadows() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://shadowlord_shadows.cfg") != OK:
        return
    var saved: Array = cfg.get_value("army", "shadows", [])
    for entry in saved:
        if entry is Dictionary and entry.has("species") and entry.has("position"):
            entry["cooldown"] = 0.0
            entry["farm_kills"] = int(entry.get("farm_kills", 0))
            entry["training_timer"] = float(entry.get("training_timer", 0.0))
            var saved_species := str(entry.get("species", ""))
            entry["skill_name"] = str(entry.get("skill_name", "Acid Burst" if saved_species.to_lower().contains("slime") else "Shadow Slash"))
            entry["skill_damage"] = int(entry.get("skill_damage", 4 if saved_species.to_lower().contains("slime") else 6))
            entry["skill_cooldown"] = 0.0
            entry["evolution_stage"] = int(entry.get("evolution_stage", 0))
            if entry["evolution_stage"] >= 1:
                entry["evolution_name"] = str(entry.get("evolution_name", "Greater Shadow"))
            shadows.append(entry)
    shadow_formation = str(cfg.get_value("army", "formation", "follow"))

func _draw_shadow(p: Vector2) -> void:
    draw_rect(Rect2(p + Vector2(-9, -2), Vector2(18, 8)), Color("#090b13"))
    draw_rect(Rect2(p + Vector2(-7, -19), Vector2(14, 18)), Color("#20152f"))
    draw_rect(Rect2(p + Vector2(-6, -25), Vector2(12, 8)), Color("#302044"))
    draw_rect(Rect2(p + Vector2(-4, -21), Vector2(3, 2)), Color("#a77aff"))
    draw_rect(Rect2(p + Vector2(2, -21), Vector2(3, 2)), Color("#a77aff"))
    draw_line(p + Vector2(8, -15), p + Vector2(13, -3), Color("#8757c5"), 2.0)

func _set_status(message: String) -> void:
    status_text = message
    if status_label:
        status_label.text = message

func _input(event: InputEvent) -> void:
    var view := get_viewport_rect().size
    var default_center := Vector2(clampf(view.x * 0.16, 76.0, 108.0), view.y - clampf(view.y * 0.22, 96.0, 132.0))
    if not joystick_active:
        joystick_center = default_center
    if event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed and not joystick_active and touch.position.x < view.x * 0.42 and touch.position.y > view.y * 0.52:
            joystick_active = true
            joystick_touch_index = touch.index
            joystick_center = touch.position
            joystick_vector = Vector2.ZERO
            _update_virtual_joystick(touch.position)
            get_viewport().set_input_as_handled()
        elif not touch.pressed and joystick_active and touch.index == joystick_touch_index:
            joystick_active = false
            joystick_touch_index = -1
            joystick_vector = Vector2.ZERO
            var view_size := get_viewport_rect().size
            joystick_center = Vector2(clampf(view_size.x * 0.16, 76.0, 108.0), view_size.y - clampf(view_size.y * 0.22, 96.0, 132.0))
            queue_redraw()
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and joystick_active:
        var drag := event as InputEventScreenDrag
        if drag.index == joystick_touch_index:
            _update_virtual_joystick(drag.position)
            get_viewport().set_input_as_handled()

func _update_virtual_joystick(touch_position: Vector2) -> void:
    var offset := touch_position - joystick_center
    joystick_vector = (offset / JOYSTICK_RADIUS).limit_length(1.0)
    if joystick_vector.length() < 0.16:
        joystick_vector = Vector2.ZERO
    queue_redraw()

func _draw_virtual_joystick() -> void:
    var view := get_viewport_rect().size
    if not joystick_active:
        joystick_center = Vector2(clampf(view.x * 0.16, 76.0, 108.0), view.y - clampf(view.y * 0.22, 96.0, 132.0))
    var base_color := Color(0.12, 0.10, 0.19, 0.62)
    var rim_color := Color(0.68, 0.53, 0.91, 0.72)
    draw_circle(joystick_center, JOYSTICK_RADIUS + 5.0, Color(0.02, 0.025, 0.05, 0.42))
    draw_circle(joystick_center, JOYSTICK_RADIUS, base_color)
    draw_arc(joystick_center, JOYSTICK_RADIUS, 0.0, TAU, 48, rim_color, 2.0, true)
    var knob_position := joystick_center + joystick_vector * (JOYSTICK_RADIUS * 0.62)
    draw_circle(knob_position, 25.0, Color(0.47, 0.32, 0.70, 0.88))
    draw_arc(knob_position, 25.0, 0.0, TAU, 32, Color(0.88, 0.79, 1.0, 0.9), 2.0, true)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        var key := event as InputEventKey
        if key.keycode == KEY_W: held["up"] = key.pressed
        elif key.keycode == KEY_S: held["down"] = key.pressed
        elif key.keycode == KEY_A: held["left"] = key.pressed
        elif key.keycode == KEY_D: held["right"] = key.pressed