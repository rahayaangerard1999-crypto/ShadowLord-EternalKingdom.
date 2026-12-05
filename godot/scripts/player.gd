extends CharacterBody3D
class_name ShadowLordPlayer

signal state_changed(position_3d: Vector3, yaw: float)

@export var is_local: bool = true
@export var move_speed: float = 5.5
@export var jump_velocity: float = 5.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _sync_timer: float = 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_mesh: MeshInstance3D = $BodyMesh

func _ready() -> void:
    player_camera.current = is_local
    if not is_local:
        body_mesh.material_override = _remote_material()

func _remote_material() -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.35, 0.65, 1.0)
    material.metallic = 0.15
    return material

func _unhandled_input(event: InputEvent) -> void:
    if not is_local:
        return
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenDrag:
        _rotate_camera(event.relative, 0.004)
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative, 0.003)

func _rotate_camera(relative_motion: Vector2, sensitivity: float) -> void:
    rotate_y(-relative_motion.x * sensitivity)
    camera_pivot.rotate_x(-relative_motion.y * sensitivity)
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.0, 0.25)

func _physics_process(delta: float) -> void:
    if not is_local:
        return

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var direction := (right * input_vector.x - forward * input_vector.y).normalized()

    if direction.length() > 0.01:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)

    move_and_slide()

    _sync_timer += delta
    if _sync_timer >= 0.08:
        _sync_timer = 0.0
        state_changed.emit(global_position, rotation.y)

func apply_remote_state(remote_position: Vector3, remote_yaw: float) -> void:
    if is_local:
        return
    global_position = global_position.lerp(remote_position, 0.45)
    rotation.y = lerp_angle(rotation.y, remote_yaw, 0.45)
