extends Node2D
## 2D isometric starter scene. No Node3D, meshes, cameras or 3D physics.
const TILE_W := 72.0
const TILE_H := 36.0
const MAP_SIZE := 18
const HERO_SPEED := 190.0

var hero := Vector2(8.0, 8.0)
var summon := Vector2(7.0, 9.0)
var enemies: Array[Dictionary] = []
var camera_offset := Vector2.ZERO
var attack_flash := 0.0
var attack_cooldown := 0.0
var elapsed := 0.0
var gold := 500
var level := 1
var xp := 0
var hp := 100.0
var max_hp := 100.0
var hud_layer: CanvasLayer
var hp_bar: ProgressBar
var xp_label: Label
var touch_actions := ["move_left", "move_right", "move_forward", "move_back"]

func _ready() -> void:
    _make_enemies()
    _build_mobile_controls()
    queue_redraw()

func _make_enemies() -> void:
    enemies = [
        {"name":"Forest Slime", "pos":Vector2(11, 7), "hp":55.0, "max_hp":55.0, "color":Color("#55d8a0"), "size":0.72},
        {"name":"Ash Goblin", "pos":Vector2(13, 10), "hp":90.0, "max_hp":90.0, "color":Color("#a2a65a"), "size":0.82},
        {"name":"Dusk Wolf", "pos":Vector2(5, 12), "hp":75.0, "max_hp":75.0, "color":Color("#8b91b7"), "size":0.86}
    ]

func _build_mobile_controls() -> void:
    hud_layer = CanvasLayer.new()
    hud_layer.layer = 10
    add_child(hud_layer)
    var pad := Control.new()
    pad.set_anchors_preset(Control.PRESET_FULL_RECT)
    hud_layer.add_child(pad)
    _make_hold_button(pad, "◀", Vector2(28, -92), "move_left")
    _make_hold_button(pad, "▶", Vector2(142, -92), "move_right")
    _make_hold_button(pad, "▲", Vector2(85, -148), "move_forward")
    _make_hold_button(pad, "▼", Vector2(85, -36), "move_back")
    var attack := Button.new()
    attack.text = "⚔"
    attack.custom_minimum_size = Vector2(76, 76)
    attack.anchor_left = 1.0
    attack.anchor_top = 1.0
    attack.anchor_right = 1.0
    attack.anchor_bottom = 1.0
    attack.offset_left = -108
    attack.offset_top = -112
    attack.offset_right = -24
    attack.offset_bottom = -28
    attack.add_theme_font_size_override("font_size", 30)
    attack.pressed.connect(_attack)
    pad.add_child(attack)

func _make_hold_button(parent: Control, caption: String, offset: Vector2, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(52, 52)
    button.anchor_left = 0.0
    button.anchor_top = 1.0
    button.anchor_right = 0.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_top = offset.y
    button.offset_right = offset.x + 52
    button.offset_bottom = offset.y + 52
    button.add_theme_font_size_override("font_size", 22)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)

