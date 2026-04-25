extends Node
class_name ChemicalEngine

signal status_changed(message: String)
signal engine_fault_changed(is_faulted: bool)

@export var dry_mass: float = GameConstants.DEFAULT_DRY_MASS
@export var fuel_mass: float = GameConstants.DEFAULT_FUEL_MASS
@export var oxidizer_mass: float = GameConstants.DEFAULT_OXIDIZER_MASS
@export var mixture_ratio: float = GameConstants.DEFAULT_MIXTURE_RATIO
@export var specific_impulse: float = GameConstants.DEFAULT_SPECIFIC_IMPULSE
@export var max_thrust: float = GameConstants.DEFAULT_MAX_THRUST
@export var throttle: float = 0.0
@export var mass_flow_rate: float = GameConstants.DEFAULT_MASS_FLOW_RATE
@export var engine_temperature: float = 25.0
@export var chamber_pressure: float = 0.0
@export var heat_generation_rate: float = GameConstants.DEFAULT_HEAT_GEN_RATE
@export var cooling_rate: float = GameConstants.DEFAULT_COOLING_RATE
@export var safe_temperature_limit: float = GameConstants.DEFAULT_SAFE_TEMP
@export var critical_temperature_limit: float = GameConstants.DEFAULT_CRITICAL_TEMP
@export var overheat_fail_time: float = GameConstants.DEFAULT_OVERHEAT_FAIL_TIME

var engine_on := false
var engine_faulted := false
var fault_timer := 0.0
var current_thrust := 0.0
var status_message := "엔진 상태 정상"

func get_total_mass() -> float:
	return dry_mass + fuel_mass + oxidizer_mass

func get_fuel_percent() -> float:
	if GameConstants.DEFAULT_FUEL_MASS <= 0.0:
		return 0.0
	return clampf(fuel_mass / GameConstants.DEFAULT_FUEL_MASS * 100.0, 0.0, 100.0)

func get_oxidizer_percent() -> float:
	if GameConstants.DEFAULT_OXIDIZER_MASS <= 0.0:
		return 0.0
	return clampf(oxidizer_mass / GameConstants.DEFAULT_OXIDIZER_MASS * 100.0, 0.0, 100.0)

func consume_for_rcs(amount: float) -> bool:
	# RCS는 매우 적은 양의 추진제를 소모
	if amount <= 0.0:
		return true
	var fuel_need := amount / (1.0 + mixture_ratio)
	var ox_need := fuel_need * mixture_ratio
	if fuel_mass < fuel_need or oxidizer_mass < ox_need:
		return false
	fuel_mass -= fuel_need
	oxidizer_mass -= ox_need
	return true

func set_throttle(value: float) -> void:
	throttle = clampf(value, 0.0, 100.0)

func update_engine(delta: float, wants_ignite: bool) -> Dictionary:
	var report := {
		"thrust": 0.0,
		"can_thrust": false,
		"status": status_message,
		"warning": false,
		"critical": false,
		"faulted": engine_faulted
	}

	if engine_faulted:
		engine_on = false
		current_thrust = 0.0
		chamber_pressure = 0.0
		fault_timer -= delta
		engine_temperature = maxf(25.0, engine_temperature - cooling_rate * delta * 1.4)
		if fault_timer <= 0.0 and engine_temperature < safe_temperature_limit - 80.0:
			engine_faulted = false
			status_message = "엔진 상태 정상"
			engine_fault_changed.emit(false)
		report.status = "엔진 고장. 냉각이 필요합니다."
		report.faulted = true
		status_changed.emit(report.status)
		return report

	if wants_ignite and throttle > 0.0:
		engine_on = true
	else:
		engine_on = false

	if engine_on:
		if fuel_mass <= 0.0 and oxidizer_mass <= 0.0:
			status_message = "추진제 부족"
		elif fuel_mass <= 0.0:
			status_message = "연료 잔량 부족"
		elif oxidizer_mass <= 0.0:
			status_message = "산화제 잔량 부족"
		else:
			var throttle_ratio := throttle / 100.0
			var nominal_thrust := minf(max_thrust * throttle_ratio, specific_impulse * GameConstants.G0 * mass_flow_rate * throttle_ratio)
			var temp_limiter := 1.0
			if engine_temperature >= critical_temperature_limit:
				temp_limiter = 0.45
				report.critical = true
				status_message = "위험: 엔진 과열. 추력이 제한됩니다."
			elif engine_temperature >= safe_temperature_limit:
				report.warning = true
				status_message = "경고: 엔진 온도 상승"
			else:
				status_message = "메인 엔진 점화"

			current_thrust = nominal_thrust * temp_limiter
			chamber_pressure = 0.2 + 8.4 * throttle_ratio * temp_limiter

			var propellant_rate := mass_flow_rate * throttle_ratio * temp_limiter
			var fuel_need := propellant_rate * delta / (1.0 + mixture_ratio)
			var ox_need := fuel_need * mixture_ratio

			if fuel_mass >= fuel_need and oxidizer_mass >= ox_need:
				fuel_mass -= fuel_need
				oxidizer_mass -= ox_need
				report.can_thrust = true
			else:
				current_thrust = 0.0
				status_message = "추진제 부족"
				report.can_thrust = false

			engine_temperature += heat_generation_rate * throttle_ratio * delta
	else:
		current_thrust = 0.0
		chamber_pressure = maxf(0.0, chamber_pressure - 4.5 * delta)
		engine_temperature = maxf(25.0, engine_temperature - cooling_rate * delta)
		status_message = "엔진 상태 정상"

	if engine_temperature > critical_temperature_limit:
		fault_timer += delta
		if fault_timer >= overheat_fail_time:
			engine_faulted = true
			engine_fault_changed.emit(true)
			status_message = "엔진 고장. 냉각이 필요합니다."
	else:
		fault_timer = maxf(0.0, fault_timer - delta * 0.8)

	report.thrust = current_thrust
	report.status = status_message
	report.faulted = engine_faulted
	status_changed.emit(status_message)
	return report
