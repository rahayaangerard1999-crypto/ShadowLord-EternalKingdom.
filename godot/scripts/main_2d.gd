extends Node2D
## Native 2D isometric action-RPG scene. Art is drawn from crisp vector textures.
const TILE_W := 76.0
const TILE_H := 38.0
const MAP_SIZE := 24
const FOOD_PATCHES := [Vector2(4, 10), Vector2(18, 8), Vector2(17, 19), Vector2(6, 19)]
const HERO_SPEED := 4.8
const HERO_TEX: Texture2D = preload("res://assets/2d/necromancer.svg")
const SUMMON_TEX: Texture2D = preload("res://assets/2d/spirit_wolf.svg")
const SLIME_TEX: Texture2D = preload("res://assets/2d/forest_slime.svg")
const GOBLIN_TEX: Texture2D = preload("res://assets/2d/ash_goblin.svg")
const WOLF_TEX: Texture2D = preload("res://assets/2d/dusk_wolf.svg")
const BOSS_TEX: Texture2D = preload("res://assets/2d/dread_king.svg")

var hero := Vector2(11.0, 11.0)
var summon := Vector2(9.8, 12.0)
var enemies: Array[Dictionary] = []
var raised_shadows: Array[Dictionary] = []
var camera_offset := Vector2.ZERO
var elapsed := 0.0
var attack_cooldown := 0.0
var attack_time := 0.0
var skill_cooldown := 0.0
var summon_attack_cooldown := 0.0
var shadow_mode := "follow"
var shadow_guard_position := Vector2(9.8, 12.0)
var class_path := "necromancer"
var awakening_unlocked := false
var hp := 100.0
var max_hp := 100.0
var mana := 80.0
var max_mana := 80.0
var level := 1
var xp := 0
var gold := 500
var kills := 0
var quest_claimed := false
var potions := 3
var crystals := 0
var boss_spawned := false
var boss_defeated := false
var loot: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var damage_texts: Array[Dictionary] = []
var hud_layer: CanvasLayer
var save_timer := 0.0
var joystick_vector := Vector2.ZERO
var joystick_touch := -1
var move_buttons: Dictionary = {}
var weapon_level := 0
var armor_level := 0
var dungeon_floor := 1
var dungeon_wave := 0
var dungeon_active := false
var paused_by_menu := false
var menu_root: Control
var menu_body: Label
var menu_title: Label
var menu_page := "status"
var party_id_input: LineEdit
var dungeon_id_input: LineEdit
var server_host_input: LineEdit
var server_port_input: LineEdit
var server_https_toggle: CheckButton
var account_email_input: LineEdit
var account_password_input: LineEdit
var account_username_input: LineEdit
var remote_dungeon_players: Dictionary = {}
var remote_dungeon_summons: Dictionary = {}
var server_inventory_text := "Login untuk memuat inventori server."
var dungeon_sync_timer := 0.0

func _release_movement_inputs() -> void:
    # Clear every movement source together: hardware actions, virtual buttons,
    # and touch joystick. This is safe to call repeatedly during pause/resume.
    for action in ["move_left", "move_right", "move_forward", "move_back"]:
        Input.action_release(action)
    joystick_vector = Vector2.ZERO
    joystick_touch = -1
    for action_key in move_buttons.keys():
        var move_button: Variant = move_buttons[action_key]
        if is_instance_valid(move_button):
            move_button.set_pressed_no_signal(false)

func _notification(what: int) -> void:
    # Android may suspend or terminate the process without a normal scene exit.
    # Persist state and clear held inputs so controls cannot remain stuck on resume.
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        _release_movement_inputs()
        _save_progress()

func _ready() -> void:
    _load_progress()
    if enemies.is_empty():
        if dungeon_active:
            # Recover an interrupted dungeon instead of advancing empty waves for free.
            _spawn_dungeon_wave()
            _save_progress()
        else:
            _make_enemies()
    _build_mobile_controls()
    if has_node("/root/NakamaAuth"):
        NakamaAuth.party_updated.connect(_on_party_updated)
        NakamaAuth.party_action_result.connect(_on_party_action_result)
        NakamaAuth.authentication_succeeded.connect(_on_authentication_succeeded)
        NakamaAuth.authentication_failed.connect(_on_authentication_failed)
        NakamaAuth.market_inventory_updated.connect(_on_market_inventory_updated)
        NakamaAuth.quests_updated.connect(_on_quests_updated)
        NakamaAuth.skill_tree_updated.connect(_on_skill_tree_updated)
        NakamaAuth.realtime_world_joined.connect(_on_realtime_world_joined)
        NakamaAuth.realtime_world_failed.connect(_on_realtime_world_failed)
        NakamaAuth.dungeon_match_joined.connect(_on_dungeon_match_joined)
        NakamaAuth.dungeon_match_failed.connect(_on_dungeon_match_failed)
        NakamaAuth.dungeon_match_presence_changed.connect(_on_dungeon_match_presence_changed)
        NakamaAuth.dungeon_match_state_received.connect(_on_dungeon_match_state_received)
    camera_offset = _iso(hero)
    get_viewport().size_changed.connect(queue_redraw)
    queue_redraw()

func _make_enemies() -> void:
    enemies = [
        {"server_id":"slime_1", "name":"Forest Slime", "kind":"slime", "pos":Vector2(14,8), "spawn_pos":Vector2(14,8), "hp":80.0, "max_hp":80.0, "speed":0.22, "damage":5.0, "attack":0.0, "respawn":0.0},
        {"server_id":"goblin_1", "name":"Ash Goblin", "kind":"goblin", "pos":Vector2(17,12), "spawn_pos":Vector2(17,12), "hp":130.0, "max_hp":130.0, "speed":0.30, "damage":8.0, "attack":0.0, "respawn":0.0},
        {"server_id":"wolf_1", "name":"Dusk Wolf", "kind":"wolf", "pos":Vector2(7,16), "spawn_pos":Vector2(7,16), "hp":110.0, "max_hp":110.0, "speed":0.38, "damage":7.0, "attack":0.0, "respawn":0.0},
        {"server_id":"slime_2", "name":"Forest Slime", "kind":"slime", "pos":Vector2(5,7), "spawn_pos":Vector2(5,7), "hp":80.0, "max_hp":80.0, "speed":0.22, "damage":5.0, "attack":0.0, "respawn":0.0},
        {"server_id":"goblin_2", "name":"Ash Goblin", "kind":"goblin", "pos":Vector2(19,18), "spawn_pos":Vector2(19,18), "hp":130.0, "max_hp":130.0, "speed":0.30, "damage":8.0, "attack":0.0, "respawn":0.0}
    ]
    if kills >= 10 and not boss_defeated:
        boss_spawned = false
        _spawn_boss()

