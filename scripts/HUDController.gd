extends CanvasLayer
class_name HUDController

@onready var speed_label: Label = $Root/Stats/속도
@onready var distance_label: Label = $Root/Stats/목표거리
@onready var relative_speed_label: Label = $Root/Stats/상대속도
@onready var throttle_label: Label = $Root/Stats/스로틀
@onready var fuel_label: Label = $Root/Stats/연료
@onready var oxidizer_label: Label = $Root/Stats/산화제
@onready var temp_label: Label = $Root/Stats/온도
@onready var pressure_label: Label = $Root/Stats/압력
@onready var mass_label: Label = $Root/Stats/질량
@onready var thrust_label: Label = $Root/Stats/추력
@onready var status_label: Label = $Root/Status
@onready var mission_label: Label = $Root/Mission
@onready var docking_label: Label = $Root/Docking
@onready var tutorial_label: RichTextLabel = $Root/Tutorial
@onready var warning_panel: ColorRect = $Root/WarningFlash

var hud_visible := true

func _ready() -> void:
	tutorial_label.text = "[b]튜토리얼[/b]\n목표는 우주 정거장에 안전하게 도킹하는 것입니다.\nSpace 키를 눌러 메인 엔진을 점화하십시오.\n우주에서는 한 번 가속하면 계속 움직입니다.\n멈추려면 반대 방향으로 돌린 뒤 역분사해야 합니다.\n연료와 산화제는 제한되어 있습니다.\n엔진을 오래 사용하면 과열됩니다.\n도킹은 낮은 상대 속도에서만 가능합니다."
	mission_label.text = "미션: 정거장에 안전하게 도킹하십시오"
	warning_panel.modulate.a = 0.0

func set_hud_visible(v: bool) -> void:
	hud_visible = v
	$Root.visible = v

func update_telemetry(data: Dictionary, can_dock: bool, mission_text: String) -> void:
	if not hud_visible:
		return
	speed_label.text = "속도: %.1f m/s" % data.get("speed", 0.0)
	distance_label.text = "목표 거리: %.0f m" % data.get("distance", 0.0)
	relative_speed_label.text = "상대 속도: %.2f m/s" % data.get("relative_speed", 0.0)
	throttle_label.text = "스로틀: %.0f%%" % data.get("throttle", 0.0)
	fuel_label.text = "연료: %.1f%%" % data.get("fuel_percent", 0.0)
	oxidizer_label.text = "산화제: %.1f%%" % data.get("oxidizer_percent", 0.0)
	temp_label.text = "엔진 온도: %.0f°C" % data.get("engine_temp", 0.0)
	pressure_label.text = "연소실 압력: %.2f MPa" % data.get("chamber_pressure", 0.0)
	mass_label.text = "현재 질량: %.1f kg" % data.get("mass", 0.0)
	thrust_label.text = "추력: %.0f N" % data.get("thrust", 0.0)
	status_label.text = "상태: %s" % data.get("status", "엔진 상태 정상")
	mission_label.text = mission_text

	if can_dock:
		docking_label.text = "도킹 가능. 속도를 유지하십시오."
		docking_label.modulate = Color(0.4, 1.0, 0.7)
	else:
		docking_label.text = "상대 속도가 너무 높습니다. 감속하십시오."
		docking_label.modulate = Color(1.0, 0.8, 0.5)

	var temp := data.get("engine_temp", 0.0)
	if temp > GameConstants.DEFAULT_SAFE_TEMP:
		warning_panel.modulate.a = 0.15 + 0.1 * absf(sin(Time.get_ticks_msec() * 0.01))
	else:
		warning_panel.modulate.a = 0.0