func _process(delta: float) -> void:
    elapsed += delta
    attack_flash = maxf(0.0, attack_flash - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    # Convert four-way input into isometric map coordinates.
    var map_dir := Vector2(input_dir.x + input_dir.y, input_dir.y - input_dir.x)
    if map_dir.length() > 1.0:
        map_dir = map_dir.normalized()
    hero += map_dir * HERO_SPEED * delta / 90.0
    hero.x = clampf(hero.x, 1.0, MAP_SIZE - 2.0)
    hero.y = clampf(hero.y, 1.0, MAP_SIZE - 2.0)
    summon = summon.lerp(hero + Vector2(-0.75, 0.85), clampf(delta * 5.0, 0.0, 1.0))
    camera_offset = _iso(hero)
    for enemy in enemies:
        if float(enemy.hp) > 0.0:
            var p: Vector2 = enemy.pos
            if p.distance_to(hero) < 3.2:
                enemy.pos = p.move_toward(hero + Vector2(0.8, 0.4), delta * 0.20)
    queue_redraw()

func _attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.48
    attack_flash = 0.22
    for enemy in enemies:
        if float(enemy.hp) > 0.0 and Vector2(enemy.pos).distance_to(hero) < 2.1:
            enemy.hp = maxf(0.0, float(enemy.hp) - 28.0)
            if float(enemy.hp) <= 0.0:
                xp += 25
                gold += 12
                if xp >= level * 100:
                    xp -= level * 100
                    level += 1
                    max_hp += 10.0
                    hp = max_hp
    _refresh_hud()

func _refresh_hud() -> void:
    if is_instance_valid(xp_label):
        xp_label.text = "LV.%d   XP %d/%d   ✦ %d" % [level, xp, level * 100, gold]

func _iso(p: Vector2) -> Vector2:
    return Vector2((p.x - p.y) * TILE_W * 0.5, (p.x + p.y) * TILE_H * 0.5)

func _screen(p: Vector2) -> Vector2:
    return get_viewport_rect().size * 0.5 + _iso(p) - camera_offset

func _draw() -> void:
    var view := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, view), Color("#101a26"))
    # Isometric grassland tiles, stone path and scattered terrain details.
    for y in range(MAP_SIZE):
        for x in range(MAP_SIZE):
            var center := _screen(Vector2(x, y))
            var tile := PackedVector2Array([
                center + Vector2(0, -TILE_H * 0.5),
                center + Vector2(TILE_W * 0.5, 0),
                center + Vector2(0, TILE_H * 0.5),
                center + Vector2(-TILE_W * 0.5, 0)
            ])
            var shade := 0.0 if (x + y) % 2 == 0 else 0.035
            var grass := Color(0.105 + shade, 0.235 + shade, 0.16 + shade)
            if absf(x - 8) <= 1 or absf(y - 8) <= 1:
                grass = Color("#555044") if (x + y) % 2 == 0 else Color("#625b4b")
            draw_colored_polygon(tile, grass)
            draw_polyline(PackedVector2Array([tile[0], tile[1], tile[2], tile[3], tile[0]]), Color(0.24, 0.34, 0.25, 0.55), 1.0)
            if (x * 7 + y * 11) % 29 == 0 and x > 1 and y > 1:
                _draw_rock(center + Vector2(0, -5))
    # Town structures and forest silhouettes.
    _draw_building(_screen(Vector2(8, 5)), 1.0)
    for tree in [Vector2(3,4), Vector2(4,3), Vector2(14,4), Vector2(15,5), Vector2(3,14), Vector2(14,14), Vector2(15,13)]:
        _draw_tree(_screen(tree))
    # Draw entities sorted by isometric depth.
    var actors: Array[Dictionary] = []
    actors.append({"pos":summon, "kind":"summon"})
    actors.append({"pos":hero, "kind":"hero"})
    for i in range(enemies.size()):
        if float(enemies[i].hp) > 0.0:
            actors.append({"pos":enemies[i].pos, "kind":"enemy", "index":i})
    actors.sort_custom(func(a, b): return float(a.pos.x + a.pos.y) < float(b.pos.x + b.pos.y))
    for actor in actors:
        var p := _screen(actor.pos)
        match actor.kind:
            "hero": _draw_hero(p)
            "summon": _draw_summon(p)
            "enemy": _draw_enemy(p, enemies[int(actor.index)])
    if attack_flash > 0.0:
        var c := _screen(hero) + Vector2(42, -28)
        draw_arc(c, 48.0 * (1.0 - attack_flash), -1.1, 1.1, 24, Color("#ffe6a0"), 7.0, true)
    _draw_top_hud(view)

func _draw_top_hud(view: Vector2) -> void:
    draw_rect(Rect2(16, 16, minf(view.x - 32, 310), 78), Color(0.025, 0.045, 0.075, 0.92), true, 12.0)
    draw_rect(Rect2(16, 16, minf(view.x - 32, 310), 78), Color("#a98b50"), false, 2.0)
    draw_string(ThemeDB.fallback_font, Vector2(30, 43), "SHADOW LORD", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f1d99b"))
    draw_string(ThemeDB.fallback_font, Vector2(30, 68), "ETERNAL KINGDOM   •   LV.%d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#c6d2df"))
    draw_rect(Rect2(30, 77, 220, 8), Color("#351d2a"), true, 4.0)
    draw_rect(Rect2(30, 77, 220 * hp / max_hp, 8), Color("#d84b58"), true, 4.0)
    draw_string(ThemeDB.fallback_font, Vector2(30, 112), "✦ %d gold" % gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f2d47e"))

func _draw_hero(p: Vector2) -> void:
    draw_ellipse(p + Vector2(0, 9), Vector2(23, 10), Color(0,0,0,0.32))
    # Cloak silhouette, armor, head, hair and sword.
    draw_colored_polygon(PackedVector2Array([p+Vector2(-14,-16),p+Vector2(13,-16),p+Vector2(18,12),p+Vector2(0,23),p+Vector2(-18,12)]), Color("#672e42"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-10,-21),p+Vector2(10,-21),p+Vector2(13,5),p+Vector2(0,15),p+Vector2(-13,5)]), Color("#c1a36b"))
    draw_rect(Rect2(p+Vector2(-8,-31), Vector2(16,15)), Color("#e0b88d"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-10,-31),p+Vector2(-8,-41),p+Vector2(8,-41),p+Vector2(12,-30),p+Vector2(4,-34),p+Vector2(-5,-34)]), Color("#292b3b"))
    draw_line(p+Vector2(12,-13), p+Vector2(31,-39), Color("#dce7ef"), 4.0)
    draw_line(p+Vector2(12,-13), p+Vector2(19,-5), Color("#b88b48"), 5.0)
    draw_circle(p+Vector2(-3,-24), 2.0, Color("#30242b"))
    draw_circle(p+Vector2(4,-24), 2.0, Color("#30242b"))

