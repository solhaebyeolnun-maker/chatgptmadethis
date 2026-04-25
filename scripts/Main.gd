extends Node3D

@onready var ship: PlayerShip = $PlayerShip
@onready var mission: MissionManager = $MissionManager
@onready var hud: HUDController = $HUD
@onready var camera_controller: CameraController = $CameraRig
@onready var result_label: Label = $HUD/Root/Result
@onready var warning_player: AudioStreamPlayer = $Audio/Warning
@onready var success_player: AudioStreamPlayer = $Audio/Success
@onready var fail_player: AudioStreamPlayer = $Audio/Fail

func _ready() -> void:
	GameSettings.apply_to_ship(ship)
	GameSettings.apply_to_camera(camera_controller)
	hud.set_hud_visible(GameSettings.hud_enabled)
	ship.telemetry_updated.connect(_on_telemetry)
	mission.mission_finished.connect(_on_mission_finished)
	result_label.visible = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		get_tree().paused = not get_tree().paused
	if Input.is_action_just_pressed("mission_info"):
		$HUD/Root/Tutorial.visible = not $HUD/Root/Tutorial.visible

func _on_telemetry(data: Dictionary) -> void:
	hud.update_telemetry(data, mission.can_dock(), mission.get_mission_text())
	camera_controller.apply_engine_shake(data.get("camera_shake", 0.0))
	if data.get("engine_temp", 0.0) > GameConstants.DEFAULT_SAFE_TEMP and not warning_player.playing:
		warning_player.play()

func _on_mission_finished(success: bool, message: String) -> void:
	result_label.visible = true
	result_label.text = message
	result_label.modulate = Color(0.6, 1.0, 0.8) if success else Color(1.0, 0.5, 0.5)
	if success:
		success_player.play()
	else:
		fail_player.play()
