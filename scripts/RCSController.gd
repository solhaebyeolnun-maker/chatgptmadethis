extends Node
class_name RCSController

@export var torque_strength: float = GameConstants.RCS_TORQUE
@export var propellant_usage_per_second: float = GameConstants.RCS_PROP_USAGE

var rcs_active := false

func apply_rcs(ship: RigidBody3D, engine: ChemicalEngine, input_vec: Vector3, delta: float, auto_stabilize: bool, stabilize_strength: float) -> bool:
	# input_vec = (pitch, yaw, roll)
	var commanded := Vector3(input_vec.x, input_vec.y, input_vec.z)
	if auto_stabilize and commanded.length() < 0.01:
		var damping := -ship.angular_velocity * stabilize_strength
		ship.apply_torque(damping)

	if commanded.length() <= 0.001:
		rcs_active = false
		return false

	var consume_amount := propellant_usage_per_second * commanded.length() * delta
	if not engine.consume_for_rcs(consume_amount):
		rcs_active = false
		return false

	var local_torque := Vector3(
		commanded.x * torque_strength,
		commanded.y * torque_strength,
		commanded.z * torque_strength
	)
	var world_torque := ship.global_basis * local_torque
	ship.apply_torque(world_torque)
	rcs_active = true
	return true
