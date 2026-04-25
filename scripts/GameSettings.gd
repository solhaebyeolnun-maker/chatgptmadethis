extends Node

var mouse_sensitivity := 0.5
var camera_shake_enabled := true
var auto_stabilize_enabled := true
var hud_enabled := true
var difficulty := "보통"

func apply_to_ship(ship: PlayerShip) -> void:
	ship.auto_stabilize = auto_stabilize_enabled
	match difficulty:
		"쉬움":
			ship.engine.fuel_mass = GameConstants.DEFAULT_FUEL_MASS * 1.4
			ship.engine.oxidizer_mass = GameConstants.DEFAULT_OXIDIZER_MASS * 1.4
			ship.engine.heat_generation_rate = GameConstants.DEFAULT_HEAT_GEN_RATE * 0.72
			ship.stabilize_strength = GameConstants.AUTO_STABILIZE_TORQUE * 1.4
		"현실적":
			ship.engine.fuel_mass = GameConstants.DEFAULT_FUEL_MASS * 0.7
			ship.engine.oxidizer_mass = GameConstants.DEFAULT_OXIDIZER_MASS * 0.7
			ship.engine.heat_generation_rate = GameConstants.DEFAULT_HEAT_GEN_RATE * 1.3
			ship.stabilize_strength = GameConstants.AUTO_STABILIZE_TORQUE * 0.65
		_:
			ship.engine.fuel_mass = GameConstants.DEFAULT_FUEL_MASS
			ship.engine.oxidizer_mass = GameConstants.DEFAULT_OXIDIZER_MASS
			ship.engine.heat_generation_rate = GameConstants.DEFAULT_HEAT_GEN_RATE
			ship.stabilize_strength = GameConstants.AUTO_STABILIZE_TORQUE

func apply_to_camera(camera_controller: CameraController) -> void:
	camera_controller.shake_enabled = camera_shake_enabled