func _build_mobile_controls() -> void:
    hud_layer = CanvasLayer.new()
    hud_layer.layer = 10
    add_child(hud_layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    hud_layer.add_child(root)
    _make_hold_button(root, "◀", Vector2(24, -105), "move_left")
    _make_hold_button(root, "▶", Vector2(132, -105), "move_right")
    _make_hold_button(root, "▲", Vector2(78, -159), "move_forward")
    _make_hold_button(root, "▼", Vector2(78, -51), "move_back")
    _make_action_button(root, "✦", Vector2(-194, -100), _cast_skill, Color("#4a9ee8"))
    _make_action_button(root, "⚔", Vector2(-104, -116), _attack, Color("#a83f55"))
    _make_action_button(root, "✚", Vector2(-194, -188), _use_potion, Color("#3d9b70"))
    _build_game_menu(root)

func _make_hold_button(parent: Control, caption: String, offset: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(52, 52)
    b.anchor_left = 0.0
    b.anchor_top = 1.0
    b.anchor_right = 0.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_top = offset.y
    b.offset_right = offset.x + 52
    b.offset_bottom = offset.y + 52
    b.add_theme_font_size_override("font_size", 22)
    b.add_theme_color_override("font_color", Color("#f5e9ca"))
    b.modulate = Color(1, 1, 1, 0.88)
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    parent.add_child(b)
    move_buttons[action] = b

func _make_action_button(parent: Control, caption: String, offset: Vector2, callback: Callable, tint: Color) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(72, 72)
    b.anchor_left = 1.0
    b.anchor_top = 1.0
    b.anchor_right = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_top = offset.y
    b.offset_right = offset.x + 72
    b.offset_bottom = offset.y + 72
    b.add_theme_font_size_override("font_size", 28)
    b.add_theme_color_override("font_color", Color("#fff0ce"))
    b.add_theme_stylebox_override("normal", _button_style(tint))
    b.add_theme_stylebox_override("hover", _button_style(tint.lightened(0.15)))
    b.add_theme_stylebox_override("pressed", _button_style(tint.darkened(0.25)))
    b.pressed.connect(callback)
    parent.add_child(b)

func _button_style(tint: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = tint.darkened(0.35)
    s.border_color = tint.lightened(0.45)
    s.set_border_width_all(2)
    s.set_corner_radius_all(36)
    s.shadow_color = Color(0, 0, 0, 0.5)
    s.shadow_size = 8
    return s

func _process(delta: float) -> void:
    if paused_by_menu:
        save_timer += delta
        if save_timer >= 12.0:
            save_timer = 0.0
            _save_progress()
        queue_redraw()
        return
    elapsed += delta
    _sync_dungeon_state(delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    attack_time = maxf(0.0, attack_time - delta)
    skill_cooldown = maxf(0.0, skill_cooldown - delta)
    summon_attack_cooldown = maxf(0.0, summon_attack_cooldown - delta)
    mana = minf(max_mana, mana + 2.5 * delta)
    var raw := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if joystick_vector.length() > raw.length():
        raw = joystick_vector
    var map_dir := Vector2(raw.x + raw.y, raw.y - raw.x)
    if map_dir.length() > 1.0:
        map_dir = map_dir.normalized()
    hero += map_dir * HERO_SPEED * delta
    hero.x = clampf(hero.x, 1.0, MAP_SIZE - 2.0)
    hero.y = clampf(hero.y, 1.0, MAP_SIZE - 2.0)
    var shadow_destination := hero + Vector2(-0.72, 0.88)
    if shadow_mode == "guard":
        shadow_destination = shadow_guard_position
    elif shadow_mode == "hunt":
        shadow_destination = _find_shadow_hunt_target()
    summon = summon.lerp(shadow_destination, clampf(delta * 4.8, 0.0, 1.0))
    for shadow_index in range(raised_shadows.size()):
        var raised: Dictionary = raised_shadows[shadow_index]
        # Scale each raised Shadow from immutable base stats. This avoids
        # compounding multipliers every frame and also upgrades older save files.
        var base_level := maxi(1, int(raised.get("base_level", raised.get("level", 1))))
        var base_damage := maxf(1.0, float(raised.get("base_damage", raised.get("damage", 9.0))))
        var base_max_hp := maxf(1.0, float(raised.get("base_max_hp", raised.get("max_hp", 40.0))))
        # Recalculate only when the player levels up, not on every rendered frame.
        if int(raised.get("scaled_player_level", -1)) != level:
            var level_gain := maxi(0, level - base_level)
            var previous_max_hp := maxf(1.0, float(raised.get("max_hp", base_max_hp)))
            var hp_ratio := clampf(float(raised.get("hp", previous_max_hp)) / previous_max_hp, 0.0, 1.0)
            raised.damage = base_damage * (1.0 + float(level_gain) * 0.035)
            raised.max_hp = base_max_hp * (1.0 + float(level_gain) * 0.025)
            raised.hp = raised.max_hp * hp_ratio
            raised.scaled_player_level = level
        raised.base_level = base_level
        raised.base_damage = base_damage
        raised.base_max_hp = base_max_hp
        raised.level = maxi(int(raised.get("level", 1)), level)
        var follower_offset := Vector2(-1.0 - float(shadow_index % 2) * 0.65, 1.15 + float(shadow_index / 2) * 0.65)
        var raised_destination := hero + follower_offset
        if shadow_mode == "guard":
            raised_destination = shadow_guard_position + follower_offset
        elif shadow_mode == "hunt":
            raised_destination = _find_shadow_hunt_target() + follower_offset * 0.35
        raised.pos = Vector2(raised.get("pos", raised_destination)).lerp(raised_destination, clampf(delta * 4.0, 0.0, 1.0))
        raised.attack = maxf(0.0, float(raised.get("attack", 0.0)) - delta)
        raised_shadows[shadow_index] = raised
    camera_offset = _iso(hero)
    _update_enemies(delta)
    _update_dungeon()
    _update_summon_combat()
    _update_raised_shadow_combat()
    _update_loot(delta)
    _update_particles(delta)
    save_timer += delta
    if save_timer >= 12.0:
        save_timer = 0.0
        _save_progress()
    queue_redraw()


func _sync_dungeon_state(delta: float) -> void:
    if not has_node("/root/NakamaAuth") or NakamaAuth.get_dungeon_match_id().is_empty():
        remote_dungeon_players.clear()
        dungeon_sync_timer = 0.0
        return
    dungeon_sync_timer += delta
    if dungeon_sync_timer < 0.10:
        return
    dungeon_sync_timer = 0.0
    NakamaAuth.send_dungeon_match_state(10, {
        "x": snappedf(hero.x, 0.01),
        "y": snappedf(hero.y, 0.01),
        "level": level
    })
    var now := Time.get_ticks_msec() / 1000.0
    for username in remote_dungeon_players.keys():
        if now - float(remote_dungeon_players[username].get("seen", now)) > 8.0:
            remote_dungeon_players.erase(username)
    for owner_id in remote_dungeon_summons.keys():
        if now - float(remote_dungeon_summons[owner_id].get("seen", now)) > 8.0:
            remote_dungeon_summons.erase(owner_id)

func _on_dungeon_match_state_received(op_code: int, data: String, sender_username: String) -> void:
    if op_code != 20 and op_code != 21 and (sender_username.is_empty() or sender_username == NakamaAuth.get_username()):
        return
    var parsed: Variant = JSON.parse_string(data)
    if not parsed is Dictionary:
        return
    if op_code == 10:
        var px := clampf(float(parsed.get("x", hero.x)), 1.0, MAP_SIZE - 2.0)
        var py := clampf(float(parsed.get("y", hero.y)), 1.0, MAP_SIZE - 2.0)
        var previous: Dictionary = remote_dungeon_players.get(sender_username, {})
        var target := Vector2(px, py)
        var current := Vector2(previous.get("pos", target))
        remote_dungeon_players[sender_username] = {
            "pos": current.lerp(target, 0.65),
            "target": target,
            "seen": Time.get_ticks_msec() / 1000.0,
            "level": clampi(int(parsed.get("level", 1)), 1, 999)
        }
    elif op_code == 20:
        _apply_authoritative_dungeon_state(parsed)
    elif op_code == 21:
        var summon_data: Variant = parsed.get("summon_spawn", parsed.get("summon_state", {}))
        if summon_data is Dictionary:
            var owner_id := str(summon_data.get("user_id", ""))
            if not owner_id.is_empty() and owner_id != NakamaAuth.get_user_id():
                var target := Vector2(
                    clampf(float(summon_data.get("x", hero.x)), 1.0, MAP_SIZE - 2.0),
                    clampf(float(summon_data.get("y", hero.y)), 1.0, MAP_SIZE - 2.0)
                )
                var previous: Dictionary = remote_dungeon_summons.get(owner_id, {})
                var current := Vector2(previous.get("pos", target))
                remote_dungeon_summons[owner_id] = {
                    "pos": current.lerp(target, 0.65),
                    "target": target,
                    "summon_id": str(summon_data.get("summon_id", "shadow")),
                    "seen": Time.get_ticks_msec() / 1000.0
                }
    elif op_code == 11 or op_code == 12:
        var px := clampf(float(parsed.get("x", hero.x)), 1.0, MAP_SIZE - 2.0)
        var py := clampf(float(parsed.get("y", hero.y)), 1.0, MAP_SIZE - 2.0)
        var effect_pos := _screen(Vector2(px, py))
        _spawn_burst(effect_pos, Color("#ffe29a") if op_code == 11 else Color("#70dfff"), 12 if op_code == 11 else 28)
        _spawn_text(effect_pos + Vector2(0, -70), "PLAYER ATTACK" if op_code == 11 else "PLAYER SKILL", Color("#d9eaff"))

func _apply_authoritative_dungeon_state(data: Dictionary) -> void:
    var correction: Variant = data.get("player_correction", {})
    if correction is Dictionary:
        var matches_user := str(correction.get("user_id", "")) == NakamaAuth.get_user_id()
        var matches_legacy_name := str(correction.get("user_id", "")).is_empty() and str(correction.get("username", "")) == NakamaAuth.get_username()
        if matches_user or matches_legacy_name:
            var corrected_position := Vector2(
                clampf(float(correction.get("x", hero.x)), 1.0, MAP_SIZE - 2.0),
                clampf(float(correction.get("y", hero.y)), 1.0, MAP_SIZE - 2.0)
            )
            if hero.distance_to(corrected_position) > 0.10:
                hero = corrected_position
                camera_offset = _iso(hero)
    var server_enemies: Variant = data.get("enemies", {})
    if not server_enemies is Dictionary:
        return
    # Reconcile every server enemy ID, not only an entirely empty local list.
    # This repairs partial/legacy saves and guarantees every authoritative target
    # has a matching local actor for rendering and target selection.
    for server_id in server_enemies.keys():
        var found_local_actor := false
        for local_enemy in enemies:
            if str(local_enemy.get("server_id", "")) == str(server_id):
                found_local_actor = true
                break
        if found_local_actor:
            continue
        var snapshot: Variant = server_enemies[server_id]
        if not snapshot is Dictionary:
            continue
        var spawn_position := Vector2(
            clampf(float(snapshot.get("x", 11.0)), 1.0, MAP_SIZE - 2.0),
            clampf(float(snapshot.get("y", 11.0)), 1.0, MAP_SIZE - 2.0)
        )
        var snapshot_max_hp := clampf(float(snapshot.get("max_hp", 80.0)), 1.0, 100000.0)
        enemies.append({
            "server_id": str(server_id),
            "name": str(snapshot.get("name", str(snapshot.get("kind", "monster")).capitalize())),
            "kind": str(snapshot.get("kind", "slime")),
            "pos": spawn_position,
            "spawn_pos": spawn_position,
            "hp": clampf(float(snapshot.get("hp", snapshot_max_hp)), 0.0, snapshot_max_hp),
            "max_hp": snapshot_max_hp,
            "speed": 0.25,
            "damage": 8.0,
            "attack": 0.0,
            "respawn": -1.0,
            "dungeon": true
        })
    for i in range(enemies.size()):
        var enemy: Dictionary = enemies[i]
        var server_id := str(enemy.get("server_id", ""))
        if server_id.is_empty():
            continue
        var server_enemy: Variant = server_enemies.get(server_id)
        if server_enemy is Dictionary:
            var old_hp := float(enemy.get("hp", 0.0))
            var authoritative_max_hp := clampf(float(server_enemy.get("max_hp", enemy.get("max_hp", 80.0))), 1.0, 100000.0)
            enemy.max_hp = authoritative_max_hp
            enemy.hp = clampf(float(server_enemy.get("hp", old_hp)), 0.0, authoritative_max_hp)
            if server_enemy.has("x") and server_enemy.has("y"):
                var authoritative_position := Vector2(
                    clampf(float(server_enemy.get("x", enemy.pos.x)), 1.0, MAP_SIZE - 2.0),
                    clampf(float(server_enemy.get("y", enemy.pos.y)), 1.0, MAP_SIZE - 2.0)
                )
                enemy.pos = authoritative_position
                enemy.spawn_pos = authoritative_position
            enemies[i] = enemy
            if enemy.hp < old_hp:
                var damage := int(round(old_hp - float(enemy.hp)))
                _spawn_text(_screen(Vector2(enemy.pos)) + Vector2(0, -52), str(damage), Color("#fff0a0"))
                _spawn_burst(_screen(Vector2(enemy.pos)), Color("#ffe29a"), 10)
            if old_hp > 0.0 and float(enemy.hp) <= 0.0:
                _spawn_text(_screen(Vector2(enemy.pos)) + Vector2(0, -76), "DEFEATED", Color("#8dffbd"))
                # Progression is credited only to the player whose validated attack
                # caused this server-side defeat; remote clients must not mint rewards.
                var hit_data: Variant = data.get("hit", {})
                if hit_data is Dictionary:
                    var killer_id := str(hit_data.get("user_id", ""))
                    var killer_name := str(hit_data.get("username", ""))
                    var is_local_killer := not killer_id.is_empty() and killer_id == NakamaAuth.get_user_id()
                    var is_legacy_local_killer := killer_id.is_empty() and not killer_name.is_empty() and killer_name == NakamaAuth.get_username()
                    if is_local_killer or is_legacy_local_killer:
                        _register_kill(Vector2(enemy.pos), str(enemy.get("kind", "")) == "boss")
                        var reward_data: Variant = hit_data.get("reward", {})
                        if reward_data is Dictionary and not reward_data.is_empty():
                            var item_name := str(reward_data.get("item", "item")).replace("_", " ").to_upper()
                            var quantity := clampi(int(reward_data.get("quantity", 0)), 0, 999)
                            var coins := clampi(int(reward_data.get("coins", 0)), 0, 1000000)
                            if quantity > 0:
                                _spawn_text(_screen(Vector2(enemy.pos)) + Vector2(0, -112),
                                    "LOOT  %s x%d" % [item_name, quantity], Color("#9dffc4"))
                            if coins > 0:
                                _spawn_text(_screen(Vector2(enemy.pos)) + Vector2(0, -140),
                                    "+%d COINS" % coins, Color("#ffd978"))

func _is_safe_zone(position: Vector2) -> bool:
    # Desa Elarion is the protected starting settlement around the central plaza.
    return position.distance_to(Vector2(11.0, 11.0)) <= 3.0

func _update_enemies(delta: float) -> void:
    var online_dungeon := has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty()
    var hero_is_safe := _is_safe_zone(hero)
    for i in range(enemies.size()):
        var e: Dictionary = enemies[i]
        if float(e.hp) <= 0.0:
            if bool(e.get("raised", false)):
                continue
            if online_dungeon or bool(e.get("dungeon", false)):
                continue
            if str(e.kind) == "boss":
                continue
            e.respawn = maxf(0.0, float(e.respawn) - delta)
            if float(e.respawn) <= 0.0:
                e.hp = e.max_hp
                e.pos = e.spawn_pos
                e.attack = 0.0
            enemies[i] = e
            continue
        if online_dungeon and e.has("server_id"):
            e.pos = Vector2(e.spawn_pos)
        var p: Vector2 = e.pos
        var distance := p.distance_to(hero)
        var enemy_is_safe := _is_safe_zone(p)
        if not online_dungeon and not enemy_is_safe:
            e.hunger = minf(100.0, float(e.get("hunger", 0.0)) + delta * 0.18)
            if float(e.hunger) >= 75.0:
                var food_target: Vector2 = FOOD_PATCHES[0]
                var food_distance := p.distance_to(food_target)
                for patch in FOOD_PATCHES:
                    var patch_distance := p.distance_to(patch)
                    if patch_distance < food_distance:
                        food_distance = patch_distance
                        food_target = patch
                if food_distance > 0.45:
                    p = p.move_toward(food_target, float(e.speed) * delta * 0.7)
                    e.pos = p
                    e.foraging = true
                    enemies[i] = e
                    continue
                else:
                    e.hunger = 15.0
                    e.foraging = false
                    # Growth stops at level 20 so long-lived monsters cannot scale forever.
                    var monster_level := int(e.get("level", 1))
                    if monster_level < 20:
                        e.level = monster_level + 1
                        e.max_hp = minf(1200.0, float(e.max_hp) * 1.05)
                        e.hp = e.max_hp
                        e.damage = minf(90.0, float(e.damage) * 1.04)
                        e.speed = minf(0.75, float(e.speed) * 1.015)
                        _spawn_text(_screen(p) + Vector2(0, -58), "MONSTER GREW  •  Lv.%d" % int(e.level), Color("#b6ef9a"))
        if not online_dungeon and not hero_is_safe and not enemy_is_safe and not bool(e.get("foraging", false)) and distance < 5.2 and distance > 1.0:
            p = p.move_toward(hero, float(e.speed) * delta)
            e.pos = p
        # Use the updated position for attack range and target selection.
        distance = p.distance_to(hero)
        e.attack = maxf(0.0, float(e.attack) - delta)
        var nearest_shadow_index := -1
        var nearest_shadow_distance := 1.25
        for shadow_index in range(raised_shadows.size()):
            var shadow_distance := p.distance_to(Vector2(raised_shadows[shadow_index].get("pos", hero)))
            if shadow_distance < nearest_shadow_distance:
                nearest_shadow_distance = shadow_distance
                nearest_shadow_index = shadow_index
        if not hero_is_safe and not enemy_is_safe and not bool(e.get("foraging", false)) and (distance < 1.25 or nearest_shadow_index >= 0) and float(e.attack) <= 0.0:
            e.attack = 1.4
            if nearest_shadow_index >= 0 and (distance >= 1.25 or nearest_shadow_distance < distance):
                var target_shadow: Dictionary = raised_shadows[nearest_shadow_index]
                var shadow_damage := maxf(1.0, float(e.damage) * 0.8)
                target_shadow.hp = maxf(0.0, float(target_shadow.get("hp", target_shadow.get("max_hp", 40.0))) - shadow_damage)
                _spawn_text(_screen(Vector2(target_shadow.get("pos", hero))) + Vector2(0, -58), "-%d" % int(round(shadow_damage)), Color("#ff8dbe"))
                if float(target_shadow.hp) <= 0.0:
                    _spawn_text(_screen(Vector2(target_shadow.get("pos", hero))), "SHADOW LOST FOREVER", Color("#ff6b8d"))
                    _release_shadow_source(target_shadow)
                    raised_shadows.remove_at(nearest_shadow_index)
                    _save_progress()
                else:
                    raised_shadows[nearest_shadow_index] = target_shadow
            else:
                var incoming_damage := maxf(1.0, float(e.damage) * (1.0 - minf(0.45, float(armor_level) * 0.045)))
                hp = maxf(0.0, hp - incoming_damage)
                _spawn_text(_screen(hero) + Vector2(0, -70), "-%d" % int(round(incoming_damage)), Color("#ff6b76"))
                _spawn_burst(_screen(hero), Color("#ff6878"), 7)
                if hp <= 0.0:
                    hp = max_hp
                    hero = Vector2(11, 11)
                    _spawn_text(_screen(hero), "RETURN TO KINGDOM", Color("#f4d58e"))
        enemies[i] = e

func _find_shadow_hunt_target() -> Vector2:
    var target := hero + Vector2(-0.72, 0.88)
    var nearest := 7.5
    for enemy in enemies:
        if float(enemy.get("hp", 0.0)) <= 0.0:
            continue
        var enemy_position := Vector2(enemy.get("pos", hero))
        if enemy_position.distance_to(hero) > 7.5:
            continue
        var distance := enemy_position.distance_to(summon)
        if distance < nearest:
            nearest = distance
            target = enemy_position
    return target

func _update_summon_combat() -> void:
    if has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty():
        return
    if summon_attack_cooldown > 0.0:
        return
    var target_index := -1
    var nearest := 3.0 if shadow_mode == "guard" else 1.9
    for i in range(enemies.size()):
        var e: Dictionary = enemies[i]
        if float(e.hp) > 0.0:
            var distance := Vector2(e.pos).distance_to(summon)
            var allowed_distance := 3.0 if shadow_mode == "guard" else 1.9
            if shadow_mode == "guard" and Vector2(e.pos).distance_to(shadow_guard_position) > 3.0:
                continue
            if shadow_mode == "follow" and Vector2(e.pos).distance_to(hero) > 4.5:
                continue
            if shadow_mode == "hunt" and Vector2(e.pos).distance_to(hero) > 7.5:
                continue
            if distance < allowed_distance and distance < nearest:
                nearest = distance
                target_index = i
    if target_index >= 0:
        var target: Dictionary = enemies[target_index]
        var shadow_damage := (12.0 + float(weapon_level) * 2.0) * (1.35 if class_path == "shadow_monarch" else 1.0)
        target.hp = maxf(0.0, float(target.hp) - shadow_damage)
        enemies[target_index] = target
        summon_attack_cooldown = 1.1
        _spawn_burst(_screen(Vector2(target.pos)) + Vector2(0,-24), Color("#65dfff"), 5)
        if float(target.hp) <= 0.0:
            target.respawn = 7.0
            enemies[target_index] = target
            _register_kill(Vector2(target.pos), str(target.kind) == "boss")

func _update_raised_shadow_combat() -> void:
    if has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty():
        return
    for shadow_index in range(raised_shadows.size()):
        var raised: Dictionary = raised_shadows[shadow_index]
        if float(raised.get("attack", 0.0)) > 0.0:
            continue
        var target_index := -1
        var nearest := 2.1
        for enemy_index in range(enemies.size()):
            var enemy: Dictionary = enemies[enemy_index]
            if float(enemy.get("hp", 0.0)) <= 0.0:
                continue
            var enemy_position := Vector2(enemy.get("pos", hero))
            var distance := enemy_position.distance_to(Vector2(raised.get("pos", hero)))
            if shadow_mode == "guard" and enemy_position.distance_to(shadow_guard_position) > 3.5:
                continue
            if shadow_mode == "follow" and enemy_position.distance_to(hero) > 4.5:
                continue
            if shadow_mode == "hunt" and enemy_position.distance_to(hero) > 7.5:
                continue
            if distance < nearest:
                nearest = distance
                target_index = enemy_index
        if target_index >= 0:
            var target: Dictionary = enemies[target_index]
            var damage := float(raised.get("damage", 9.0)) * (1.35 if class_path == "shadow_monarch" else 1.0)
            target.hp = maxf(0.0, float(target.hp) - damage)
            enemies[target_index] = target
            raised.attack = 1.25
            _spawn_burst(_screen(Vector2(target.pos)) + Vector2(0, -20), Color("#83dfff"), 4)
            if float(target.hp) <= 0.0:
                target.respawn = 7.0
                enemies[target_index] = target
                _register_kill(Vector2(target.pos), str(target.kind) == "boss")
        raised_shadows[shadow_index] = raised

func _raise_nearby_shadow() -> void:
    if raised_shadows.size() >= 3:
        menu_body.text = "Shadow Army sudah mencapai batas 3 monster tambahan."
        return
    if mana < 20.0:
        menu_body.text = "Mana tidak cukup. Membutuhkan 20 mana untuk membangkitkan Shadow."
        return
    var target_index := -1
    var nearest := 3.0
    for i in range(enemies.size()):
        var enemy: Dictionary = enemies[i]
        if float(enemy.get("hp", 0.0)) > 0.0 or str(enemy.get("kind", "")) == "boss" or bool(enemy.get("raised", false)):
            continue
        if float(enemy.get("respawn", 0.0)) <= 0.0:
            continue
        var distance := Vector2(enemy.get("pos", hero)).distance_to(hero)
        if distance < nearest:
            nearest = distance
            target_index = i
    if target_index < 0:
        menu_body.text = "Tidak ada monster yang baru dikalahkan di dekatmu. Kalahkan monster biasa terlebih dahulu."
        return
    var corpse: Dictionary = enemies[target_index]
    mana -= 20.0
    corpse.raised = true
    corpse.respawn = -1.0
    enemies[target_index] = corpse
    raised_shadows.append({
        "name": str(corpse.get("name", "Shadow")),
        "kind": str(corpse.get("kind", "wolf")),
        "pos": Vector2(corpse.get("pos", hero)),
        "damage": maxf(6.0, float(corpse.get("damage", 8.0)) * 1.15 + float(level) * 0.35),
        "base_damage": maxf(6.0, float(corpse.get("damage", 8.0)) * 1.15 + float(level) * 0.35),
        "max_hp": maxf(40.0, float(corpse.get("max_hp", 80.0)) * 0.65),
        "base_max_hp": maxf(40.0, float(corpse.get("max_hp", 80.0)) * 0.65),
        "hp": maxf(40.0, float(corpse.get("max_hp", 80.0)) * 0.65),
        "speed": maxf(0.18, float(corpse.get("speed", 0.25))),
        "attack": 0.4,
        "level": maxi(1, int(corpse.get("level", 1))),
        "base_level": level,
        "source_enemy_id": str(corpse.get("server_id", ""))
    })
    _spawn_text(_screen(Vector2(corpse.pos)) + Vector2(0, -76), "ARISE: " + str(corpse.name).to_upper(), Color("#b58aff"))
    _spawn_burst(_screen(Vector2(corpse.pos)), Color("#9b62e8"), 36)
    _save_progress()
    _show_menu("shadow")

func _release_shadow_source(raised: Dictionary) -> void:
    var source_id := str(raised.get("source_enemy_id", ""))
    for enemy_index in range(enemies.size()):
        var enemy: Dictionary = enemies[enemy_index]
        var exact_match := not source_id.is_empty() and str(enemy.get("server_id", "")) == source_id
        var legacy_match := source_id.is_empty() and bool(enemy.get("raised", false)) and str(enemy.get("name", "")) == str(raised.get("name", "")) and str(enemy.get("kind", "")) == str(raised.get("kind", ""))
        if exact_match or legacy_match:
            enemy.raised = false
            enemy.respawn = 7.0
            enemy.hp = 0.0
            enemy.attack = 0.0
            enemies[enemy_index] = enemy
            return

func _dismiss_shadow_army() -> void:
    if raised_shadows.is_empty():
        menu_body.text = "Belum ada Shadow yang dibangkitkan."
        return
    # Dismissed Shadows return their captured monsters to the respawn cycle.
    for raised in raised_shadows:
        _release_shadow_source(raised)
    raised_shadows.clear()
    _save_progress()
    _show_menu("shadow")

func _update_particles(delta: float) -> void:
    for i in range(particles.size() - 1, -1, -1):
        var p: Dictionary = particles[i]
        p.life = float(p.life) - delta
        p.pos = Vector2(p.pos) + Vector2(p.velocity) * delta
        p.velocity = Vector2(p.velocity) * 0.96
        particles[i] = p
        if float(p.life) <= 0.0:
            particles.remove_at(i)
    for i in range(damage_texts.size() - 1, -1, -1):
        var d: Dictionary = damage_texts[i]
        d.life = float(d.life) - delta
        d.pos = Vector2(d.pos) + Vector2(0, -32 * delta)
        damage_texts[i] = d
        if float(d.life) <= 0.0:
            damage_texts.remove_at(i)

func _send_dungeon_combat_intent(action: String, range_limit: float) -> void:
    if not has_node("/root/NakamaAuth") or NakamaAuth.get_dungeon_match_id().is_empty():
        return
    var nearest_id := ""
    var nearest_distance := range_limit
    for enemy in enemies:
        if float(enemy.get("hp", 0.0)) <= 0.0:
            continue
        var distance := Vector2(enemy.get("pos", hero)).distance_to(hero)
        var server_id := str(enemy.get("server_id", ""))
        if not server_id.is_empty() and distance <= nearest_distance:
            nearest_distance = distance
            nearest_id = server_id
    if nearest_id.is_empty():
        _spawn_text(_screen(hero) + Vector2(0, -70), "NO TARGET IN RANGE", Color("#ffcf8a"))
        return
    NakamaAuth.send_dungeon_match_state(13, {"action": action, "enemy_id": nearest_id})

func _attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.42
    attack_time = 0.28
    if has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty():
        _send_dungeon_combat_intent("attack", 2.6)
        if has_node("/root/AudioManager"):
            AudioManager.play_combat()
        return
    if has_node("/root/AudioManager"):
        AudioManager.play_combat()
    var hit := false
    for i in range(enemies.size()):
        var e: Dictionary = enemies[i]
        if float(e.hp) > 0.0 and Vector2(e.pos).distance_to(hero) < 2.25:
            var hit_damage := 42.0 + float(weapon_level) * 9.0
            e.hp = maxf(0.0, float(e.hp) - hit_damage)
            enemies[i] = e
            var hit_pos := _screen(Vector2(e.pos)) + Vector2(0, -52)
            _spawn_text(hit_pos, str(int(hit_damage)), Color("#fff0a0"))
            _spawn_burst(_screen(Vector2(e.pos)), Color("#ffe29a"), 12)
            hit = true
            if float(e.hp) <= 0.0:
                e.respawn = 7.0
                enemies[i] = e
                _register_kill(Vector2(e.pos), str(e.kind) == "boss")
    if not hit:
        _spawn_burst(_screen(hero) + Vector2(34, -30), Color("#dceaff"), 5)
    _save_progress()

func _cast_skill() -> void:
    if skill_cooldown > 0.0 or mana < 25.0:
        return
    skill_cooldown = 5.0
    mana -= 25.0
    if has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty():
        _send_dungeon_combat_intent("skill", 4.0)
        if has_node("/root/AudioManager"):
            AudioManager.play_success()
        _spawn_burst(_screen(hero), Color("#70dfff"), 34)
        return
    if has_node("/root/AudioManager"):
        AudioManager.play_success()
    _spawn_burst(_screen(hero), Color("#70dfff"), 34)
    for i in range(enemies.size()):
        var e: Dictionary = enemies[i]
        if float(e.hp) > 0.0 and Vector2(e.pos).distance_to(hero) < 3.6:
            var skill_damage := (65.0 + float(weapon_level) * 14.0) * (1.35 if class_path == "plague_necromancer" else 1.0)
            e.hp = maxf(0.0, float(e.hp) - skill_damage)
            enemies[i] = e
            _spawn_text(_screen(Vector2(e.pos)) + Vector2(0, -60), str(int(skill_damage)), Color("#9ceeff"))
            if float(e.hp) <= 0.0:
                e.respawn = 7.0
                enemies[i] = e
                _register_kill(Vector2(e.pos), str(e.kind) == "boss")
    _save_progress()

func _register_kill(world_pos: Vector2, is_boss: bool = false) -> void:
    kills += 1
    xp += 35 if not is_boss else 500
    # Direct kill reward and collectible coin are two distinct rewards.
    # Keep both so the economy does not silently lose its original payout.
    gold += 18 if not is_boss else 750
    _spawn_text(_screen(world_pos) + Vector2(0, -72), "+XP  •  +GOLD  •  BONUS COIN", Color("#8dffbd"))
    _spawn_loot(world_pos, "coin", 12 if not is_boss else 100)
    if not is_boss and kills % 4 == 0:
        _spawn_loot(world_pos + Vector2(0.25, 0.15), "potion", 1)
    if is_boss:
        boss_defeated = true
        _spawn_loot(world_pos + Vector2(0.35, 0.0), "crystal", 3)
        _spawn_text(_screen(hero) + Vector2(0, -112), "DREAD KING DEFEATED!", Color("#ffe28b"))
        _spawn_burst(_screen(hero), Color("#bd7cff"), 70)
    _check_level_up()
    if not quest_claimed and kills >= 10:
        # The world-boss unlock belongs to the persistent overworld, not a
        # temporary multiplayer dungeon instance with a separate server roster.
        if not (has_node("/root/NakamaAuth") and not NakamaAuth.get_dungeon_match_id().is_empty()):
            quest_claimed = true
            _spawn_text(_screen(hero) + Vector2(0, -112), "HUNT TRIAL COMPLETE • BOSS UNSEALED", Color("#ffe28b"))
            _spawn_burst(_screen(hero), Color("#ffd66e"), 42)
            if not boss_spawned and not boss_defeated:
                _spawn_boss()
    _save_progress()

func _spawn_boss() -> void:
    if boss_spawned or boss_defeated:
        return
    boss_spawned = true
    enemies.append({"name":"DREAD KING", "kind":"boss", "pos":Vector2(12,4), "spawn_pos":Vector2(12,4), "hp":1100.0, "max_hp":1100.0, "speed":0.25, "damage":16.0, "attack":1.0, "respawn":-1.0})
    _spawn_text(_screen(Vector2(12,4)) + Vector2(0,-100), "THE DREAD KING AWAKENS", Color("#e1a2ff"))
    _spawn_burst(_screen(Vector2(12,4)), Color("#a65bdb"), 50)

func _spawn_loot(world_pos: Vector2, kind: String, amount: int) -> void:
    loot.append({"pos":world_pos, "kind":kind, "amount":amount, "life":35.0, "phase":randf()*TAU})

func _update_loot(delta: float) -> void:
    for i in range(loot.size()-1,-1,-1):
        var drop: Dictionary = loot[i]
        drop.life = float(drop.life) - delta
        drop.phase = float(drop.phase) + delta * 3.0
        if Vector2(drop.pos).distance_to(hero) < 0.9:
            match str(drop.kind):
                "coin":
                    gold += int(drop.amount)
                    _spawn_text(_screen(hero) + Vector2(0,-55), "+%d GOLD" % int(drop.amount), Color("#ffdc7c"))
                "potion":
                    potions += int(drop.amount)
                    _spawn_text(_screen(hero) + Vector2(0,-55), "+1 POTION", Color("#8df0b3"))
                "crystal":
                    crystals += int(drop.amount)
                    _spawn_text(_screen(hero) + Vector2(0,-55), "+%d SHADOW CRYSTAL" % int(drop.amount), Color("#d9a0ff"))
            loot.remove_at(i)
            _save_progress()
        elif float(drop.life) <= 0.0:
            loot.remove_at(i)
        else:
            loot[i] = drop

func _use_potion() -> void:
    if potions <= 0 or hp >= max_hp:
        return
    potions -= 1
    hp = minf(max_hp, hp + max_hp * 0.45)
    _spawn_text(_screen(hero) + Vector2(0,-78), "POTION +HP", Color("#8df0b3"))
    _spawn_burst(_screen(hero), Color("#72e6a3"), 18)
    _save_progress()

func _check_level_up() -> void:
    while xp >= level * 120:
        xp -= level * 120
        level += 1
        max_hp += 12.0
        max_mana += 6.0
        hp = max_hp
        mana = max_mana
        _spawn_text(_screen(hero) + Vector2(0, -90), "LEVEL UP!", Color("#ffe7a1"))
        _spawn_burst(_screen(hero), Color("#ffd66e"), 28)
        if level >= 10 and not awakening_unlocked:
            awakening_unlocked = true
            max_hp += 60.0
            max_mana += 40.0
            hp = max_hp
            mana = max_mana
            _spawn_text(_screen(hero) + Vector2(0, -118), "NECROMANCER AWAKENED!", Color("#d7a3ff"))
            _spawn_burst(_screen(hero), Color("#b56cff"), 56)

func _spawn_burst(at: Vector2, tint: Color, count: int) -> void:
    for i in range(count):
        var angle := TAU * float(i) / float(count) + randf_range(-0.18, 0.18)
        var speed := randf_range(28.0, 115.0)
        particles.append({"pos":at, "velocity":Vector2(cos(angle), sin(angle)) * speed, "life":randf_range(0.22, 0.65), "max_life":0.65, "color":tint, "size":randf_range(2.0, 5.5)})

func _spawn_text(at: Vector2, value: String, tint: Color) -> void:
    damage_texts.append({"pos":at, "text":value, "color":tint, "life":1.0})

func _iso(p: Vector2) -> Vector2:
    return Vector2((p.x - p.y) * TILE_W * 0.5, (p.x + p.y) * TILE_H * 0.5)

func _screen(p: Vector2) -> Vector2:
    return get_viewport_rect().size * 0.5 + _iso(p) - camera_offset

func _draw() -> void:
    var view := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, view), Color("#0b1420"))
    _draw_world()
    _draw_actors()
    _draw_effects()
    _draw_hud(view)

func _draw_world() -> void:
    for y in range(MAP_SIZE):
        for x in range(MAP_SIZE):
            var c := _screen(Vector2(x, y))
            var tile := PackedVector2Array([c+Vector2(0,-TILE_H/2),c+Vector2(TILE_W/2,0),c+Vector2(0,TILE_H/2),c+Vector2(-TILE_W/2,0)])
            var path := absf(float(x-y)) <= 1.0 or (x > 8 and x < 14 and absf(float(y-12)) <= 1.0)
            var grass_a := Color("#244d3c") if (x+y)%2==0 else Color("#2a5841")
            var grass_b := Color("#665a48") if (x+y)%2==0 else Color("#75634b")
            draw_colored_polygon(tile, grass_b if path else grass_a)
            draw_polyline(PackedVector2Array([tile[0],tile[1],tile[2],tile[3],tile[0]]), Color("#9db18a",0.20), 1.0)
            if not path and (x*13+y*7)%17==0:
                draw_line(c+Vector2(-8,2),c+Vector2(-3,-3),Color("#a6bd70",0.65),2.0)
                draw_circle(c+Vector2(8,-3),2.0,Color("#e0c878",0.75))
            if path and (x+y)%4==0:
                draw_line(c+Vector2(-12,0),c+Vector2(7,2),Color("#a99470",0.45),1.5)
    _draw_river_edge()
    _draw_building(_screen(Vector2(11,7)))
    for tree in [Vector2(3,4),Vector2(5,3),Vector2(18,4),Vector2(20,6),Vector2(3,18),Vector2(5,20),Vector2(19,19),Vector2(21,17),Vector2(8,3),Vector2(16,21)]:
        _draw_tree(_screen(tree), int(tree.x+tree.y))
    _draw_lantern(_screen(Vector2(9,8)))
    _draw_lantern(_screen(Vector2(14,8)))

func _draw_river_edge() -> void:
    var p := _screen(Vector2(2,14))
    draw_line(p, p+Vector2(220,110), Color("#163e5a"), 18.0)
    draw_line(p, p+Vector2(220,110), Color("#3181a0",0.7), 9.0)
    for i in range(7):
        var q := p+Vector2(i*29.0, i*14.5)+Vector2(0,-5)
        draw_line(q,q+Vector2(16,3),Color("#9ce6eb",0.55),2.0)

func _draw_actors() -> void:
    var actors: Array[Dictionary] = [{"pos":summon,"kind":"summon"},{"pos":hero,"kind":"hero"}]
    for username in remote_dungeon_players.keys():
        var remote: Dictionary = remote_dungeon_players[username]
        actors.append({"pos": remote.get("pos", Vector2.ZERO), "kind": "remote_player", "username": str(username), "level": int(remote.get("level", 1))})
    for owner_id in remote_dungeon_summons.keys():
        var remote_summon: Dictionary = remote_dungeon_summons[owner_id]
        actors.append({"pos": remote_summon.get("pos", Vector2.ZERO), "kind": "remote_summon", "owner_id": str(owner_id), "summon_id": str(remote_summon.get("summon_id", "shadow"))})
    for i in range(enemies.size()):
        if float(enemies[i].hp)>0.0:
            actors.append({"pos":enemies[i].pos,"kind":"enemy","index":i})
    for i in range(loot.size()):
        actors.append({"pos":loot[i].pos,"kind":"loot","index":i})
    for i in range(raised_shadows.size()):
        actors.append({"pos": raised_shadows[i].get("pos", hero), "kind": "raised_shadow", "index": i})
    actors.sort_custom(func(a: Dictionary,b: Dictionary): return float(a.pos.x+a.pos.y)<float(b.pos.x+b.pos.y))
    for actor in actors:
        var p := _screen(Vector2(actor.pos))
        if actor.kind=="hero":
            _draw_sprite_shadow(p, HERO_TEX, Vector2(116,145), 1.0)
            if attack_time > 0.0:
                draw_arc(p + Vector2(25,-52), 48.0, -1.05, 1.05, 18, Color("#fff0b2", clampf(attack_time / 0.28, 0.0, 1.0)), 5.0)
        elif actor.kind=="summon":
            _draw_summon(p)
        elif actor.kind=="raised_shadow":
            _draw_raised_shadow(p, raised_shadows[int(actor.index)])
        elif actor.kind=="remote_player":
            _draw_remote_player(p, str(actor.username), int(actor.level))
        elif actor.kind=="remote_summon":
            _draw_remote_summon(p, str(actor.owner_id), str(actor.summon_id))
        elif actor.kind=="loot":
            _draw_loot(p, loot[int(actor.index)])
        else:
            _draw_enemy(p,enemies[int(actor.index)])

func _draw_ellipse(center: Vector2, radii: Vector2, tint: Color) -> void:
    # Godot 4 CanvasItem has draw_circle(); scale a unit circle to form an ellipse.
    # Scale a unit circle for an ellipse and always restore the canvas transform.
    draw_set_transform(center, 0.0, radii)
    draw_circle(Vector2.ZERO, 1.0, tint)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_sprite_shadow(p: Vector2, tex: Texture2D, size: Vector2, scale: float) -> void:
    _draw_ellipse(p+Vector2(0,12),Vector2(size.x*0.31,10),Color(0,0,0,0.42))
    var bob := sin(elapsed*5.0)*2.2
    draw_texture_rect(tex,Rect2(p+Vector2(-size.x*0.5,-size.y+bob),size),false)

func _draw_remote_summon(p: Vector2, owner_id: String, summon_id: String) -> void:
    var pulse := 1.0 + sin(elapsed * 4.0) * 0.045
    draw_circle(p + Vector2(0, 2), 34.0 * pulse, Color("#a56cff", 0.16))
    _draw_ellipse(p + Vector2(0, 10), Vector2(28, 8), Color(0, 0, 0, 0.38))
    draw_texture_rect(SUMMON_TEX, Rect2(p + Vector2(-58, -104), Vector2(116, 116) * pulse), false, Color("#c8a4ff"))
    draw_string(ThemeDB.fallback_font, p + Vector2(-64, -108), "SHADOW • " + summon_id.left(18), HORIZONTAL_ALIGNMENT_CENTER, 128, 8, Color("#d9c0ff"))

func _draw_remote_player(p: Vector2, username: String, remote_level: int) -> void:
    draw_circle(p + Vector2(0, -48), 38.0, Color("#58b9ff", 0.12))
    _draw_sprite_shadow(p, HERO_TEX, Vector2(108, 136), 1.0)
    draw_string(ThemeDB.fallback_font, p + Vector2(0, -104), "%s  Lv.%d" % [username, remote_level], HORIZONTAL_ALIGNMENT_CENTER, 190, 11, Color("#a9dcff"))

func _draw_summon(p: Vector2) -> void:
    var pulse := 1.0+sin(elapsed*4.0)*0.035
    draw_circle(p+Vector2(0,2),30*pulse,Color("#53cfff",0.10))
    _draw_ellipse(p+Vector2(0,10),Vector2(27,8),Color(0,0,0,0.38))
    draw_texture_rect(SUMMON_TEX,Rect2(p+Vector2(-62,-112),Vector2(124,124)*pulse),false)

func _draw_raised_shadow(p: Vector2, raised: Dictionary) -> void:
    var tint := Color("#8be5ff")
    var texture: Texture2D = WOLF_TEX
    var size := Vector2(108, 88)
    match str(raised.get("kind", "wolf")):
        "goblin":
            tint = Color("#b6ef9a")
            texture = GOBLIN_TEX
            size = Vector2(96, 112)
        "slime":
            tint = Color("#80e7c1")
            texture = SLIME_TEX
            size = Vector2(88, 80)
        "wolf":
            tint = Color("#8be5ff")
            texture = WOLF_TEX
            size = Vector2(112, 88)
    draw_circle(p, 32.0 + sin(elapsed * 4.0) * 2.0, Color("#9b62e8", 0.16))
    _draw_ellipse(p + Vector2(0, 10), Vector2(size.x * 0.28, 8), Color(0, 0, 0, 0.36))
    draw_texture_rect(texture, Rect2(p + Vector2(-size.x * 0.5, -size.y), size), false, tint)
    var hp_ratio := clampf(float(raised.get("hp", raised.get("max_hp", 40.0))) / maxf(1.0, float(raised.get("max_hp", 40.0))), 0.0, 1.0)
    draw_rect(Rect2(p + Vector2(-26, -size.y - 12), Vector2(52, 4)), Color("#261b31"), true, 2.0)
    draw_rect(Rect2(p + Vector2(-26, -size.y - 12), Vector2(52 * hp_ratio, 4)), Color("#78d8ef"), true, 2.0)
    draw_string(ThemeDB.fallback_font, p + Vector2(-48, -size.y - 17), "SHADOW " + str(raised.get("name", "Monster")), HORIZONTAL_ALIGNMENT_CENTER, 96, 8, Color("#d7baff"))

func _draw_enemy(p: Vector2, e: Dictionary) -> void:
    var tex: Texture2D = SLIME_TEX
    var size := Vector2(92,84)
    match str(e.kind):
        "goblin":
            tex=GOBLIN_TEX
            size=Vector2(104,120)
        "wolf":
            tex=WOLF_TEX
            size=Vector2(122,96)
        "boss", "dungeon_elite":
            tex=BOSS_TEX
            size=Vector2(166,186)
    var bob := sin(elapsed*4.0+float(e.pos.x))*2.0
    _draw_ellipse(p+Vector2(0,8),Vector2(size.x*0.31,8),Color(0,0,0,0.4))
    var boss_tint := Color("#d8a4ff") if str(e.kind) == "boss" or str(e.kind) == "dungeon_elite" else Color.WHITE
    if str(e.kind) == "boss" or str(e.kind) == "dungeon_elite":
        draw_circle(p+Vector2(0,-78),92.0+sin(elapsed*3.0)*5.0,Color("#9c4bd4",0.13))
    draw_texture_rect(tex,Rect2(p+Vector2(-size.x*0.5,-size.y+bob),size),false,boss_tint)
    var ratio := clampf(float(e.hp)/float(e.max_hp),0.0,1.0)
    var bar_width := 92.0 if str(e.kind) == "boss" or str(e.kind) == "dungeon_elite" else 62.0
    draw_rect(Rect2(p+Vector2(-bar_width*0.5,-size.y-10),Vector2(bar_width,7)),Color("#251b28"),true,3.0)
    draw_rect(Rect2(p+Vector2(-bar_width*0.5,-size.y-10),Vector2(bar_width*ratio,7)),Color("#b85ce6") if str(e.kind) == "boss" else Color("#e65c69"),true,3.0)
    draw_string(ThemeDB.fallback_font,p+Vector2(-54,-size.y-16),str(e.name),HORIZONTAL_ALIGNMENT_CENTER,108,10,Color("#f2e8d3"))

func _draw_loot(p: Vector2, drop: Dictionary) -> void:
    var bob := sin(float(drop.phase))*4.0
    match str(drop.kind):
        "coin":
            draw_circle(p+Vector2(0,bob),9,Color("#f6c95f"))
            draw_circle(p+Vector2(0,bob),5,Color("#fff0a4"))
        "potion":
            draw_rect(Rect2(p+Vector2(-5,-10+bob),Vector2(10,16)),Color("#e75c83"),true,3.0)
            draw_rect(Rect2(p+Vector2(-3,-14+bob),Vector2(6,5)),Color("#e8d6b5"),true,1.0)
        "crystal":
            draw_colored_polygon(PackedVector2Array([p+Vector2(0,-16+bob),p+Vector2(10,-3+bob),p+Vector2(0,12+bob),p+Vector2(-10,-3+bob)]),Color("#bd80ff"))
            draw_line(p+Vector2(0,-12+bob),p+Vector2(0,8+bob),Color("#f1dfff"),2.0)

func _draw_tree(p: Vector2, seed: int) -> void:
    var scale := 0.82+float(seed%4)*0.10
    _draw_ellipse(p+Vector2(0,10),Vector2(28,9)*scale,Color(0,0,0,0.32))
    draw_rect(Rect2(p+Vector2(-6,-42)*scale,Vector2(12,48)*scale),Color("#60442f"))
    draw_circle(p+Vector2(0,-54)*scale,27*scale,Color("#153d34"))
    draw_circle(p+Vector2(-15,-42)*scale,20*scale,Color("#20553c"))
    draw_circle(p+Vector2(15,-42)*scale,19*scale,Color("#2c6847"))
    draw_circle(p+Vector2(-3,-67)*scale,15*scale,Color("#397b4e"))
    draw_circle(p+Vector2(-9,-73)*scale,5*scale,Color("#77a65c",0.55))

func _draw_building(p: Vector2) -> void:
    draw_colored_polygon(PackedVector2Array([p+Vector2(-75,-8),p+Vector2(0,-49),p+Vector2(76,-8),p+Vector2(0,34)]),Color("#69523e"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-57,-8),p+Vector2(-57,-76),p+Vector2(0,-108),p+Vector2(0,-40)]),Color("#b79a70"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(0,-40),p+Vector2(0,-108),p+Vector2(58,-76),p+Vector2(58,-8)]),Color("#8b7153"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-68,-78),p+Vector2(0,-123),p+Vector2(68,-78),p+Vector2(0,-39)]),Color("#563447"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-68,-78),p+Vector2(0,-123),p+Vector2(0,-108),p+Vector2(-55,-70)]),Color("#9c5b61"))
    draw_rect(Rect2(p+Vector2(-13,-46),Vector2(26,39)),Color("#382a2b"))
    draw_rect(Rect2(p+Vector2(-8,-39),Vector2(16,31)),Color("#a66c40"))
    draw_circle(p+Vector2(0,-89),5,Color("#ffca70",0.85))

