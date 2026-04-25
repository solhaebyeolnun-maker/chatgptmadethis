extends Control

@onready var panel_controls: Control = $Center/MenuPanel/ControlsPanel
@onready var panel_settings: Control = $Center/MenuPanel/SettingsPanel

func _ready() -> void:
	panel_controls.visible = false
	panel_settings.visible = false
	var difficulty: OptionButton = $Center/MenuPanel/SettingsPanel/SettingsVBox/Difficulty
	difficulty.clear()
	difficulty.add_item("쉬움")
	difficulty.add_item("보통")
	difficulty.add_item("현실적")
	difficulty.select(1)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_controls_pressed() -> void:
	panel_controls.visible = not panel_controls.visible
	panel_settings.visible = false

func _on_settings_pressed() -> void:
	panel_settings.visible = not panel_settings.visible
	panel_controls.visible = false

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_sensitivity_changed(value: float) -> void:
	GameSettings.mouse_sensitivity = value

func _on_camera_shake_toggled(toggled_on: bool) -> void:
	GameSettings.camera_shake_enabled = toggled_on

func _on_auto_stabilize_toggled(toggled_on: bool) -> void:
	GameSettings.auto_stabilize_enabled = toggled_on

func _on_hud_toggled(toggled_on: bool) -> void:
	GameSettings.hud_enabled = toggled_on

func _on_difficulty_selected(index: int) -> void:
	match index:
		0:
			GameSettings.difficulty = "쉬움"
		1:
			GameSettings.difficulty = "보통"
		2:
			GameSettings.difficulty = "현실적"