func _draw_summon(p: Vector2) -> void:
    draw_ellipse(p+Vector2(0,8), Vector2(18,7), Color(0,0,0,0.3))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-17,0),p+Vector2(-12,-19),p+Vector2(0,-28),p+Vector2(14,-18),p+Vector2(18,0),p+Vector2(0,11)]), Color("#3a9ee0"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-11,-18),p+Vector2(-7,-29),p+Vector2(-2,-19)]), Color("#a8eaff"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(5,-20),p+Vector2(13,-30),p+Vector2(13,-15)]), Color("#a8eaff"))
    draw_circle(p+Vector2(-5,-12), 2.8, Color("#f6f0b2"))
    draw_circle(p+Vector2(7,-12), 2.8, Color("#f6f0b2"))

func _draw_enemy(p: Vector2, enemy: Dictionary) -> void:
    var scale := float(enemy.size)
    draw_ellipse(p+Vector2(0,8), Vector2(22,8)*scale, Color(0,0,0,0.32))
    draw_circle(p+Vector2(0,-9)*scale, 17.0*scale, enemy.color)
    draw_circle(p+Vector2(-5,-13)*scale, 4.0*scale, Color("#fff0bb"))
    draw_circle(p+Vector2(6,-13)*scale, 4.0*scale, Color("#fff0bb"))
    draw_circle(p+Vector2(-5,-13)*scale, 1.8*scale, Color("#392d38"))
    draw_circle(p+Vector2(6,-13)*scale, 1.8*scale, Color("#392d38"))
    var ratio := float(enemy.hp) / float(enemy.max_hp)
    draw_rect(Rect2(p+Vector2(-22,-39), Vector2(44,5)), Color("#351d28"))
    draw_rect(Rect2(p+Vector2(-22,-39), Vector2(44*ratio,5)), Color("#dc5260"))

func _draw_tree(p: Vector2) -> void:
    draw_ellipse(p+Vector2(0,10), Vector2(27,10), Color(0,0,0,0.25))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-5,4),p+Vector2(-4,-25),p+Vector2(5,-25),p+Vector2(7,4)]), Color("#60442f"))
    draw_circle(p+Vector2(0,-34), 23, Color("#1b493b"))
    draw_circle(p+Vector2(-13,-26), 15, Color("#286047"))
    draw_circle(p+Vector2(12,-25), 16, Color("#34734a"))
    draw_circle(p+Vector2(-4,-42), 9, Color("#4b8a55"))

func _draw_building(p: Vector2, scale: float) -> void:
    draw_colored_polygon(PackedVector2Array([p+Vector2(-60,-5),p+Vector2(0,-37),p+Vector2(61,-5),p+Vector2(0,28)]), Color("#806a50"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-47,-8),p+Vector2(-47,-54),p+Vector2(0,-78),p+Vector2(0,-32)]), Color("#c3a77d"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(0,-32),p+Vector2(0,-78),p+Vector2(48,-54),p+Vector2(48,-8)]), Color("#9c805d"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-56,-55),p+Vector2(0,-91),p+Vector2(57,-55),p+Vector2(0,-25)]), Color("#60394a"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(-56,-55),p+Vector2(0,-91),p+Vector2(0,-80),p+Vector2(-48,-49)]), Color("#855063"))
    draw_rect(Rect2(p+Vector2(-10,-34), Vector2(20,31)), Color("#45312d"))

func _draw_rock(p: Vector2) -> void:
    draw_colored_polygon(PackedVector2Array([p+Vector2(-8,3),p+Vector2(-6,-8),p+Vector2(3,-13),p+Vector2(12,-5),p+Vector2(9,4)]), Color("#66716f"))

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    draw_set_transform(center, 0.0, radius)
    draw_circle(Vector2.ZERO, 1.0, color)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
