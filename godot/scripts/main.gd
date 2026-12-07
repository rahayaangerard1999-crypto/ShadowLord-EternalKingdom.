extends Node2D
## Lightweight procedural 2D isometric test scene.
## Art assets and full combat systems are added in later migration stages.

const TILE_W := 96.0
const TILE_H := 48.0
const WORLD_RADIUS := 18

var player_grid := Vector2(0, 0)
var move_speed := 5.0
var move_cooldown := 0.0
var player_world := Vector2.ZERO
var notice := "WASD / Arrow keys: move"

func _ready() -> void:
	player_world = grid_to_world(player_grid)
	queue_redraw()

func _process(delta: float) -> void:
	move_cooldown = maxf(0.0, move_cooldown - delta)
	if move_cooldown <= 0.0:
		var direction := Vector2.ZERO
		if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
			direction.x -= 1.0
		if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
			direction.x += 1.0
		if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
			direction.y -= 1.0
		if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
			direction.y += 1.0
		if direction != Vector2.ZERO:
			player_grid += Vector2(signf(direction.x), signf(direction.y))
			player_grid.x = clampf(player_grid.x, -WORLD_RADIUS, WORLD_RADIUS)
			player_grid.y = clampf(player_grid.y, -WORLD_RADIUS, WORLD_RADIUS)
			player_world = grid_to_world(player_grid)
			move_cooldown = 0.13
			queue_redraw()

func grid_to_world(cell: Vector2) -> Vector2:
	return Vector2((cell.x - cell.y) * TILE_W * 0.5, (cell.x + cell.y) * TILE_H * 0.5)

func _draw() -> void:
	var center := get_viewport_rect().size * 0.5
	for x in range(-WORLD_RADIUS, WORLD_RADIUS + 1):
		for y in range(-WORLD_RADIUS, WORLD_RADIUS + 1):
			var p := center + grid_to_world(Vector2(x, y)) - player_world
			if p.x < -TILE_W or p.x > get_viewport_rect().size.x + TILE_W:
				continue
			if p.y < -TILE_H or p.y > get_viewport_rect().size.y + TILE_H:
				continue
			var points := PackedVector2Array([
				p + Vector2(0, -TILE_H * 0.5),
				p + Vector2(TILE_W * 0.5, 0),
				p + Vector2(0, TILE_H * 0.5),
				p + Vector2(-TILE_W * 0.5, 0)
			])
			var shade := 0.16 + float((x + y) & 1) * 0.025
			draw_colored_polygon(points, Color(0.07, shade + 0.13, 0.11))
			draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), Color(0.22, 0.31, 0.23, 0.65), 1.0)
	_draw_player(center)
	_draw_hud()

func _draw_player(center: Vector2) -> void:
	var body := PackedVector2Array([
		center + Vector2(0, -31), center + Vector2(17, -7),
		center + Vector2(0, 18), center + Vector2(-17, -7)
	])
	draw_colored_polygon(body, Color(0.32, 0.19, 0.58))
	draw_circle(center + Vector2(0, -25), 9.0, Color(0.83, 0.72, 0.61))
	draw_arc(center + Vector2(0, -7), 19.0, 0.0, TAU, 32, Color(0.75, 0.58, 1.0), 2.0)

func _draw_hud() -> void:
	draw_rect(Rect2(18, 18, 430, 82), Color(0.025, 0.02, 0.055, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(34, 47), "SHADOW LORD: ETERNAL KINGDOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.93, 0.82, 0.61))
	draw_string(ThemeDB.fallback_font, Vector2(34, 73), notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.8, 0.78, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(34, 91), "Godot 4 • 2D Isometric Prototype", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.62, 0.65, 0.72))
