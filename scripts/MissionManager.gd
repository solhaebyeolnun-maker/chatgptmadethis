extends Node
class_name MissionManager

signal mission_finished(success: bool, message: String)

@export var ship_path: NodePath
@export var station_path: NodePath
@export var dock_distance := GameConstants.DOCK_DISTANCE
@export var dock_speed_limit := GameConstants.DOCK_SPEED
@export var dock_align_dot := GameConstants.DOCK_ALIGN_DOT

var ship: PlayerShip
var station: Node3D
var mission_state := "진행 중"
var is_finished := false
var mission_time := 0.0
var engine_fault_started := -1.0

func _ready() -> void:
	ship = get_node_or_null(ship_path)
	station = get_node_or_null(station_path)

func _physics_process(delta: float) -> void:
	if is_finished or ship == null or station == null:
		return
	mission_time += delta

	var distance := ship.global_position.distance_to(station.global_position)
	var relative_speed := ship.linear_velocity.length()
	var align_dot := (-ship.global_basis.z).dot((station.global_position - ship.global_position).normalized())

	if distance > GameConstants.MAX_DISTANCE_FAIL:
		_fail("미션 실패. 목표에서 너무 멀리 이탈했습니다.")
		return

	if ship.engine.engine_faulted and engine_fault_started < 0.0:
		engine_fault_started = mission_time

	if engine_fault_started > 0.0 and mission_time - engine_fault_started > 45.0:
		_fail("미션 실패. 엔진 고장 후 제한 시간 내 도킹하지 못했습니다.")
		return

	if ship.engine.fuel_mass <= 0.0 or ship.engine.oxidizer_mass <= 0.0:
		_fail("미션 실패. 추진제 관리와 감속 타이밍을 다시 확인하십시오.")
		return

	if distance < 6.0 and relative_speed >= GameConstants.COLLISION_FAIL_SPEED:
		_fail("미션 실패. 정거장에 과속 충돌했습니다.")
		return

	if distance <= dock_distance and relative_speed <= dock_speed_limit and align_dot >= dock_align_dot:
		_complete("도킹 성공. 화학 추진 제어 훈련을 완료했습니다.")

func can_dock() -> bool:
	if ship == null or station == null:
		return false
	var distance := ship.global_position.distance_to(station.global_position)
	var relative_speed := ship.linear_velocity.length()
	var align_dot := (-ship.global_basis.z).dot((station.global_position - ship.global_position).normalized())
	return distance <= dock_distance and relative_speed <= dock_speed_limit and align_dot >= dock_align_dot

func get_mission_text() -> String:
	return "미션(도킹 훈련): 거리 %.0fm / 목표 상대속도 %.1fm/s 이하" % [ship.global_position.distance_to(station.global_position), dock_speed_limit]

func _complete(message: String) -> void:
	is_finished = true
	mission_state = "성공"
	mission_finished.emit(true, message)

func _fail(message: String) -> void:
	is_finished = true
	mission_state = "실패"
	mission_finished.emit(false, message)
