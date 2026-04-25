extends RigidBody3D
class_name PlayerShip

signal telemetry_updated(data: Dictionary)
signal ship_reset

@onready var engine: ChemicalEngine = $ChemicalEngine
@onready var rcs: RCSController = $RCSController
@onready var engine_plume: GPUParticles3D = $Visual/EnginePlume
@onready var rcs_particles: GPUParticles3D = $Visual/RCSEffect
@onready var engine_loop_player: AudioStreamPlayer3D = $Audio/EngineLoop
@onready var engine_start_player: AudioStreamPlayer3D = $Audio/EngineStart
@onready var rcs_player: AudioStreamPlayer3D = $Audio/RCSBurst

@export var target_path: NodePath
@export var auto_stabilize := true
@export var stabilize_strength := GameConstants.AUTO_STABILIZE_TORQUE
@export var brake_assist_force := GameConstants.BRAKE_ASSIST_FORCE

var target_node: Node3D
var status_text := "엔진 상태 정상"
var camera_shake_intensity := 0.0

func _ready() -> void:
	gravity_scale = 0.0
	linear_damp = 0.0
	angular_damp = 0.08
	if not target_path.is_empty():
		target_node = get_node_or_null(target_path)
	_update_mass()

func _physics_process(delta: float) -> void:
	_handle_inputs(delta)
	_update_effects(delta)
	_emit_telemetry()

func _handle_inputs(delta: float) -> void:
	if Input.is_action_pressed("throttle_up"):
		engine.set_throttle(engine.throttle + 32.0 * delta)
	if Input.is_action_pressed("throttle_down"):
		engine.set_throttle(engine.throttle - 32.0 * delta)

	var wants_ignite := Input.is_action_pressed("main_engine")
	var report := engine.update_engine(delta, wants_ignite)
	status_text = report.status

	if report.can_thrust:
		# Godot에서 -basis.z가 전방
		var thrust_dir := -global_transform.basis.z
		apply_central_force(thrust_dir * report.thrust)

	var pitch := Input.get_action_strength("pitch_up") - Input.get_action_strength("pitch_down")
	var yaw := Input.get_action_strength("yaw_right") - Input.get_action_strength("yaw_left")
	var roll := Input.get_action_strength("roll_right") - Input.get_action_strength("roll_left")
	rcs.apply_rcs(self, engine, Vector3(pitch, yaw, roll), delta, auto_stabilize, stabilize_strength)

	if Input.is_action_pressed("brake_assist"):
		var vel := linear_velocity
		if vel.length() > 0.1 and engine.consume_for_rcs(0.3 * delta):
			apply_central_force(-vel.normalized() * brake_assist_force)
			status_text = "상대 속도가 너무 높습니다. 감속하십시오."

	if Input.is_action_just_pressed("reset_ship"):
		reset_ship_state()

	_update_mass()
	camera_shake_intensity = clampf((engine.throttle / 100.0) * 0.32, 0.0, 0.35)

func reset_ship_state() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform.origin = Vector3(0, 0, 0)
	global_transform.basis = Basis.IDENTITY
	ship_reset.emit()

func _update_mass() -> void:
	mass = engine.get_total_mass()

func _update_effects(_delta: float) -> void:
	var throttle_ratio := engine.throttle / 100.0
	engine_plume.emitting = engine.engine_on and engine.current_thrust > 0.0
	engine_plume.amount_ratio = throttle_ratio
	rcs_particles.emitting = rcs.rcs_active

	if engine.engine_on and engine.current_thrust > 0.0:
		if not engine_loop_player.playing:
			engine_loop_player.play()
		if not engine_start_player.playing:
			engine_start_player.play()
	else:
		engine_loop_player.stop()

	if rcs.rcs_active and not rcs_player.playing:
		rcs_player.play()
	elif not rcs.rcs_active:
		rcs_player.stop()

func _emit_telemetry() -> void:
	var dist := 0.0
	var rel_speed := linear_velocity.length()
	var align_dot := 0.0
	if target_node:
		var to_target := (target_node.global_transform.origin - global_transform.origin)
		dist = to_target.length()
		var rel_vel := linear_velocity
		rel_speed = rel_vel.length()
		align_dot = (-global_transform.basis.z).dot(to_target.normalized())

	telemetry_updated.emit({
		"speed": linear_velocity.length(),
		"distance": dist,
		"relative_speed": rel_speed,
		"throttle": engine.throttle,
		"fuel_percent": engine.get_fuel_percent(),
		"oxidizer_percent": engine.get_oxidizer_percent(),
		"engine_temp": engine.engine_temperature,
		"chamber_pressure": engine.chamber_pressure,
		"mass": mass,
		"thrust": engine.current_thrust,
		"status": status_text,
		"engine_faulted": engine.engine_faulted,
		"camera_shake": camera_shake_intensity,
		"dock_align": align_dot
	})
