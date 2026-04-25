extends Node3D
class_name CameraController

@export var target_path: NodePath
@export var follow_distance := 18.0
@export var follow_height := 6.5
@export var position_lerp := 6.0
@export var look_lerp := 8.0
@export var shake_enabled := true

@onready var camera: Camera3D = $Camera3D

var target: Node3D
var shake_time := 0.0
var shake_amount := 0.0

func _ready() -> void:
	if not target_path.is_empty():
		target = get_node_or_null(target_path)

func _process(delta: float) -> void:
	if target == null:
		return

	var backward := target.global_transform.basis.z
	var desired_pos := target.global_transform.origin + backward * follow_distance + Vector3.UP * follow_height
	global_transform.origin = global_transform.origin.lerp(desired_pos, position_lerp * delta)

	var desired_look := target.global_transform.origin + (-target.global_transform.basis.z * 10.0)
	var look_basis := Basis.looking_at((desired_look - global_transform.origin).normalized(), Vector3.UP)
	global_transform.basis = global_transform.basis.slerp(look_basis, look_lerp * delta)

	if shake_enabled and shake_amount > 0.001:
		shake_time += delta * 35.0
		var offset := Vector3(sin(shake_time), cos(shake_time * 1.7), sin(shake_time * 0.6)) * shake_amount
		camera.transform.origin = offset
		shake_amount = maxf(0.0, shake_amount - delta * 0.6)
	else:
		camera.transform.origin = camera.transform.origin.lerp(Vector3.ZERO, minf(1.0, delta * 12.0))

func apply_engine_shake(intensity: float) -> void:
	if not shake_enabled:
		return
	shake_amount = maxf(shake_amount, intensity)