func _draw_lantern(p: Vector2) -> void:
    draw_line(p+Vector2(0,-2),p+Vector2(0,-44),Color("#61462e"),4.0)
    draw_circle(p+Vector2(0,-49),13,Color("#ffbd62",0.12))
    draw_circle(p+Vector2(0,-49),6,Color("#ffe4a1"))
    draw_line(p+Vector2(-10,-60),p+Vector2(10,-60),Color("#a77b42"),3.0)

func _draw_effects() -> void:
    for p in particles:
        var alpha := clampf(float(p.life)/float(p.max_life),0.0,1.0)
        var particle_color := Color(p.color).lerp(Color.WHITE,0.2)
        particle_color.a = alpha
        draw_circle(Vector2(p.pos),float(p.size)*alpha,particle_color)
    for d in damage_texts:
        var alpha := clampf(float(d.life),0.0,1.0)
        draw_string(ThemeDB.fallback_font,Vector2(d.pos),str(d.text),HORIZONTAL_ALIGNMENT_CENTER,-1,16,Color(Color(d.color).r, Color(d.color).g, Color(d.color).b, alpha))

func _draw_hud(view: Vector2) -> void:
    var panel_w := minf(300.0,view.x*0.48)
    draw_rect(Rect2(14,14,panel_w,100),Color("#101b2b",0.94),true,13.0)
    draw_rect(Rect2(14,14,panel_w,100),Color("#b99153"),false,2.0)
    draw_string(ThemeDB.fallback_font,Vector2(28,39),"SHADOW LORD",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f5d99a"))
    var zone_label := "DESA ELARION  •  SAFE ZONE" if _is_safe_zone(hero) else "WILDERNESS  •  DANGER"
    draw_string(ThemeDB.fallback_font,Vector2(view.x * 0.5 - 95, 20),zone_label,HORIZONTAL_ALIGNMENT_CENTER,190,10,Color("#9ee3b6") if _is_safe_zone(hero) else Color("#ffad86"))
    draw_string(ThemeDB.fallback_font,Vector2(28,58),"ETERNAL KINGDOM  •  LV.%d" % [level],HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c7d3e0"))
    _draw_bar(Vector2(28,68),panel_w-54,9,hp/max_hp,Color("#e45468"))
    _draw_bar(Vector2(28,82),panel_w-54,6,mana/max_mana,Color("#4aaee8"))
    draw_string(ThemeDB.fallback_font,Vector2(28,105),"✦ %d   ☠ %d   ◆ %d   ✚ %d" % [gold, kills, crystals, potions],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#f2d47e"))
    var quest_w := minf(220.0,view.x*0.34)
    var qx := view.x-quest_w-14
    draw_rect(Rect2(qx,14,quest_w,66),Color("#101b2b",0.90),true,11.0)
    draw_rect(Rect2(qx,14,quest_w,66),Color("#7b8b9e",0.8),false,1.0)
    draw_string(ThemeDB.fallback_font,Vector2(qx+12,36),"CURRENT HUNT",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#e9cf91"))
    draw_string(ThemeDB.fallback_font,Vector2(qx+12,57),"Defeat forest creatures",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#d5dfeb"))
    var quest_line := "Reward claimed!" if quest_claimed else "Progress: %d / 10" % [mini(kills, 10)]
    draw_string(ThemeDB.fallback_font,Vector2(qx+12,71),quest_line,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#9ee3b6"))
    if boss_spawned and not boss_defeated:
        for e in enemies:
            if str(e.kind) == "boss" and float(e.hp) > 0.0:
                var boss_w := minf(360.0, view.x*0.62)
                var bx := (view.x-boss_w)*0.5
                draw_rect(Rect2(bx,view.y*0.12,boss_w,13),Color("#21182a",0.95),true,6.0)
                draw_rect(Rect2(bx,view.y*0.12,boss_w*clampf(float(e.hp)/float(e.max_hp),0.0,1.0),13),Color("#a95ad8"),true,6.0)
                draw_string(ThemeDB.fallback_font,Vector2(view.x*0.5-70,view.y*0.12-6),"DREAD KING  •  %d HP" % int(e.hp),HORIZONTAL_ALIGNMENT_CENTER,140,11,Color("#e6c7ff"))
    var xp_w := minf(250.0,view.x*0.38)
    draw_rect(Rect2((view.x-xp_w)*0.5,view.y-22,xp_w,7),Color("#263244"),true,4.0)
    draw_rect(Rect2((view.x-xp_w)*0.5,view.y-22,xp_w*float(xp)/float(maxi(1,level*120)),7),Color("#e4bd68"),true,4.0)
    draw_string(ThemeDB.fallback_font,Vector2(view.x*0.5-40,view.y-29),"LEVEL %d  •  XP" % [level],HORIZONTAL_ALIGNMENT_CENTER,100,9,Color("#f2dfb8"))
    draw_string(ThemeDB.fallback_font,Vector2(view.x*0.5-105,view.y-43),"WEAPON +%d   ARMOR +%d" % [weapon_level,armor_level],HORIZONTAL_ALIGNMENT_CENTER,210,9,Color("#d8c49b"))
    if dungeon_active:
        draw_string(ThemeDB.fallback_font,Vector2(view.x*0.5-95,view.y*0.18),"DUNGEON FLOOR %d  •  WAVE %d / 3" % [dungeon_floor,dungeon_wave],HORIZONTAL_ALIGNMENT_CENTER,190,12,Color("#d9b2ff"))

func _draw_bar(pos: Vector2, width: float, height: float, value: float, tint: Color) -> void:
    draw_rect(Rect2(pos,Vector2(width,height)),Color("#283040"),true,4.0)
    draw_rect(Rect2(pos,Vector2(width*clampf(value,0.0,1.0),height)),tint,true,4.0)

func _build_game_menu(root: Control) -> void:
    var trigger := Button.new()
    trigger.text = "≡"
    trigger.custom_minimum_size = Vector2(48, 44)
    trigger.anchor_left = 0.5
    trigger.anchor_right = 0.5
    trigger.offset_left = -24
    trigger.offset_right = 24
    trigger.offset_top = 14
    trigger.offset_bottom = 58
    trigger.add_theme_font_size_override("font_size", 25)
    trigger.add_theme_color_override("font_color", Color("#f8e7c5"))
    trigger.add_theme_stylebox_override("normal", _button_style(Color("#8d6a39")))
    trigger.pressed.connect(_toggle_menu)
    root.add_child(trigger)
    menu_root = Control.new()
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.visible = false
    menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(menu_root)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.015, 0.025, 0.045, 0.84)
    menu_root.add_child(shade)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.07
    panel.anchor_top = 0.08
    panel.anchor_right = 0.93
    panel.anchor_bottom = 0.92
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color("#111c2d")
    panel_style.border_color = Color("#c49a58")
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(14)
    panel.add_theme_stylebox_override("panel", panel_style)
    menu_root.add_child(panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 5)
    panel.add_child(layout)
    menu_title = Label.new()
    menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    menu_title.add_theme_font_size_override("font_size", 18)
    menu_title.add_theme_color_override("font_color", Color("#f2d69d"))
    layout.add_child(menu_title)
    menu_body = Label.new()
    menu_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    menu_body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    menu_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    menu_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    menu_body.add_theme_font_size_override("font_size", 11)
    menu_body.add_theme_color_override("font_color", Color("#e2e8ef"))
    layout.add_child(menu_body)
    party_id_input = LineEdit.new()
    party_id_input.placeholder_text = "ID party untuk bergabung"
    party_id_input.custom_minimum_size = Vector2(0, 32)
    party_id_input.visible = false
    layout.add_child(party_id_input)
    dungeon_id_input = LineEdit.new()
    dungeon_id_input.placeholder_text = "ID dungeon untuk bergabung"
    dungeon_id_input.custom_minimum_size = Vector2(0, 32)
    dungeon_id_input.visible = false
    layout.add_child(dungeon_id_input)
    server_host_input = LineEdit.new()
    server_host_input.placeholder_text = "Alamat server Nakama (IP/domain)"
    server_host_input.custom_minimum_size = Vector2(0, 30)
    server_host_input.visible = false
    layout.add_child(server_host_input)
    server_port_input = LineEdit.new()
    server_port_input.placeholder_text = "Port server (443 HTTPS / 7350 HTTP)"
    server_port_input.text = "443"
    server_port_input.custom_minimum_size = Vector2(0, 30)
    server_port_input.visible = false
    layout.add_child(server_port_input)
    server_https_toggle = CheckButton.new()
    server_https_toggle.text = "Gunakan HTTPS (disarankan untuk server publik)"
    server_https_toggle.button_pressed = true
    server_https_toggle.visible = false
    server_https_toggle.toggled.connect(_on_server_https_toggled)
    server_host_input.text = NakamaAuth.get_server_host()
    server_port_input.text = str(NakamaAuth.get_server_port())
    server_https_toggle.button_pressed = NakamaAuth.get_server_scheme() == "https"
    layout.add_child(server_https_toggle)
    account_email_input = LineEdit.new()
    account_email_input.placeholder_text = "Email akun"
    account_email_input.custom_minimum_size = Vector2(0, 30)
    account_email_input.visible = false
    layout.add_child(account_email_input)
    account_password_input = LineEdit.new()
    account_password_input.placeholder_text = "Password (minimal 8 karakter)"
    account_password_input.secret = true
    account_password_input.custom_minimum_size = Vector2(0, 30)
    account_password_input.visible = false
    layout.add_child(account_password_input)
    account_username_input = LineEdit.new()
    account_username_input.placeholder_text = "Nama pemain (untuk daftar akun)"
    account_username_input.custom_minimum_size = Vector2(0, 30)
    account_username_input.visible = false
    layout.add_child(account_username_input)
    # Keep the large feature menu usable on small Android screens.
    # The panel header and status remain visible while options can scroll.
    var menu_scroll := ScrollContainer.new()
    menu_scroll.name = "MenuOptionsScroll"
    menu_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    menu_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    menu_scroll.custom_minimum_size = Vector2(0, 150)
    layout.add_child(menu_scroll)
    var grid := GridContainer.new()
    grid.name = "MenuOptionsGrid"
    grid.columns = 2
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 6)
    grid.add_theme_constant_override("v_separation", 4)
    menu_scroll.add_child(grid)
    _add_menu_option(grid, "SHADOW: FOLLOW", func(): _set_shadow_mode("follow"))
    _add_menu_option(grid, "SHADOW: GUARD", func(): _set_shadow_mode("guard"))
    _add_menu_option(grid, "SHADOW: HUNT", func(): _set_shadow_mode("hunt"))
    _add_menu_option(grid, "RAISE NEARBY SHADOW", _raise_nearby_shadow)
    _add_menu_option(grid, "DISMISS SHADOW ARMY", _dismiss_shadow_army)
    _add_menu_option(grid, "AWAKENING / CLASS", func(): _show_menu("class"))
    _add_menu_option(grid, "CHOOSE SHADOW MONARCH", func(): _choose_specialization("shadow_monarch"))
    _add_menu_option(grid, "CHOOSE PLAGUE NECROMANCER", func(): _choose_specialization("plague_necromancer"))
    _add_menu_option(grid, "INVENTORY", func(): _show_menu("inventory"))
    _add_menu_option(grid, "QUEST JOURNAL", func(): _show_menu("quests"))
    _add_menu_option(grid, "NECROMANCER SKILL TREE", func(): _show_menu("skills"))
    _add_menu_option(grid, "UNLOCK SHADOW BOLT", func(): _unlock_player_skill("shadow_bolt"))
    _add_menu_option(grid, "UNLOCK SUMMON MASTERY", func(): _unlock_player_skill("summon_mastery"))
    _add_menu_option(grid, "UNLOCK SOUL DRAIN", func(): _unlock_player_skill("soul_drain"))
    _add_menu_option(grid, "UNLOCK DARK COMMAND", func(): _unlock_player_skill("dark_command"))
    _add_menu_option(grid, "CLAIM FIRST HUNT", func(): NakamaAuth.claim_player_quest("first_hunt"))
    _add_menu_option(grid, "CLAIM MONSTER SLAYER", func(): NakamaAuth.claim_player_quest("monster_slayer"))
    _add_menu_option(grid, "CLAIM SHADOW HUNTER", func(): NakamaAuth.claim_player_quest("shadow_hunter"))
    _add_menu_option(grid, "EQUIPMENT", func(): _show_menu("equipment"))
    _add_menu_option(grid, "UPGRADE WEAPON", _upgrade_weapon)
    _add_menu_option(grid, "UPGRADE ARMOR", _upgrade_armor)
    _add_menu_option(grid, "ENTER DUNGEON", _enter_dungeon)
    _add_menu_option(grid, "PARTY ONLINE", func(): _show_menu("party"))
    _add_menu_option(grid, "ACCOUNT / ONLINE", func(): _show_menu("account"))
    _add_menu_option(grid, "AUDIO SETTINGS", func(): _show_menu("audio"))
    _add_menu_option(grid, "TOGGLE MUSIC", _toggle_music_setting)
    _add_menu_option(grid, "TOGGLE SFX", _toggle_sfx_setting)
    _add_menu_option(grid, "SAVE GAME", _save_progress)
    _add_menu_option(grid, "RESUME", _resume_game)
    _add_menu_option(grid, "CREATE PARTY", _create_party_from_menu)
    _add_menu_option(grid, "JOIN PARTY", _join_party_from_menu)
    _add_menu_option(grid, "COPY PARTY ID", _share_party_id_from_menu)
    _add_menu_option(grid, "DISBAND PARTY", _disband_party_from_menu)
    _add_menu_option(grid, "REFRESH PARTY", _refresh_party_from_menu)
    _add_menu_option(grid, "LEAVE PARTY", _leave_party_from_menu)
    _add_menu_option(grid, "CREATE DUNGEON ROOM", _create_dungeon_from_menu)
    _add_menu_option(grid, "JOIN DUNGEON ROOM", _join_dungeon_from_menu)
    _add_menu_option(grid, "LEAVE DUNGEON", _leave_dungeon_from_menu)
    _add_menu_option(grid, "REGISTER ACCOUNT", _register_from_menu)
    _add_menu_option(grid, "LOGIN ACCOUNT", _login_from_menu)
    _add_menu_option(grid, "CONNECT WORLD", _connect_world_from_menu)
    _refresh_menu()

func _add_menu_option(parent: GridContainer, caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(0, 30)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size", 10)
    button.add_theme_color_override("font_color", Color("#f6e8ca"))
    button.add_theme_stylebox_override("normal", _button_style(Color("#53677f")))
    button.add_theme_stylebox_override("hover", _button_style(Color("#7189a5")))
    button.add_theme_stylebox_override("pressed", _button_style(Color("#35485f")))
    button.pressed.connect(callback)
    parent.add_child(button)


func _choose_specialization(choice: String) -> void:
    if level < 20:
        menu_body.text = "Specialization terbuka pada level 20. Level kamu sekarang: %d." % level
        return
    if not awakening_unlocked:
        menu_body.text = "Awakening harus terbuka terlebih dahulu pada level 10."
        return
    if class_path != "necromancer":
        menu_body.text = "Specialization sudah dipilih dan bersifat permanen."
        return
    if choice != "shadow_monarch" and choice != "plague_necromancer":
        return
    if has_node("/root/NakamaAuth") and NakamaAuth.is_authenticated():
        var accepted: bool = await NakamaAuth.choose_player_specialization(choice)
        if not accepted:
            menu_body.text = "Server menolak specialization. Periksa level dan status kelas online."
            return
    class_path = choice
    _spawn_text(_screen(hero) + Vector2(0, -118), "SPECIALIZATION UNLOCKED!", Color("#d7a3ff"))
    _spawn_burst(_screen(hero), Color("#b56cff"), 72)
    _save_progress()
    _show_menu("class")

func _set_shadow_mode(mode: String) -> void:
    if not ["follow", "guard", "hunt"].has(mode):
        return
    shadow_mode = mode
    if mode == "guard":
        shadow_guard_position = summon
    _spawn_text(_screen(summon) + Vector2(0, -72), "SHADOW: " + mode.to_upper(), Color("#a8eaff"))
    _save_progress()
    _show_menu("shadow")

func _toggle_menu() -> void:
    if menu_root == null:
        return
    if menu_root.visible:
        _resume_game()
    else:
        _show_menu("status")

func _show_menu(page: String) -> void:
    menu_page = page
    if party_id_input != null:
        party_id_input.visible = page == "party"
    if dungeon_id_input != null:
        dungeon_id_input.visible = page == "party"
    for field in [server_host_input, server_port_input, server_https_toggle, account_email_input, account_password_input, account_username_input]:
        if field != null:
            field.visible = page == "account"
    paused_by_menu = true
    _release_movement_inputs()
    if menu_root != null:
        menu_root.visible = true
    _refresh_menu()

func _on_quests_updated(display_text: String) -> void:
    if menu_page == "quests" and menu_body != null:
        menu_body.text = display_text

func _on_skill_tree_updated(display_text: String) -> void:
    if menu_page == "skills" and menu_body != null:
        menu_body.text = display_text

func _unlock_player_skill(skill_id: String) -> void:
    if not has_node("/root/NakamaAuth") or not NakamaAuth.is_authenticated():
        menu_body.text = "Login ke server untuk membuka skill."
        return
    await NakamaAuth.unlock_player_skill(skill_id)

func _on_market_inventory_updated(display_text: String) -> void:
    server_inventory_text = display_text
    if menu_page == "inventory" and menu_body != null:
        menu_body.text = "Gold: %d     Potions: %d\nShadow Crystals: %d\n\n%s\n\nLoot is collected automatically when you approach it." % [gold, potions, crystals, server_inventory_text]

func _refresh_menu() -> void:
    if menu_body == null or menu_title == null:
        return
    match menu_page:
        "quests":
            menu_title.text = "QUEST JOURNAL • ONLINE"
            menu_body.text = "Memuat milestone quest dari server..."
            if has_node("/root/NakamaAuth") and NakamaAuth.is_authenticated():
                NakamaAuth.refresh_player_quests()
            else:
                menu_body.text = "Login ke server untuk melihat dan mengklaim quest."
        "skills":
            menu_title.text = "NECROMANCER SKILL TREE"
            menu_body.text = "Memuat skill dan skill point dari server..."
            if has_node("/root/NakamaAuth") and NakamaAuth.is_authenticated():
                NakamaAuth.refresh_player_skill_tree()
            else:
                menu_body.text = "Login ke server untuk melihat dan membuka skill."
        "inventory":
            menu_title.text = "KINGDOM INVENTORY"
            menu_body.text = "Gold: %d     Potions: %d\nShadow Crystals: %d\n\n%s\n\nLoot is collected automatically when you approach it." % [gold, potions, crystals, server_inventory_text]
            if has_node("/root/NakamaAuth") and NakamaAuth.is_authenticated():
                NakamaAuth.refresh_market_inventory()
        "class":
            menu_title.text = "NECROMANCER AWAKENING"
            var specialization_text := "Belum dipilih"
            if class_path == "shadow_monarch":
                specialization_text = "Shadow Monarch"
            elif class_path == "plague_necromancer":
                specialization_text = "Plague Necromancer"
            menu_body.text = "Awakening: %s (requires level 10)\nSpecialization: %s (choose at level 20)\n\nSHADOW MONARCH: strengthens Shadow Army damage.\nPLAGUE NECROMANCER: strengthens spell damage.\n\nSpecialization is permanent once selected." % ["UNLOCKED" if awakening_unlocked else "LOCKED", specialization_text]
        "shadow":
            menu_title.text = "SHADOW ARMY COMMAND"
            menu_body.text = "Bound companion: Spirit Wolf\nRaised Shadows: %d / 3\nCommand: %s\nFOLLOW: stay beside the Necromancer.\nGUARD: defend the commanded position.\nHUNT: pursue nearby enemies.\n\nRaise a defeated non-boss monster before its corpse fades. Each Shadow retains its species and gains strength with your level. Army persistence is local; online army synchronization is not yet verified." % [raised_shadows.size(), shadow_mode.to_upper()]
        "equipment":
            menu_title.text = "FORGE & EQUIPMENT"
            menu_body.text = "Weapon +%d  •  Attack: %d\nArmor +%d  •  Damage reduction: %d%%\nNext weapon upgrade: %d gold\nNext armor upgrade: %d gold\nMaximum upgrade level: +10" % [weapon_level,42+weapon_level*9,armor_level,int(minf(45.0,float(armor_level)*4.5)),180*(weapon_level+1),160*(armor_level+1)]
        "account":
            menu_title.text = "ACCOUNT & ONLINE SERVER"
            menu_body.text = "Masukkan alamat server Nakama, port, email, dan password. Daftar akun baru atau login, lalu hubungkan ke dunia online.\n\nStatus akun: %s" % ("Login" if NakamaAuth.is_authenticated() else "Belum login")
        "party":
            menu_title.text = "ONLINE PARTY • MAX 4 PLAYERS"
            menu_body.text = "Buat party, bagikan ID kepada teman, atau masukkan ID party untuk bergabung. Fitur memerlukan akun dan server Nakama online.\n\nStatus: %s" % ("Terhubung" if NakamaAuth.is_authenticated() else "Belum login")
        "audio":
            menu_title.text = "AUDIO SETTINGS"
            menu_body.text = "Background music: %s\nSound effects: %s\nUse the toggle buttons below." % ["ON" if AudioManager.music_enabled else "OFF","ON" if AudioManager.sfx_enabled else "OFF"]
        _:
            menu_title.text = "SHADOW LORD: ETERNAL KINGDOM"
            menu_body.text = "Level %d   •   XP %d   •   Kills %d\nGold %d   •   Potions %d   •   Crystals %d\nWeapon +%d   •   Armor +%d\nDungeon floor %d   •   Boss %s" % [level,xp,kills,gold,potions,crystals,weapon_level,armor_level,dungeon_floor,"DEFEATED" if boss_defeated else ("AWAKENED" if boss_spawned else "DORMANT")]



func _on_server_https_toggled(enabled: bool) -> void:
    if server_port_input != null and (server_port_input.text == "443" or server_port_input.text == "7350"):
        server_port_input.text = "443" if enabled else "7350"

func _configure_server_from_menu() -> bool:
    var host := server_host_input.text.strip_edges()
    var port := int(server_port_input.text) if server_port_input.text.is_valid_int() else 7350
    if host.is_empty() or port < 1 or port > 65535:
        menu_body.text = "Alamat server dan port yang valid wajib diisi."
        return false
    NakamaAuth.configure_server(host, port, "https" if server_https_toggle.button_pressed else "http")
    return true

func _register_from_menu() -> void:
    if not _configure_server_from_menu():
        return
    NakamaAuth.register_account(account_email_input.text, account_password_input.text, account_username_input.text)

func _login_from_menu() -> void:
    if not _configure_server_from_menu():
        return
    NakamaAuth.login_account(account_email_input.text, account_password_input.text)

func _connect_world_from_menu() -> void:
    if not _configure_server_from_menu():
        return
    if not NakamaAuth.is_authenticated():
        menu_body.text = "Login akun terlebih dahulu."
        return
    NakamaAuth.connect_realtime_world()

func _on_authentication_succeeded(_user_id: String, username: String) -> void:
    if menu_page == "account":
        menu_body.text = "Login berhasil sebagai %s. Menghubungkan ke dunia online..." % username
    NakamaAuth.connect_realtime_world()

func _on_authentication_failed(message: String) -> void:
    if menu_page == "account":
        menu_body.text = message

func _on_realtime_world_joined(match_id: String) -> void:
    if menu_page == "account":
        menu_body.text = "Berhasil terhubung ke dunia online. Match: %s" % match_id

func _on_realtime_world_failed(message: String) -> void:
    if menu_page == "account":
        menu_body.text = message

func _create_party_from_menu() -> void:
    if not has_node("/root/NakamaAuth"):
        return
    NakamaAuth.create_online_party()

func _join_party_from_menu() -> void:
    if party_id_input == null or party_id_input.text.strip_edges().is_empty():
        menu_body.text = "Masukkan ID party terlebih dahulu."
        return
    NakamaAuth.join_online_party(party_id_input.text)

func _share_party_id_from_menu() -> void:
    var party_id := NakamaAuth.get_active_party_id()
    if party_id.is_empty():
        menu_body.text = "Buat atau bergabung ke party terlebih dahulu."
        return
    DisplayServer.clipboard_set(party_id)
    menu_body.text = "ID party disalin. Bagikan kepada teman agar mereka dapat bergabung.\nID: %s" % party_id

func _disband_party_from_menu() -> void:
    NakamaAuth.close_online_party()

func _refresh_party_from_menu() -> void:
    NakamaAuth.refresh_online_party()

func _leave_party_from_menu() -> void:
    NakamaAuth.leave_online_party()

func _on_party_updated(display_text: String) -> void:
    if menu_page == "party" and menu_body != null:
        menu_body.text = display_text

func _on_party_action_result(message: String) -> void:
    if menu_page == "party" and menu_body != null:
        menu_body.text = message


func _create_dungeon_from_menu() -> void:
    if not NakamaAuth.is_authenticated():
        menu_body.text = "Login dan hubungkan ke server Nakama terlebih dahulu."
        return
    NakamaAuth.create_dungeon_match()

func _join_dungeon_from_menu() -> void:
    if dungeon_id_input == null or dungeon_id_input.text.strip_edges().is_empty():
        menu_body.text = "Masukkan ID dungeon yang dibagikan ketua party."
        return
    NakamaAuth.join_dungeon_match(dungeon_id_input.text)

func _leave_dungeon_from_menu() -> void:
    NakamaAuth.leave_dungeon_match()
    menu_body.text = "Keluar dari ruang dungeon."

func _on_dungeon_match_joined(match_id: String) -> void:
    # The dungeon server initializes every entrant at the shared spawn point.
    hero = Vector2(11.0, 11.0)
    camera_offset = _iso(hero)
    queue_redraw()
    if menu_page == "party" and menu_body != null:
        menu_body.text = "Terhubung ke ruang dungeon 4 pemain. Bagikan ID ini kepada anggota party:\n%s\n\nPosisi dan serangan dungeon divalidasi server." % match_id

func _on_dungeon_match_failed(message: String) -> void:
    if menu_page == "party" and menu_body != null:
        menu_body.text = message

func _on_dungeon_match_presence_changed(message: String) -> void:
    if menu_page == "party" and menu_body != null:
        menu_body.text += "\n" + message

func _upgrade_weapon() -> void:
    var cost := 180 * (weapon_level + 1)
    if weapon_level >= 10 or gold < cost:
        _show_menu("equipment")
        return
    gold -= cost
    weapon_level += 1
    _spawn_text(_screen(hero) + Vector2(0,-88), "WEAPON UPGRADED!", Color("#ffe39a"))
    _spawn_burst(_screen(hero), Color("#e7bd6b"), 24)
    _save_progress()
    _show_menu("equipment")

func _upgrade_armor() -> void:
    var cost := 160 * (armor_level + 1)
    if armor_level >= 10 or gold < cost:
        _show_menu("equipment")
        return
    gold -= cost
    armor_level += 1
    _spawn_text(_screen(hero) + Vector2(0,-88), "ARMOR UPGRADED!", Color("#9bdcff"))
    _spawn_burst(_screen(hero), Color("#74bce5"), 24)
    _save_progress()
    _show_menu("equipment")

func _enter_dungeon() -> void:
    if dungeon_active:
        return
    dungeon_active = true
    dungeon_wave = 1
    enemies.clear()
    _spawn_dungeon_wave()
    _resume_game()
    _save_progress()

func _spawn_dungeon_wave() -> void:
    var count := 2 + dungeon_wave
    for i in range(count):
        var elite := dungeon_wave == 3 and i == 0
        var kinds := ["slime", "goblin", "wolf"]
        var kind: String = "dungeon_elite" if elite else str(kinds[(i + dungeon_wave) % kinds.size()])
        var spawn_pos := hero + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0))
        spawn_pos.x = clampf(spawn_pos.x, 2.0, MAP_SIZE - 3.0)
        spawn_pos.y = clampf(spawn_pos.y, 2.0, MAP_SIZE - 3.0)
        var base_hp := 420.0 if elite else 105.0 + float(dungeon_wave) * 25.0
        var hp_scale := 1.0 + float(dungeon_floor - 1) * 0.22
        var enemy_name: String = "ABYSSAL KNIGHT" if elite else "Dungeon " + kind.capitalize()
        enemies.append({"name":enemy_name,"kind":kind,"pos":spawn_pos,"spawn_pos":spawn_pos,"hp":base_hp*hp_scale,"max_hp":base_hp*hp_scale,"speed":0.27 if elite else 0.24+float(dungeon_wave)*0.035,"damage":12.0+float(dungeon_floor)*1.8,"attack":0.5,"respawn":-1.0,"dungeon":true})
    _spawn_text(_screen(hero) + Vector2(0,-110), "DUNGEON WAVE %d" % dungeon_wave, Color("#d9a5ff"))
    _spawn_burst(_screen(hero), Color("#a65bdb"), 30)

func _update_dungeon() -> void:
    if not dungeon_active:
        return
    var living := 0
    for enemy in enemies:
        if bool(enemy.get("dungeon", false)) and float(enemy.hp) > 0.0:
            living += 1
    if living > 0:
        return
    if dungeon_wave < 3:
        dungeon_wave += 1
        _spawn_dungeon_wave()
        _save_progress()
    else:
        dungeon_active = false
        dungeon_wave = 0
        dungeon_floor += 1
        var reward := 250 + dungeon_floor * 75
        gold += reward
        crystals += 1
        _spawn_text(_screen(hero) + Vector2(0,-115), "DUNGEON CLEARED! +%d GOLD" % reward, Color("#ffe39a"))
        _spawn_burst(_screen(hero), Color("#d4a1ff"), 55)
        _make_enemies()
        _save_progress()

func _toggle_music_setting() -> void:
    AudioManager.set_music_enabled(not AudioManager.music_enabled)
    _save_progress()
    _show_menu("audio")

func _toggle_sfx_setting() -> void:
    AudioManager.set_sfx_enabled(not AudioManager.sfx_enabled)
    _save_progress()
    _show_menu("audio")

func _resume_game() -> void:
    paused_by_menu = false
    if menu_root != null:
        menu_root.visible = false

func _save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("player","level",level)
    cfg.set_value("player","xp",xp)
    cfg.set_value("player","gold",gold)
    cfg.set_value("player","kills",kills)
    cfg.set_value("player","hp",hp)
    cfg.set_value("player","max_hp",max_hp)
    cfg.set_value("player","mana",mana)
    cfg.set_value("player","max_mana",max_mana)
    cfg.set_value("player","quest_claimed",quest_claimed)
    cfg.set_value("player","potions",potions)
    cfg.set_value("player","crystals",crystals)
    cfg.set_value("player","boss_spawned",boss_spawned)
    cfg.set_value("player","boss_defeated",boss_defeated)
    cfg.set_value("player","weapon_level",weapon_level)
    cfg.set_value("player","armor_level",armor_level)
    cfg.set_value("player","dungeon_floor",dungeon_floor)
    cfg.set_value("player","dungeon_active",dungeon_active)
    cfg.set_value("player","dungeon_wave",dungeon_wave)
    cfg.set_value("player","hero_x",hero.x)
    cfg.set_value("player","hero_y",hero.y)
    cfg.set_value("shadow","mode",shadow_mode)
    cfg.set_value("class","path",class_path)
    cfg.set_value("class","awakening_unlocked",awakening_unlocked)
    cfg.set_value("shadow","guard_x",shadow_guard_position.x)
    cfg.set_value("shadow","guard_y",shadow_guard_position.y)
    cfg.set_value("audio","music_enabled",AudioManager.music_enabled)
    cfg.set_value("audio","sfx_enabled",AudioManager.sfx_enabled)
    # Store complete world actors so boss health, dungeon wave enemies and their
    # positions survive app termination. ConfigFile supports Vector2/Dictionary values.
    cfg.set_value("world","enemies",enemies)
    cfg.set_value("world","loot",loot)
    cfg.set_value("world","raised_shadows",raised_shadows)
    # Write to a temporary file first. Keep the previous valid save as a
    # recovery copy so an Android process kill or storage interruption cannot
    # destroy the only copy of the player's progress.
    const save_path := "user://shadow_lord_save.cfg"
    const temp_path := "user://shadow_lord_save.tmp"
    const backup_path := "user://shadow_lord_save.bak"
    var save_error := cfg.save(temp_path)
    if save_error != OK:
        push_warning("Shadow Lord temporary save failed: %s" % error_string(save_error))
        return

    var absolute_save := ProjectSettings.globalize_path(save_path)
    var absolute_temp := ProjectSettings.globalize_path(temp_path)
    var absolute_backup := ProjectSettings.globalize_path(backup_path)
    if FileAccess.file_exists(save_path):
        if FileAccess.file_exists(backup_path):
            DirAccess.remove_absolute(absolute_backup)
        var backup_error := DirAccess.copy_absolute(absolute_save, absolute_backup)
        if backup_error != OK:
            DirAccess.remove_absolute(absolute_temp)
            push_warning("Shadow Lord backup failed: %s" % error_string(backup_error))
            return
        var remove_error := DirAccess.remove_absolute(absolute_save)
        if remove_error != OK:
            DirAccess.remove_absolute(absolute_temp)
            push_warning("Shadow Lord could not rotate old save: %s" % error_string(remove_error))
            return

    var replace_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
    if replace_error != OK:
        if FileAccess.file_exists(backup_path):
            DirAccess.copy_absolute(absolute_backup, absolute_save)
        push_warning("Shadow Lord save replacement failed: %s" % error_string(replace_error))

func _load_progress() -> void:
    var cfg := ConfigFile.new()
    var load_error := cfg.load("user://shadow_lord_save.cfg")
    if load_error != OK:
        # Recover the last known-good state if the primary save is missing or
        # damaged. The backup remains untouched until a fresh save succeeds.
        cfg = ConfigFile.new()
        var backup_error := cfg.load("user://shadow_lord_save.bak")
        if backup_error != OK:
            return
        push_warning("Shadow Lord recovered progress from backup save.")

    level = clampi(int(cfg.get_value("player","level",1)),1,999)
    xp = clampi(int(cfg.get_value("player","xp",0)),0,999999999)
    gold = clampi(int(cfg.get_value("player","gold",500)),0,999999999)
    kills = clampi(int(cfg.get_value("player","kills",0)),0,99999999)
    quest_claimed = bool(cfg.get_value("player","quest_claimed",false))
    potions = clampi(int(cfg.get_value("player","potions",3)),0,999999)
    crystals = clampi(int(cfg.get_value("player","crystals",0)),0,999999)
    boss_spawned = bool(cfg.get_value("player","boss_spawned",false))
    boss_defeated = bool(cfg.get_value("player","boss_defeated",false))
    weapon_level = clampi(int(cfg.get_value("player","weapon_level",0)),0,10)
    armor_level = clampi(int(cfg.get_value("player","armor_level",0)),0,10)
    dungeon_floor = clampi(int(cfg.get_value("player","dungeon_floor",1)),1,100)
    dungeon_active = bool(cfg.get_value("player","dungeon_active",false))
    dungeon_wave = clampi(int(cfg.get_value("player","dungeon_wave",0)),0,3)
    if dungeon_active and dungeon_wave == 0:
        dungeon_wave = 1
    hero = Vector2(float(cfg.get_value("player","hero_x",11.0)),float(cfg.get_value("player","hero_y",11.0)))
    hero.x = clampf(hero.x,1.0,MAP_SIZE-2.0)
    hero.y = clampf(hero.y,1.0,MAP_SIZE-2.0)
    class_path = str(cfg.get_value("class","path","necromancer"))
    if not ["necromancer", "shadow_monarch", "plague_necromancer"].has(class_path):
        class_path = "necromancer"
    awakening_unlocked = bool(cfg.get_value("class","awakening_unlocked",level >= 10)) or level >= 10
    shadow_mode = str(cfg.get_value("shadow","mode","follow"))
    if not ["follow", "guard", "hunt"].has(shadow_mode):
        shadow_mode = "follow"
    shadow_guard_position = Vector2(
        clampf(float(cfg.get_value("shadow","guard_x",summon.x)),1.0,MAP_SIZE-2.0),
        clampf(float(cfg.get_value("shadow","guard_y",summon.y)),1.0,MAP_SIZE-2.0)
    )

    max_hp = clampf(float(cfg.get_value("player","max_hp",100.0+float(level-1)*12.0)),100.0,1000000.0)
    max_mana = clampf(float(cfg.get_value("player","max_mana",80.0+float(level-1)*6.0)),80.0,1000000.0)
    hp = clampf(float(cfg.get_value("player","hp",max_hp)),1.0,max_hp)
    mana = clampf(float(cfg.get_value("player","mana",max_mana)),0.0,max_mana)

    AudioManager.set_music_enabled(bool(cfg.get_value("audio","music_enabled",true)))
    AudioManager.set_sfx_enabled(bool(cfg.get_value("audio","sfx_enabled",true)))

    # Old saves do not contain world arrays; keep their existing progress and
    # create the standard world through _ready() instead of failing to load.
    var saved_enemies: Variant = cfg.get_value("world","enemies",[])
    if saved_enemies is Array:
        # Bound restored world entities so a malformed save cannot allocate
        # unbounded actors or create extreme positions outside the playable map.
        for saved_enemy in saved_enemies:
            if enemies.size() >= 256:
                break
            if not saved_enemy is Dictionary or not saved_enemy.has("pos") or not saved_enemy.has("hp"):
                continue
            var restored_enemy: Dictionary = saved_enemy.duplicate(true)
            var restored_pos: Variant = restored_enemy.get("pos")
            if not restored_pos is Vector2:
                continue
            var safe_enemy_pos := Vector2(
                clampf(restored_pos.x, 1.0, MAP_SIZE - 2.0),
                clampf(restored_pos.y, 1.0, MAP_SIZE - 2.0)
            )
            var restored_max_hp := clampf(float(restored_enemy.get("max_hp", 80.0)), 1.0, 100000.0)
            restored_enemy["pos"] = safe_enemy_pos
            restored_enemy["max_hp"] = restored_max_hp
            restored_enemy["hp"] = clampf(float(restored_enemy.get("hp", restored_max_hp)), 0.0, restored_max_hp)
            var restored_spawn: Variant = restored_enemy.get("spawn_pos", safe_enemy_pos)
            if not restored_spawn is Vector2:
                restored_spawn = safe_enemy_pos
            restored_enemy["spawn_pos"] = Vector2(
                clampf(restored_spawn.x, 1.0, MAP_SIZE - 2.0),
                clampf(restored_spawn.y, 1.0, MAP_SIZE - 2.0)
            )
            restored_enemy["name"] = str(restored_enemy.get("name", "Unknown Monster")).left(64)
            restored_enemy["kind"] = str(restored_enemy.get("kind", "slime")).left(32)
            restored_enemy["speed"] = clampf(float(restored_enemy.get("speed", 0.25)), 0.05, 0.8)
            restored_enemy["damage"] = clampf(float(restored_enemy.get("damage", 5.0)), 0.5, 1000.0)
            restored_enemy["attack"] = clampf(float(restored_enemy.get("attack", 0.0)), 0.0, 60.0)
            restored_enemy["respawn"] = clampf(float(restored_enemy.get("respawn", 0.0)), -1.0, 3600.0)
            enemies.append(restored_enemy)
    var saved_shadows: Variant = cfg.get_value("world","raised_shadows",[])
    if saved_shadows is Array:
        for saved_shadow in saved_shadows:
            if raised_shadows.size() >= 3:
                break
            if not saved_shadow is Dictionary or not saved_shadow.has("kind") or not saved_shadow.has("pos"):
                continue
            var restored_shadow: Dictionary = saved_shadow.duplicate(true)
            var shadow_pos: Variant = restored_shadow.get("pos")
            if not shadow_pos is Vector2:
                continue
            var safe_shadow_pos := Vector2(
                clampf(shadow_pos.x, 1.0, MAP_SIZE - 2.0),
                clampf(shadow_pos.y, 1.0, MAP_SIZE - 2.0)
            )
            restored_shadow["pos"] = safe_shadow_pos
            restored_shadow["kind"] = str(restored_shadow.get("kind", "slime")).left(32)
            restored_shadow["name"] = str(restored_shadow.get("name", "Shadow")).left(64)
            restored_shadow["max_hp"] = clampf(float(restored_shadow.get("max_hp", 40.0)), 1.0, 100000.0)
            restored_shadow["hp"] = clampf(float(restored_shadow.get("hp", restored_shadow["max_hp"])), 0.0, float(restored_shadow["max_hp"]))
            # Raised Shadows have permanent death: do not resurrect a zero-HP
            # companion merely because an old or edited save contains its record.
            if float(restored_shadow["hp"]) <= 0.0:
                continue
            restored_shadow["damage"] = clampf(float(restored_shadow.get("damage", 9.0)), 1.0, 10000.0)
            restored_shadow["base_damage"] = clampf(float(restored_shadow.get("base_damage", restored_shadow["damage"])), 1.0, 10000.0)
            restored_shadow["base_max_hp"] = clampf(float(restored_shadow.get("base_max_hp", restored_shadow["max_hp"])), 1.0, 100000.0)
            restored_shadow["base_level"] = clampi(int(restored_shadow.get("base_level", restored_shadow.get("level", 1))), 1, 999)
            restored_shadow["level"] = clampi(int(restored_shadow.get("level", 1)), 1, 999)
            restored_shadow["attack"] = maxf(0.0, float(restored_shadow.get("attack", 0.0)))
            restored_shadow["source_enemy_id"] = str(restored_shadow.get("source_enemy_id", ""))
            raised_shadows.append(restored_shadow)
    var saved_loot: Variant = cfg.get_value("world","loot",[])
    if saved_loot is Array:
        # Keep loot bounded and accept only item types the inventory understands.
        for saved_drop in saved_loot:
            if loot.size() >= 256:
                break
            if not saved_drop is Dictionary or not saved_drop.has("pos") or not saved_drop.has("kind"):
                continue
            var drop: Dictionary = saved_drop.duplicate(true)
            var drop_pos: Variant = drop.get("pos")
            if not drop_pos is Vector2:
                continue
            var drop_kind := str(drop.get("kind", ""))
            if not ["coin", "potion", "crystal"].has(drop_kind):
                continue
            drop["pos"] = Vector2(
                clampf(drop_pos.x, 1.0, MAP_SIZE - 2.0),
                clampf(drop_pos.y, 1.0, MAP_SIZE - 2.0)
            )
            drop["kind"] = drop_kind
            drop["amount"] = clampi(int(drop.get("amount", 1)), 1, 1000000)
            drop["life"] = clampf(float(drop.get("life", 0.0)), 0.0, 35.0)
            drop["phase"] = clampf(float(drop.get("phase", 0.0)), 0.0, 1000000.0)
            if float(drop["life"]) > 0.0:
                loot.append(drop)

    # Keep dungeon progress when a partial save has lost its enemy array.
    # _ready() will reconstruct the current wave instead of silently cancelling it.
    if enemies.is_empty() and not dungeon_active:
        dungeon_wave = 0

func _exit_tree() -> void:
    _save_progress()

