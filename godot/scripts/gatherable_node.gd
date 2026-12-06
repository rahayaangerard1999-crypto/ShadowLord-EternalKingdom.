extends Node3D
class_name GatherableNode
@export var resource_id := "moon_herb"
@export var display_name := "Moon Herb"
@export var yield_min := 1
@export var yield_max := 3
@export var respawn_seconds := 45.0
var available := true
var _respawn_timer := 0.0

func _ready() -> void:
	add_to_group("gatherables")
	_build_visual()

func _process(delta: float) -> void:
	if available:
		return
	_respawn_timer -= delta
	if _respawn_timer <= 0.0:
		available = true
		visible = true

func harvest() -> bool:
	if not available:
		return false
	var player := get_tree().get_first_node_in_group("players") as Node3D
	if not is_instance_valid(player) or player.global_position.distance_to(global_position) > 4.5:
		return false
	var amount := randi_range(yield_min, yield_max)
	PlayerProgression.add_item(resource_id, amount)
	available = false
	visible = false
	_respawn_timer = respawn_seconds
	return true

func _build_visual() -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.45, 1.1, 0.45)
	mesh_node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.72, 0.48) if resource_id.contains("herb") else Color(0.25, 0.58, 0.82)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color * 0.22
	mesh_node.material_override = mat
	mesh_node.position.y = 0.55
	add_child(mesh_node)
	var label := Label3D.new()
	label.text = display_name
	label.position.y = 1.35
	label.font_size = 18
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
